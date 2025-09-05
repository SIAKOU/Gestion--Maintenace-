const { Machine, FileAttachment, AuditLog } = require("../models");
const { validationResult } = require('express-validator');
const logger = require("../logger");
const { getPublicUrl } = require("../middleware/upload");

const getMachines = async (req, res) => {
  try {
    const { status, search } = req.query;
    const where = {};
    if (status && status !== 'all') where.status = status;
    if (search) {
      where.name = { [Op.ilike]: `%${search}%` };
    }
    const machines = await Machine.findAll({
      where,
      order: [['createdAt', 'DESC']],
    });
    const allMachinesForCounts = await Machine.findAll({
      attributes: ['status'] // Only fetch status for efficiency
    });

    const statusCounts = {
      operational: allMachinesForCounts.filter(m => m.status === 'operational').length,
      maintenance: allMachinesForCounts.filter(m => m.status === 'maintenance').length,
      breakdown: allMachinesForCounts.filter(m => m.status === 'breakdown').length,
      total: allMachinesForCounts.length
    };

    const machinesWithImage = machines.map(machine => {
      const m = machine.toJSON();
      m.image = m.image ? getPublicUrl(m.image) : null;
      return m;
    });
    res.json({ machines: machinesWithImage, statusCounts });
  } catch (error) {
    logger.error('Erreur récupération machines:', error);
    res.status(500).json({ error: 'Erreur serveur' });
  }
};

const getMachineById = async (req, res) => {
    try {
        const { id } = req.params;
        const machine = await Machine.findByPk(id);

        if (!machine) {
            return res.status(404).json({ error: "Machine non trouvée" });
        }

        const machineJSON = machine.toJSON();
        machineJSON.image = machineJSON.image ? getPublicUrl(machineJSON.image) : null;

        res.json(machineJSON);
    } catch (error) {
        logger.error('Erreur récupération machine:', error);
        res.status(500).json({ error: 'Erreur serveur' });
    }
};

const createMachine = async (req, res) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    return res.status(400).json({ errors: errors.array() });
  }

  try {
    let data = req.body;
    let imagePath = null;

    if (req.file) {
      imagePath = getPublicUrl(req.file.path);
      
      await FileAttachment.create({
        filename: req.file.filename,
        originalName: req.file.originalname,
        path: req.file.path,
        mimetype: req.file.mimetype,
        size: req.file.size,
        category: 'image',
        fileType: 'machine',
        machineId: null, 
        uploadedBy: req.user.id,
        description: `Image pour la machine ${data.name}`
      });
    }

    const newMachine = await Machine.create({
      ...data,
      image: imagePath
    });

    if (req.file) {
      await FileAttachment.update(
        { machineId: newMachine.id },
        { 
          where: { 
            filename: req.file.filename,
            fileType: 'machine',
            machineId: null
          }
        }
      );
    }

    try {
      await AuditLog.create({
        userId: req.user.id,
        action: "CREATE",
        entity: "Machine",
        entityId: newMachine.id,
        details: `Machine créée: ${newMachine.name} (${newMachine.reference})`,
        ipAddress: req.ip,
        userAgent: req.get("User-Agent"),
      });
    } catch (auditError) {
      logger.warn("Erreur lors de la création du log d'audit:", auditError);
    }

    res.status(201).json(newMachine);
  } catch (error) {
    logger.error("Erreur création machine:", error);
    if (error.name === "SequelizeUniqueConstraintError") {
      return res.status(409).json({
        message:
          "Une machine avec cette référence ou ce numéro de série existe déjà.",
      });
    }
    res.status(500).json({ message: "Erreur serveur interne." });
  }
};

const updateMachine = async (req, res) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
        return res.status(400).json({ errors: errors.array() });
    }

    try {
        const { id } = req.params;
        let data = req.body;
        const machine = await Machine.findByPk(id);

        if (!machine) {
            return res.status(404).json({ error: "Machine non trouvée" });
        }

        if (req.file) {
            try {
                // Supprimer l'ancienne image et son enregistrement
                if (machine.image) {
                    const oldAttachment = await FileAttachment.findOne({
                        where: { machineId: machine.id, fileType: 'machine' }
                    });

                    if (oldAttachment) {
                        await deleteFile(oldAttachment.path);
                        await oldAttachment.destroy();
                    }
                }

                // Créer le nouvel enregistrement FileAttachment
                const newImagePath = getPublicUrl(req.file.path);

                const fileAttachment = await FileAttachment.create({
                    filename: req.file.filename,
                    originalName: req.file.originalname,
                    path: req.file.path,
                    mimetype: req.file.mimetype,
                    size: req.file.size,
                    category: 'image',
                    fileType: 'machine',
                    machineId: machine.id,
                    uploadedBy: req.user.id,
                    description: `Image pour la machine ${machine.name}`
                });

                if (fileAttachment) {
                    data.image = newImagePath;
                    logger.info(`Image machine créée avec succès: ${fileAttachment.filename}`);
                }
            } catch (fileError) {
                logger.error("Erreur lors de la sauvegarde de l'image de la machine:", fileError);
                if (req.file) {
                    await deleteFile(req.file.path);
                }
                return res.status(500).json({
                    error: "Erreur lors de la sauvegarde de l'image de la machine",
                    details: fileError.message
                });
            }
        }

        await machine.update(data);

        try {
            await AuditLog.create({
                userId: req.user.id,
                action: "UPDATE",
                entity: "Machine",
                entityId: machine.id,
                details: `Machine modifiée: ${machine.name}`,
                ipAddress: req.ip,
                userAgent: req.get("User-Agent"),
            });
        } catch (auditError) {
            logger.warn("Erreur lors de la création du log d'audit:", auditError);
        }

        res.json(machine);
    } catch (error) {
        logger.error("Erreur mise à jour machine:", error);
        res.status(500).json({ error: "Erreur serveur" });
    }
};

const deleteMachine = async (req, res) => {
  try {
    const { id } = req.params;
    const machine = await Machine.findByPk(id);
    if (!machine) return res.status(404).json({ error: "Machine non trouvée" });
    
    const attachments = await FileAttachment.findAll({ where: { machineId: machine.id } });
    for (const attachment of attachments) {
      if (attachment.path) {
        await deleteFile(attachment.path);
      }
      await attachment.destroy();
    }
    await machine.destroy();
    
    try {
      await AuditLog.create({
        userId: req.user.id,
        action: "DELETE",
        entity: "Machine",
        entityId: machine.id,
        details: `Machine supprimée: ${machine.name} (${machine.reference})`,
        ipAddress: req.ip,
        userAgent: req.get("User-Agent"),
      });
    } catch (auditError) { logger.warn("Erreur log audit suppression machine:", auditError); }
    res.json({ message: "Machine et fichiers associés supprimés" });
  } catch (error) {
    logger.error("Erreur suppression machine:", error);
    res.status(500).json({ error: "Erreur serveur" });
  }
};

const updateMachineStatus = async (req, res) => {
  // Note: Joi validation was here. If needed, this should be converted to express-validator in routes.
  try {
    const { id } = req.params;
    const { status } = req.body;
    if (!status || !['operational', 'maintenance', 'breakdown', 'retired'].includes(status)){
        return res.status(400).json({ error: 'Statut invalide.' });
    }

    const machine = await Machine.findByPk(id);
    if (!machine) return res.status(404).json({ error: 'Machine non trouvée' });
    const oldStatus = machine.status;
    await machine.update({ status });
    
    try {
      await AuditLog.create({
        userId: req.user.id,
        action: "UPDATE_STATUS",
        entity: "Machine",
        entityId: machine.id,
        details: `Statut modifié de ${oldStatus} à ${status}`,
        ipAddress: req.ip,
        userAgent: req.get("User-Agent"),
      });
    } catch (auditError) { logger.warn("Erreur log audit statut machine:", auditError); }
    res.json({ message: 'Statut mis à jour', machine });
  } catch (error) {
    logger.error('Erreur modification statut machine:', error);
    res.status(500).json({ error: 'Erreur serveur' });
  }
};

module.exports = {
  getMachines,
  getMachineById,
  createMachine,
  updateMachine,
  deleteMachine,
  updateMachineStatus,
};
