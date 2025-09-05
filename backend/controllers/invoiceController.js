const { Invoice, User, AuditLog, Sequelize } = require("../models");
const { Op } = Sequelize;
const { validationResult } = require('express-validator');
const logger = require("../logger");
const papaparse = require('papaparse');
const PDFDocument = require('pdfkit');
const { Document, Packer, Paragraph, TextRun, Table, TableRow, TableCell, WidthType, BorderStyle } = require('docx');
const { format } = require('date-fns'); // Add this
const { fr } = require('date-fns/locale'); // Add this

// Download all invoices as CSV
const downloadInvoices = async (req, res) => {
  try {
    const invoices = await Invoice.findAll({
      include: [
        {
          model: User,
          as: "creator",
          attributes: ["firstName", "lastName", "email"],
        },
      ],
      order: [['date', 'DESC']],
      raw: true,
      nest: true, // To flatten creator object
    });

    if (!invoices.length) {
      return res.status(404).json({ error: "No invoices to download." });
    }

    // Flatten the data for CSV, especially for nested objects like 'creator'
    const flattenedInvoices = invoices.map(invoice => ({
      ...invoice,
      creatorFirstName: invoice.creator ? invoice.creator.firstName : '',
      creatorLastName: invoice.creator ? invoice.creator.lastName : '',
      creatorEmail: invoice.creator ? invoice.creator.email : '',
      // Stringify items array for CSV
      items: JSON.stringify(invoice.items),
    }));

    const csv = papaparse.unparse(flattenedInvoices);

    res.setHeader('Content-Type', 'text/csv');
    res.setHeader('Content-Disposition', 'attachment; filename="invoices.csv"');
    res.status(200).send(csv);

  } catch (error) {
    logger.error("Error downloading invoices:", error);
    res.status(500).json({ error: "Server error during CSV download." });
  }
};

// Download all invoices as PDF
const downloadAllInvoicesPdf = async (req, res) => {
  try {
    const invoices = await Invoice.findAll({
      include: [
        {
          model: User,
          as: "creator",
          attributes: ["firstName", "lastName", "email"],
        },
      ],
      order: [['date', 'DESC']],
    });

    if (!invoices.length) {
      return res.status(404).json({ error: "No invoices to download." });
    }

    const doc = new PDFDocument();
    let pipeline = doc.pipe(res);

    res.setHeader('Content-Type', 'application/pdf');
    res.setHeader('Content-Disposition', 'attachment; filename="all-invoices.pdf"');

    invoices.forEach((invoice, index) => {
      doc.fontSize(18).text(`Facture #${invoice.number}`, { align: 'center' });
      doc.fontSize(12).text(`Client: ${invoice.clientName}`);
      doc.text(`Date: ${format(invoice.date, 'dd MMMM yyyy', { locale: fr })}`);
      doc.text(`Montant Total: ${invoice.total} ${invoice.currency}`);
      doc.moveDown();

      if (invoice.items && invoice.items.length) {
        doc.fontSize(10).text('Articles:');
        invoice.items.forEach(item => {
          doc.text(`- ${item.description} (${item.quantity} x ${item.unitPrice} ${invoice.currency})`);
        });
        doc.moveDown();
      }

      if (index < invoices.length - 1) {
        doc.addPage();
      }
    });

    doc.end();

  } catch (error) {
    logger.error("Error downloading all invoices as PDF:", error);
    res.status(500).json({ error: "Server error during PDF download." });
  }
};

// Download all invoices as DOCX
const downloadAllInvoicesDocx = async (req, res) => {
  try {
    const invoices = await Invoice.findAll({
      include: [
        {
          model: User,
          as: "creator",
          attributes: ["firstName", "lastName", "email"],
        },
      ],
      order: [['date', 'DESC']],
    });

    if (!invoices.length) {
      return res.status(404).json({ error: "No invoices to download." });
    }

    const doc = new Document({
      sections: invoices.map(invoice => ({
        children: [
          new Paragraph({
            children: [
              new TextRun({ text: `Facture #${invoice.number}`, bold: true, size: 36 }),
            ],
            alignment: 'center',
          }),
          new Paragraph(`Client: ${invoice.clientName}`),
          new Paragraph(`Date: ${format(invoice.date, 'dd MMMM yyyy', { locale: fr })}`),
          new Paragraph(`Montant Total: ${invoice.total} ${invoice.currency}`),
          new Paragraph({ text: '\n' }), // New line
          new Paragraph({
            children: [
              new TextRun({ text: 'Articles:', bold: true }),
            ],
          }),
          ...(invoice.items && invoice.items.length ? invoice.items.map(item => (
            new Paragraph(`- ${item.description} (${item.quantity} x ${item.unitPrice} ${invoice.currency})`)
          )) : [new Paragraph('Aucun article.')]),
          new Paragraph({ text: '\n\n' }), // Two new lines for separation
        ],
      })),
    });

    const buffer = await Packer.toBuffer(doc);

    res.setHeader('Content-Type', 'application/vnd.openxmlformats-officedocument.wordprocessingml.document');
    res.setHeader('Content-Disposition', 'attachment; filename="all-invoices.docx"');
    res.status(200).send(buffer);

  } catch (error) {
    logger.error("Error downloading all invoices as DOCX:", error);
    res.status(500).json({ error: "Server error during DOCX download." });
  }
};


// Créer une nouvelle facture
const createInvoice = async (req, res) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    return res.status(400).json({ errors: errors.array() });
  }

  try {
    const {
      number,
      date,
      dueDate,
      clientName,
      clientEmail,
      clientAddress,
      status,
      items,
      notes,
      currency
    } = req.body;

    // Vérifier si le numéro de facture existe déjà
    if (number) {
      const existingInvoice = await Invoice.findOne({ where: { number } });
      if (existingInvoice) {
        return res.status(400).json({ error: "Ce numéro de facture existe déjà" });
      }
    }

    // Créer la facture
    const invoice = await Invoice.create({
      number,
      date: date || new Date(),
      dueDate,
      clientName,
      clientEmail,
      clientAddress,
      status: status || 'draft',
      items: items || [],
      notes,
      currency: currency || 'EUR',
      createdBy: req.user.id,
    });

    // Log de création
    try {
      await AuditLog.create({
        userId: req.user.id,
        action: "CREATE",
        entity: "Invoice",
        entityId: invoice.id,
        details: `Facture créée: ${invoice.number} pour ${invoice.clientName}`,
        ipAddress: req.ip,
        userAgent: req.get("User-Agent"),
      });
    } catch (auditError) {
      logger.warn("Erreur lors de la création du log d'audit:", auditError);
    }

    // Récupérer la facture avec les associations
    const createdInvoice = await Invoice.findByPk(invoice.id, {
      include: [
        {
          model: User,
          as: "creator",
          attributes: ["id", "firstName", "lastName", "email"],
        },
      ],
    });

    res.status(201).json({
      message: "Facture créée avec succès",
      invoice: createdInvoice,
    });
  } catch (error) {
    logger.error("Erreur création facture:", error);
    res.status(500).json({ error: "Erreur serveur" });
  }
};

// Récupérer toutes les factures
const getInvoices = async (req, res) => {
  try {
    const {
      search,
      status,
      clientName,
      dateFrom,
      dateTo,
      sortBy = 'date',
      sortOrder = 'DESC'
    } = req.query;

    const where = {};
    
    // Filtres de recherche
    if (search) {
      where[Op.or] = [
        { number: { [Op.ilike]: `%${search}%` } },
        { clientName: { [Op.ilike]: `%${search}%` } },
        { clientEmail: { [Op.ilike]: `%${search}%` } },
      ];
    }

    if (status) {
      where.status = status;
    }

    if (clientName) {
      where.clientName = { [Op.ilike]: `%${clientName}%` };
    }

    if (dateFrom || dateTo) {
      where.date = {};
      if (dateFrom) where.date[Op.gte] = dateFrom;
      if (dateTo) where.date[Op.lte] = dateTo;
    }

    const invoices = await Invoice.findAll({
      where,
      include: [
        {
          model: User,
          as: "creator",
          attributes: ["id", "firstName", "lastName", "email"],
        },
      ],
      order: [[sortBy, sortOrder]],
    });

    res.json({
      invoices,
    });
  } catch (error) {
    logger.error("Erreur récupération factures:", error);
    res.status(500).json({ error: "Erreur serveur" });
  }
};

// Récupérer une facture par son ID
const getInvoiceById = async (req, res) => {
  try {
    const { id } = req.params;
    
    const invoice = await Invoice.findByPk(id, {
      include: [
        {
          model: User,
          as: "creator",
          attributes: ["id", "firstName", "lastName", "email"],
        },
      ],
    });

    if (!invoice) {
      return res.status(404).json({ error: "Facture non trouvée" });
    }

    res.json({ invoice });
  } catch (error) {
    logger.error("Erreur récupération facture:", error);
    res.status(500).json({ error: "Erreur serveur" });
  }
};

// Mettre à jour une facture
const updateInvoice = async (req, res) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    return res.status(400).json({ errors: errors.array() });
  }

  try {
    const { id } = req.params;
    const updateData = req.body;
    
    const invoice = await Invoice.findByPk(id);
    
    if (!invoice) {
      return res.status(404).json({ error: "Facture non trouvée" });
    }

    // Vérifier les permissions (seul le créateur ou un admin peut modifier)
    if (req.user.role !== 'admin' && invoice.createdBy !== req.user.id) {
      return res.status(403).json({ error: "Permission refusée" });
    }

    // Vérifier l'unicité du numéro si modifié
    if (updateData.number && updateData.number !== invoice.number) {
      const existingInvoice = await Invoice.findOne({ 
        where: { 
          number: updateData.number,
          id: { [Op.ne]: id }
        } 
      });
      if (existingInvoice) {
        return res.status(400).json({ error: "Ce numéro de facture existe déjà" });
      }
    }

    // Sauvegarder les anciennes valeurs pour l'audit
    const oldValues = {
      number: invoice.number,
      status: invoice.status,
      total: invoice.total,
      clientName: invoice.clientName,
    };

    // Mettre à jour la facture
    await invoice.update(updateData);

    // Log de modification
    try {
      const changedFields = Object.keys(updateData)
        .filter(key => updateData[key] !== oldValues[key])
        .map(key => `${key}: ${oldValues[key]} → ${updateData[key]}`)
        .join(', ');

      await AuditLog.create({
        userId: req.user.id,
        action: "UPDATE",
        entity: "Invoice",
        entityId: invoice.id,
        details: `Facture modifiée: ${invoice.number}. Changements: ${changedFields}`,
        ipAddress: req.ip,
        userAgent: req.get("User-Agent"),
      });
    } catch (auditError) {
      logger.warn("Erreur lors de la création du log d'audit:", auditError);
    }

    // Récupérer la facture mise à jour avec les associations
    const updatedInvoice = await Invoice.findByPk(id, {
      include: [
        {
          model: User,
          as: "creator",
          attributes: ["id", "firstName", "lastName", "email"],
        },
      ],
    });

    res.json({
      message: "Facture mise à jour avec succès",
      invoice: updatedInvoice,
    });
  } catch (error) {
    logger.error("Erreur mise à jour facture:", error);
    res.status(500).json({ error: "Erreur serveur" });
  }
};

// Supprimer une facture
const deleteInvoice = async (req, res) => {
  try {
    const { id } = req.params;
    
    const invoice = await Invoice.findByPk(id);
    
    if (!invoice) {
      return res.status(404).json({ error: "Facture non trouvée" });
    }

    // Vérifier les permissions (seul le créateur ou un admin peut supprimer)
    if (req.user.role !== 'admin' && invoice.createdBy !== req.user.id) {
      return res.status(403).json({ error: "Permission refusée" });
    }

    // Empêcher la suppression des factures payées ou envoyées (selon business rules)
    if (invoice.status === 'paid') {
      return res.status(400).json({ 
        error: "Impossible de supprimer une facture payée" 
      });
    }

    // Sauvegarder les infos pour l'audit avant suppression
    const invoiceInfo = {
      number: invoice.number,
      clientName: invoice.clientName,
      total: invoice.total,
      status: invoice.status,
    };

    await invoice.destroy();

    // Log de suppression
    try {
      await AuditLog.create({
        userId: req.user.id,
        action: "DELETE",
        entity: "Invoice",
        entityId: id,
        details: `Facture supprimée: ${invoiceInfo.number} (${invoiceInfo.clientName}, ${invoiceInfo.total}€, ${invoiceInfo.status})`,
        ipAddress: req.ip,
        userAgent: req.get("User-Agent"),
      });
    } catch (auditError) {
      logger.warn("Erreur lors de la création du log d'audit:", auditError);
    }

    res.json({ message: "Facture supprimée avec succès" });
  } catch (error) {
    logger.error("Erreur suppression facture:", error);
    res.status(500).json({ error: "Erreur serveur" });
  }
};

// Obtenir les statistiques des factures
const getInvoiceStats = async (req, res) => {
  try {
    const { year } = req.query;
    const whereCondition = {};
    
    if (year) {
      whereCondition.date = {
        [Op.gte]: `${year}-01-01`,
        [Op.lte]: `${year}-12-31`,
      };
    }

    const stats = await Invoice.findAll({
      where: whereCondition,
      attributes: [
        'status',
        [Sequelize.fn('COUNT', Sequelize.col('id')), 'count'],
        [Sequelize.fn('SUM', Sequelize.col('total')), 'totalAmount'],
      ],
      group: ['status'],
      raw: true,
    });

    // Total général
    const totalStats = await Invoice.findOne({
      where: whereCondition,
      attributes: [
        [Sequelize.fn('COUNT', Sequelize.col('id')), 'totalInvoices'],
        [Sequelize.fn('SUM', Sequelize.col('total')), 'grandTotal'],
      ],
      raw: true,
    });

    res.json({
      statsByStatus: stats,
      totalStats,
    });
  } catch (error) {
    logger.error("Erreur récupération statistiques factures:", error);
    res.status(500).json({ error: "Erreur serveur" });
  }
};

// Changer le statut d'une facture
const updateInvoiceStatus = async (req, res) => {
  try {
    const { id } = req.params;
    const { status } = req.body;
    
    if (!['draft', 'sent', 'paid', 'overdue'].includes(status)) {
      return res.status(400).json({ error: "Statut invalide" });
    }

    const invoice = await Invoice.findByPk(id);
    
    if (!invoice) {
      return res.status(404).json({ error: "Facture non trouvée" });
    }

    const oldStatus = invoice.status;
    await invoice.update({ status });

    // Log de changement de statut
    try {
      await AuditLog.create({
        userId: req.user.id,
        action: "UPDATE",
        entity: "Invoice",
        entityId: invoice.id,
        details: `Statut facture ${invoice.number} changé: ${oldStatus} → ${status}`,
        ipAddress: req.ip,
        userAgent: req.get("User-Agent"),
      });
    } catch (auditError) {
      logger.warn("Erreur lors de la création du log d'audit:", auditError);
    }

    res.json({
      message: "Statut de la facture mis à jour",
      invoice: {
        id: invoice.id,
        number: invoice.number,
        status: invoice.status,
      },
    });
  } catch (error) {
    logger.error("Erreur mise à jour statut facture:", error);
    res.status(500).json({ error: "Erreur serveur" });
  }
};

module.exports = {
  createInvoice,
  getInvoices,
  getInvoiceById,
  updateInvoice,
  deleteInvoice,
  getInvoiceStats,
  updateInvoiceStatus,
  downloadInvoices,
  downloadAllInvoicesPdf,
  downloadAllInvoicesDocx,
};


