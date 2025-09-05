const { ElectricityBill, AuditLog, Sequelize } = require("../models");
const { Op } = Sequelize;
const { validationResult } = require('express-validator');
const logger = require("../logger");
const papaparse = require('papaparse');
const PDFDocument = require('pdfkit');
const { format } = require('date-fns');
const { fr } = require('date-fns/locale');

// Create a new electricity bill
const createElectricityBill = async (req, res) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    return res.status(400).json({ errors: errors.array() });
  }

  try {
    const {
      provider,
      billDate,
      periodStart,
      periodEnd,
      consumptionKwh,
      amount,
      isPaid,
      notes,
      attachments
    } = req.body;

    const electricityBill = await ElectricityBill.create({
      provider,
      billDate,
      periodStart,
      periodEnd,
      consumptionKwh,
      amount,
      isPaid,
      notes,
      attachments,
      createdBy: req.user.id,
    });

    try {
      await AuditLog.create({
        userId: req.user.id,
        action: "CREATE",
        entity: "ElectricityBill",
        entityId: electricityBill.id,
        details: `Electricity bill created for provider: ${electricityBill.provider}`,
        ipAddress: req.ip,
        userAgent: req.get("User-Agent"),
      });
    } catch (auditError) {
      logger.warn("Error creating audit log:", auditError);
    }

    res.status(201).json({
      message: "Electricity bill created successfully",
      electricityBill,
    });
  } catch (error) {
    logger.error("Error creating electricity bill:", error);
    res.status(500).json({ error: "Server error" });
  }
};

// Get all electricity bills
const getElectricityBills = async (req, res) => {
  try {
    const {
      search,
      provider,
      isPaid,
      dateFrom,
      dateTo,
            sortBy = 'billDate', // Revert to camelCase attribute name
      sortOrder = 'DESC'
    } = req.query;

    const where = {};

    if (search) {
      where[Op.or] = [
        { provider: { [Op.ilike]: `%${search}%` } },
        { notes: { [Op.ilike]: `%${search}%` } },
      ];
    }

    if (provider) {
      where.provider = { [Op.ilike]: `%${provider}%` };
    }
    
    if (isPaid === 'true' || isPaid === 'false') {
        where.isPaid = (isPaid === 'true'); // Revert to camelCase attribute name
    }

    if (dateFrom || dateTo) {
      where.bill_date = {};
      if (dateFrom) where.bill_date[Op.gte] = dateFrom;
      if (dateTo) where.bill_date[Op.lte] = dateTo;
    }

    const electricityBills = await ElectricityBill.findAll({
      where,
      order: [[sortBy, sortOrder]],
    });

    res.json({
      electricityBills,
    });
  } catch (error) {
    logger.error("Error getting electricity bills:", error);
    res.status(500).json({ error: "Server error" });
  }
};

// Get an electricity bill by ID
const getElectricityBillById = async (req, res) => {
  try {
    const { id } = req.params;
    
    const electricityBill = await ElectricityBill.findByPk(id);

    if (!electricityBill) {
      return res.status(404).json({ error: "Electricity bill not found" });
    }

    res.json({ electricityBill });
  } catch (error) {
    logger.error("Error getting electricity bill:", error);
    res.status(500).json({ error: "Server error" });
  }
};

// Update an electricity bill
const updateElectricityBill = async (req, res) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    return res.status(400).json({ errors: errors.array() });
  }

  try {
    const { id } = req.params;
    const updateData = req.body;
    
    const electricityBill = await ElectricityBill.findByPk(id);
    
    if (!electricityBill) {
      return res.status(404).json({ error: "Electricity bill not found" });
    }

    if (req.user.role !== 'admin' && electricityBill.createdBy !== req.user.id) {
      return res.status(403).json({ error: "Permission denied" });
    }

    const oldValues = { ...electricityBill.get({ plain: true }) };

    await electricityBill.update(updateData);

    try {
        const changedFields = Object.keys(updateData)
            .filter(key => updateData[key] !== oldValues[key])
            .map(key => `${key}: ${oldValues[key]} → ${updateData[key]}`)
            .join(', ');

      await AuditLog.create({
        userId: req.user.id,
        action: "UPDATE",
        entity: "ElectricityBill",
        entityId: electricityBill.id,
        details: `Electricity bill updated. Changes: ${changedFields}`,
        ipAddress: req.ip,
        userAgent: req.get("User-Agent"),
      });
    } catch (auditError) {
      logger.warn("Error creating audit log:", auditError);
    }

    const updatedElectricityBill = await ElectricityBill.findByPk(id);

    res.json({
      message: "Electricity bill updated successfully",
      electricityBill: updatedElectricityBill,
    });
  } catch (error) {
    logger.error("Error updating electricity bill:", error);
    res.status(500).json({ error: "Server error" });
  }
};

// Delete an electricity bill
const deleteElectricityBill = async (req, res) => {
  try {
    const { id } = req.params;
    
    const electricityBill = await ElectricityBill.findByPk(id);
    
    if (!electricityBill) {
      return res.status(404).json({ error: "Electricity bill not found" });
    }

    if (req.user.role !== 'admin' && electricityBill.createdBy !== req.user.id) {
      return res.status(403).json({ error: "Permission denied" });
    }

    const billInfo = { ...electricityBill.get({ plain: true }) };

    await electricityBill.destroy();

    try {
      await AuditLog.create({
        userId: req.user.id,
        action: "DELETE",
        entity: "ElectricityBill",
        entityId: id,
        details: `Electricity bill deleted: ${billInfo.provider} - ${billInfo.billDate}`,
        ipAddress: req.ip,
        userAgent: req.get("User-Agent"),
      });
    } catch (auditError) {
      logger.warn("Error creating audit log:", auditError);
    }

    res.json({ message: "Electricity bill deleted successfully" });
  } catch (error) {
    logger.error("Error deleting electricity bill:", error);
    res.status(500).json({ error: "Server error" });
  }
};

// Get electricity consumption statistics
const getElectricityStats = async (req, res) => {
  try {
    const { year } = req.query;
    const whereCondition = {};
    
    if (year) {
      whereCondition.billDate = {
        [Op.gte]: `${year}-01-01`,
        [Op.lte]: `${year}-12-31`,
      };
    }

    const stats = await ElectricityBill.findAll({
      where: whereCondition,
      attributes: [
        [Sequelize.fn('date_trunc', 'month', Sequelize.col('billDate')), 'month'],
        [Sequelize.fn('SUM', Sequelize.col('consumptionKwh')), 'totalConsumption'],
        [Sequelize.fn('SUM', Sequelize.col('amount')), 'totalAmount'],
      ],
      group: ['month'],
      order: [[Sequelize.fn('date_trunc', 'month', Sequelize.col('billDate')), 'ASC']],
      raw: true,
    });

    const totalStats = await ElectricityBill.findOne({
        where: whereCondition,
        attributes: [
          [Sequelize.fn('SUM', Sequelize.col('consumptionKwh')), 'grandTotalConsumption'],
          [Sequelize.fn('SUM', Sequelize.col('amount')), 'grandTotalAmount'],
        ],
        raw: true,
      });

    res.json({
      statsByMonth: stats,
      totalStats,
    });
  } catch (error) {
    logger.error("Error getting electricity stats:", error);
    res.status(500).json({ error: "Server error" });
  }
};

// Download all electricity bills as CSV
const downloadElectricityBills = async (req, res) => {
  try {
    const bills = await ElectricityBill.findAll({
      order: [['billDate', 'DESC']],
      raw: true,
    });

    if (!bills.length) {
      return res.status(404).json({ error: "No electricity bills to download." });
    }

    const csv = papaparse.unparse(bills);

    res.setHeader('Content-Type', 'text/csv');
    res.setHeader('Content-Disposition', 'attachment; filename="electricity-bills.csv"');
    res.status(200).send(csv);

  } catch (error) {
    logger.error("Error downloading electricity bills:", error);
    res.status(500).json({ error: "Server error during CSV download." });
  }
};

const downloadElectricityBillReceipt = async (req, res) => {
  try {
    const { id } = req.params;

    const electricityBill = await ElectricityBill.findByPk(id);

    if (!electricityBill) {
      return res.status(404).json({ error: "Electricity bill not found" });
    }

    const doc = new PDFDocument();

    res.setHeader('Content-Type', 'application/pdf');
    res.setHeader('Content-Disposition', `attachment; filename="facture_electricite_${electricityBill.id}.pdf"`);

    doc.pipe(res);

    // Document content
    doc.fontSize(25).text('Facture d\'Électricité', { align: 'center' });
    doc.moveDown();

    doc.fontSize(12).text(`Fournisseur: ${electricityBill.provider}`);
    doc.text(`Date de la facture: ${format(electricityBill.billDate, 'dd MMMM yyyy', { locale: fr })}`);
    doc.text(`Période de consommation: ${format(electricityBill.periodStart, 'dd MMMM yyyy', { locale: fr })} - ${format(electricityBill.periodEnd, 'dd MMMM yyyy', { locale: fr })}`);
    doc.text(`Consommation (kWh): ${electricityBill.consumptionKwh}`);
    doc.text(`Montant: ${electricityBill.amount} FCFA`);
    doc.text(`Statut: ${electricityBill.isPaid ? 'Payée' : 'Non payée'}`);

    if (electricityBill.notes) {
      doc.moveDown();
      doc.text(`Notes: ${electricityBill.notes}`);
    }

    doc.moveDown();
    doc.fontSize(10).text('Généré par le système de gestion de maintenance', { align: 'center' });

    doc.end();

  } catch (error) {
    logger.error("Error generating electricity bill receipt PDF:", error);
    res.status(500).json({ error: "Server error during PDF generation." });
  }
};

module.exports = {
  createElectricityBill,
  getElectricityBills,
  getElectricityBillById,
  updateElectricityBill,
  deleteElectricityBill,
  getElectricityStats,
  downloadElectricityBills,
  downloadElectricityBillReceipt, // Add this line
};


