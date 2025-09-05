'use strict';

module.exports = {
  up: async (queryInterface, Sequelize) => {
    // Créer l'enum pour les statuts
    await queryInterface.sequelize.query(`
      CREATE TYPE "enum_invoices_status" AS ENUM ('draft', 'sent', 'paid', 'overdue');
    `);

    await queryInterface.createTable('invoices', {
      id: {
        type: Sequelize.UUID,
        defaultValue: Sequelize.UUIDV4,
        primaryKey: true,
        allowNull: false,
      },
      number: {
        type: Sequelize.STRING,
        allowNull: false,
        unique: true,
      },
      date: {
        type: Sequelize.DATEONLY,
        allowNull: false,
        defaultValue: Sequelize.literal('CURRENT_DATE'),
      },
      dueDate: {
        type: Sequelize.DATEONLY,
        allowNull: true,
        field: 'due_date',
      },
      clientName: {
        type: Sequelize.STRING,
        allowNull: false,
        field: 'client_name',
      },
      clientEmail: {
        type: Sequelize.STRING,
        allowNull: true,
        field: 'client_email',
      },
      clientAddress: {
        type: Sequelize.TEXT,
        allowNull: true,
        field: 'client_address',
      },
      status: {
        type: Sequelize.ENUM('draft', 'sent', 'paid', 'overdue'),
        allowNull: false,
        defaultValue: 'draft',
      },
      items: {
        type: Sequelize.JSONB,
        allowNull: true,
        defaultValue: '[]',
      },
      notes: {
        type: Sequelize.TEXT,
        allowNull: true,
      },
      total: {
        type: Sequelize.DECIMAL(10, 2),
        allowNull: false,
        defaultValue: 0.00,
      },
      currency: {
        type: Sequelize.STRING(3),
        allowNull: false,
        defaultValue: 'EUR',
      },
      createdBy: {
        type: Sequelize.INTEGER,
        allowNull: false,
        field: 'created_by',
        references: {
          model: 'users',
          key: 'id',
        },
        onUpdate: 'CASCADE',
        onDelete: 'CASCADE',
      },
      created_at: {
        allowNull: false,
        type: Sequelize.DATE,
        defaultValue: Sequelize.literal('CURRENT_TIMESTAMP'),
      },
      updated_at: {
        allowNull: false,
        type: Sequelize.DATE,
        defaultValue: Sequelize.literal('CURRENT_TIMESTAMP'),
      },
    });

    // Ajout des index pour optimiser les performances
    await queryInterface.addIndex('invoices', ['number'], { unique: true });
    await queryInterface.addIndex('invoices', ['status']);
    await queryInterface.addIndex('invoices', ['created_by']);
    await queryInterface.addIndex('invoices', ['date']);
    await queryInterface.addIndex('invoices', ['due_date']);
    await queryInterface.addIndex('invoices', ['client_name']);
    await queryInterface.addIndex('invoices', ['created_at']);
    
    // Index composite pour les requêtes courantes
    await queryInterface.addIndex('invoices', ['status', 'date']);
    await queryInterface.addIndex('invoices', ['created_by', 'status']);
  },

  down: async (queryInterface, Sequelize) => {
    await queryInterface.dropTable('invoices');
    await queryInterface.sequelize.query(`
      DROP TYPE IF EXISTS "enum_invoices_status";
    `);
  }
};
