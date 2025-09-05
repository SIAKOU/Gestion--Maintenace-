const { DataTypes } = require('sequelize');

module.exports = (sequelize, DataTypes) => {
  const Invoice = sequelize.define('Invoice', {
    id: {
      type: DataTypes.UUID,
      defaultValue: DataTypes.UUIDV4,
      primaryKey: true,
      allowNull: false,
    },
    number: {
      type: DataTypes.STRING,
      allowNull: false,
      unique: true,
      validate: {
        notEmpty: true,
      },
    },
    date: {
      type: DataTypes.DATEONLY,
      allowNull: false,
      defaultValue: DataTypes.NOW,
    },
    dueDate: {
      type: DataTypes.DATEONLY,
      allowNull: true,
    },
    clientName: {
      type: DataTypes.STRING,
      allowNull: false,
      validate: {
        notEmpty: true,
        len: [2, 100],
      },
    },
    clientEmail: {
      type: DataTypes.STRING,
      allowNull: true,
      validate: {
        isEmail: true,
      },
    },
    clientAddress: {
      type: DataTypes.TEXT,
      allowNull: true,
    },
    status: {
      type: DataTypes.ENUM('draft', 'sent', 'paid', 'overdue'),
      allowNull: false,
      defaultValue: 'draft',
    },
    items: {
      type: DataTypes.JSONB,
      allowNull: true,
      defaultValue: [],
      validate: {
        isArray(value) {
          if (!Array.isArray(value)) {
            throw new Error('Items must be an array');
          }
          // Valider chaque item
          value.forEach((item, index) => {
            if (!item.description || typeof item.description !== 'string') {
              throw new Error(`Item ${index}: description is required and must be a string`);
            }
            if (!item.quantity || typeof item.quantity !== 'number' || item.quantity <= 0) {
              throw new Error(`Item ${index}: quantity must be a positive number`);
            }
            if (!item.unitPrice || typeof item.unitPrice !== 'number' || item.unitPrice < 0) {
              throw new Error(`Item ${index}: unitPrice must be a non-negative number`);
            }
          });
        },
      },
    },
    notes: {
      type: DataTypes.TEXT,
      allowNull: true,
    },
    total: {
      type: DataTypes.DECIMAL(10, 2),
      allowNull: false,
      defaultValue: 0.00,
      validate: {
        min: 0,
      },
    },
    currency: {
      type: DataTypes.STRING(4),
      allowNull: false,
      defaultValue: 'EUR',
      validate: {
        len: [3, 4],
      },
    },
    createdBy: {
      type: DataTypes.INTEGER,
      allowNull: false,
      references: {
        model: 'users',
        key: 'id',
      },
    },
  }, {
    tableName: 'invoices',
    timestamps: true,
    indexes: [
      {
        fields: ['number'],
        unique: true,
      },
      {
        fields: ['status'],
      },
      {
        fields: ['createdBy'],
      },
      {
        fields: ['date'],
      },
      {
        fields: ['dueDate'],
      },
    ],
    hooks: {
      beforeValidate: (invoice) => {
        // Auto-calcul du total basé sur les items
        if (invoice.items && Array.isArray(invoice.items)) {
          const total = invoice.items.reduce((sum, item) => {
            return sum + (item.quantity * item.unitPrice);
          }, 0);
          invoice.total = total.toFixed(2);
        }
        
        // Génération automatique du numéro de facture si pas fourni
        if (!invoice.number) {
          const year = new Date().getFullYear();
          const timestamp = Date.now().toString().slice(-6);
          invoice.number = `INV-${year}-${timestamp}`;
        }
      },
    },
  });

  return Invoice;
};
