const { MaintenanceSchedule, Machine, User, FileAttachment, AuditLog, Sequelize } = require("../models");
const { Op } = Sequelize;
const { validationResult } = require('express-validator');
const logger = require("../logger");

const getAllMaintenanceSchedules = async (req, res) => {
  try {
    const { 
      page = 1, 
      limit = 10, 
      status, 
      machineId, 
      technicianId, 
      maintenanceType,
      startDate,
      endDate,
      search 
    } = req.query;

    const where = {};
    const include = [
      {
        model: Machine,
        as: "machine",
        attributes: ["id", "name", "reference", "brand", "model", "location", "department", "status"]
      },
      {
        model: User,
        as: "technician",
        attributes: ["id", "firstName", "lastName", "email", "role"]
      }
    ];

    if (status) where.status = status;
    if (machineId) where.machineId = machineId;
    if (technicianId) where.technicianId = technicianId;
    if (maintenanceType) where.maintenanceType = maintenanceType;
    
    if (startDate && endDate) {
      where.scheduledDate = {
        [Op.between]: [new Date(startDate), new Date(endDate)]
      };
    }

    if (search) {
      where[Op.or] = [
        { title: { [Op.ilike]: `%${search}%` } },
        { description: { [Op.ilike]: `%${search}%` } },
        { '$machine.name': { [Op.ilike]: `%${search}%` } },
        { '$machine.reference': { [Op.ilike]: `%${search}%` } }
      ];
    }

    const offset = (page - 1) * limit;
    
    const { count, rows: schedules } = await MaintenanceSchedule.findAndCountAll({
      where,
      include,
      order: [["scheduledDate", "ASC"]],
      limit: parseInt(limit),
      offset: parseInt(offset),
      distinct: true
    });

    const stats = await MaintenanceSchedule.findAll({
      attributes: [
        'status',
        [Sequelize.fn('COUNT', Sequelize.col('id')), 'count']
      ],
      group: ['status'],
      raw: true
    });

    const statusCounts = stats.reduce((acc, stat) => {
      acc[stat.status] = parseInt(stat.count);
      return acc;
    }, {});

    res.json({
      schedules,
      pagination: {
        page: parseInt(page),
        limit: parseInt(limit),
        total: count,
        pages: Math.ceil(count / limit)
      },
      stats: statusCounts
    });
  } catch (error) {
    logger.error("Erreur récupération planifications:", error);
    res.status(500).json({ error: "Erreur serveur" });
  }
};

const getMaintenanceScheduleById = async (req, res) => {
  try {
    const { id } = req.params;
    
    const schedule = await MaintenanceSchedule.findByPk(id, {
      include: [
        {
          model: Machine,
          as: "machine",
          attributes: ["id", "name", "reference", "brand", "model", "location", "department", "status", "image"]
        },
        {
          model: User,
          as: "technician",
          attributes: ["id", "firstName", "lastName", "email", "role", "avatar"]
        },
        {
          model: User,
          as: "completedByUser",
          attributes: ["id", "firstName", "lastName", "email", "role"]
        },
        {
          model: FileAttachment,
          as: "attachments",
          attributes: ["id", "filename", "originalName", "path", "mimetype", "size", "category", "description"]
        }
      ]
    });

    if (!schedule) {
      return res.status(404).json({ error: "Planification non trouvée" });
    }

    res.json(schedule);
  } catch (error) {
    logger.error("Erreur récupération planification:", error);
    res.status(500).json({ error: "Erreur serveur" });
  }
};

const createMaintenanceSchedule = async (req, res) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    return res.status(400).json({ errors: errors.array() });
  }

  try {
    const data = req.body;
    
    const machine = await Machine.findByPk(data.machineId);
    if (!machine) {
      return res.status(404).json({ error: "Machine non trouvée" });
    }

    if (data.technicianId) {
      const technician = await User.findByPk(data.technicianId);
      if (!technician || !["technician", "admin"].includes(technician.role)) {
        return res.status(400).json({ error: "Technicien invalide" });
      }
    }

    let nextScheduledDate = null;
    if (data.frequency && data.frequency !== "once") {
      nextScheduledDate = calculateNextScheduledDate(data.scheduledDate, data.frequency);
    }

    const schedule = await MaintenanceSchedule.create({
      ...data,
      nextScheduledDate,
      status: "scheduled"
    });

    try {
      await AuditLog.create({
        userId: req.user.id,
        action: "CREATE",
        entity: "MaintenanceSchedule",
        entityId: schedule.id,
        details: `Planification créée: ${schedule.title} pour ${machine.name}`,
        ipAddress: req.ip,
        userAgent: req.get("User-Agent"),
      });
    } catch (auditError) {
      logger.warn("Erreur lors de la création du log d'audit:", auditError);
    }

    await machine.update({
      lastMaintenanceDate: data.scheduledDate,
      nextMaintenanceDate: nextScheduledDate || data.scheduledDate
    });

    res.status(201).json({
      message: "Planification créée avec succès",
      schedule
    });
  } catch (error) {
    logger.error("Erreur création planification:", error);
    res.status(500).json({ error: "Erreur serveur" });
  }
};

const updateMaintenanceSchedule = async (req, res) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    return res.status(400).json({ errors: errors.array() });
  }

  try {
    const { id } = req.params;
    const data = req.body;
    
    const schedule = await MaintenanceSchedule.findByPk(id);
    if (!schedule) {
      return res.status(404).json({ error: "Planification non trouvée" });
    }

    if (data.technicianId) {
      const technician = await User.findByPk(data.technicianId);
      if (!technician || !["technician", "admin"].includes(technician.role)) {
        return res.status(400).json({ error: "Technicien invalide" });
      }
    }

    if (data.status === "completed" && schedule.status !== "completed") {
      data.completedAt = new Date();
      data.completedBy = req.user.id;
      
      if (schedule.frequency !== "once") {
        data.nextScheduledDate = calculateNextScheduledDate(
          data.completedAt, 
          schedule.frequency
        );
      }
    }

    await schedule.update(data);

    try {
      await AuditLog.create({
        userId: req.user.id,
        action: "UPDATE",
        entity: "MaintenanceSchedule",
        entityId: schedule.id,
        details: `Planification modifiée: ${schedule.title}`,
        ipAddress: req.ip,
        userAgent: req.get("User-Agent"),
      });
    } catch (auditError) {
      logger.warn("Erreur lors de la création du log d'audit:", auditError);
    }

    res.json({
      message: "Planification mise à jour avec succès",
      schedule
    });
  } catch (error) {
    logger.error("Erreur mise à jour planification:", error);
    res.status(500).json({ error: "Erreur serveur" });
  }
};

const deleteMaintenanceSchedule = async (req, res) => {
  try {
    const { id } = req.params;
    
    const schedule = await MaintenanceSchedule.findByPk(id);
    if (!schedule) {
      return res.status(404).json({ error: "Planification non trouvée" });
    }

    const attachments = await FileAttachment.findAll({
      where: { maintenanceScheduleId: id }
    });

    for (const attachment of attachments) {
      await deleteFile(attachment.path);
      await attachment.destroy();
    }

    await schedule.destroy();

    try {
      await AuditLog.create({
        userId: req.user.id,
        action: "DELETE",
        entity: "MaintenanceSchedule",
        entityId: parseInt(id),
        details: `Planification supprimée: ${schedule.title}`,
        ipAddress: req.ip,
        userAgent: req.get("User-Agent"),
      });
    } catch (auditError) {
      logger.warn("Erreur lors de la création du log d'audit:", auditError);
    }

    res.json({ message: "Planification supprimée avec succès" });
  } catch (error) {
    logger.error("Erreur suppression planification:", error);
    res.status(500).json({ error: "Erreur serveur" });
  }
};

const completeMaintenance = async (req, res) => {
  try {
    const { id } = req.params;
    const { completionNotes, actualCost } = req.body;
    
    const schedule = await MaintenanceSchedule.findByPk(id, {
      include: [{ model: Machine, as: "machine" }]
    });
    
    if (!schedule) {
      return res.status(404).json({ error: "Planification non trouvée" });
    }

    if (schedule.status === "completed") {
      return res.status(400).json({ error: "Cette maintenance est déjà terminée" });
    }

    const updateData = {
      status: "completed",
      completedAt: new Date(),
      completedBy: req.user.id,
      completionNotes,
      actualCost: actualCost || 0
    };

    if (schedule.frequency !== "once") {
      updateData.nextScheduledDate = calculateNextScheduledDate(
        updateData.completedAt, 
        schedule.frequency
      );
    }

    await schedule.update(updateData);

    await schedule.machine.update({
      lastMaintenanceDate: updateData.completedAt,
      nextMaintenanceDate: updateData.nextScheduledDate || updateData.completedAt,
      status: "operational"
    });

    try {
      await AuditLog.create({
        userId: req.user.id,
        action: "UPDATE",
        entity: "MaintenanceSchedule",
        entityId: schedule.id,
        details: `Maintenance terminée: ${schedule.title}`,
        ipAddress: req.ip,
        userAgent: req.get("User-Agent"),
      });
    } catch (auditError) {
      logger.warn("Erreur lors de la création du log d'audit:", auditError);
    }

    res.json({
      message: "Maintenance terminée avec succès",
      schedule
    });
  } catch (error) {
    logger.error("Erreur finalisation maintenance:", error);
    res.status(500).json({ error: "Erreur serveur" });
  }
};

const calculateNextScheduledDate = (currentDate, frequency) => {
  const date = new Date(currentDate);
  
  switch (frequency) {
    case "daily":
      date.setDate(date.getDate() + 1);
      break;
    case "weekly":
      date.setDate(date.getDate() + 7);
      break;
    case "monthly":
      date.setMonth(date.getMonth() + 1);
      break;
    case "quarterly":
      date.setMonth(date.getMonth() + 3);
      break;
    case "yearly":
      date.setFullYear(date.getFullYear() + 1);
      break;
    default:
      return null;
  }
  
  return date;
};

const getOverdueMaintenances = async (req, res) => {
  try {
    const overdueSchedules = await MaintenanceSchedule.findAll({
      where: {
        status: "scheduled",
        scheduledDate: {
          [Op.lt]: new Date()
        }
      },
      include: [
        {
          model: Machine,
          as: "machine",
          attributes: ["id", "name", "reference", "location", "department"]
        },
        {
          model: User,
          as: "technician",
          attributes: ["id", "firstName", "lastName", "email"]
        }
      ],
      order: [["scheduledDate", "ASC"]]
    });

    res.json(overdueSchedules);
  } catch (error) {
    logger.error("Erreur récupération maintenances en retard:", error);
    res.status(500).json({ error: "Erreur serveur" });
  }
};

const getMaintenanceStats = async (req, res) => {
  try {
    const { startDate, endDate } = req.query;
    
    const where = {};
    if (startDate && endDate) {
      where.scheduledDate = {
        [Op.between]: [new Date(startDate), new Date(endDate)]
      };
    }

    const stats = await MaintenanceSchedule.findAll({
      where,
      attributes: [
        'status',
        'maintenanceType',
        [Sequelize.fn('COUNT', Sequelize.col('id')), 'count'],
        [Sequelize.fn('SUM', Sequelize.col('actual_cost')), 'totalCost']
      ],
      group: ['status', 'maintenanceType'],
      raw: true
    });

    const summary = {
      total: 0,
      completed: 0,
      inProgress: 0,
      scheduled: 0,
      overdue: 0,
      cancelled: 0,
      totalCost: 0,
      byType: {}
    };

    stats.forEach(stat => {
      const count = parseInt(stat.count);
      const cost = parseFloat(stat.totalCost) || 0;
      
      summary.total += count;
      summary.totalCost += cost;
      
      if (stat.status === "completed") summary.completed += count;
      else if (stat.status === "in_progress") summary.inProgress += count;
      else if (stat.status === "scheduled") summary.scheduled += count;
      else if (stat.status === "overdue") summary.overdue += count;
      else if (stat.status === "cancelled") summary.cancelled += count;
      
      if (!summary.byType[stat.maintenanceType]) {
        summary.byType[stat.maintenanceType] = 0;
      }
      summary.byType[stat.maintenanceType] += count;
    });

    res.json(summary);
  } catch (error) {
    logger.error("Erreur récupération statistiques:", error);
    res.status(500).json({ error: "Erreur serveur" });
  }
};

module.exports = {
  getAllMaintenanceSchedules,
  getMaintenanceScheduleById,
  createMaintenanceSchedule,
  updateMaintenanceSchedule,
  deleteMaintenanceSchedule,
  completeMaintenance,
  getOverdueMaintenances,
  getMaintenanceStats
}; 