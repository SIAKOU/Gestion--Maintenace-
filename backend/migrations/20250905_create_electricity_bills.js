'use strict';

module.exports = {
  up: async (queryInterface, Sequelize) => {
    await queryInterface.createTable('electricity_bills', {
      id: {
        type: Sequelize.UUID,
        defaultValue: Sequelize.UUIDV4,
        primaryKey: true,
        allowNull: false,
      },
      provider: {
        type: Sequelize.STRING,
        allowNull: false,
      },
      billDate: {
        type: Sequelize.DATEONLY,
        allowNull: false,
        field: 'bill_date',
      },
      periodStart: {
        type: Sequelize.DATEONLY,
        allowNull: false,
        field: 'period_start',
      },
      periodEnd: {
        type: Sequelize.DATEONLY,
        allowNull: false,
        field: 'period_end',
      },
      consumptionKwh: {
        type: Sequelize.INTEGER,
        allowNull: false,
        field: 'consumption_kwh',
      },
      amount: {
        type: Sequelize.DECIMAL(10, 2),
        allowNull: false,
      },
      isPaid: {
        type: Sequelize.BOOLEAN,
        allowNull: false,
        defaultValue: false,
        field: 'is_paid',
      },
      notes: {
        type: Sequelize.TEXT,
        allowNull: true,
      },
      attachments: {
        type: Sequelize.JSONB,
        allowNull: true,
        defaultValue: '[]',
      },
      createdBy: { // Add this field
        type: Sequelize.INTEGER,
        allowNull: true,
        references: {
          model: 'users',
          key: 'id',
        },
        onUpdate: 'CASCADE',
        onDelete: 'SET NULL',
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

    await queryInterface.addIndex('electricity_bills', ['provider']);
    await queryInterface.addIndex('electricity_bills', ['bill_date']);
    await queryInterface.addIndex('electricity_bills', ['period_start']);
    await queryInterface.addIndex('electricity_bills', ['period_end']);
  },

  down: async (queryInterface, Sequelize) => {
    await queryInterface.dropTable('electricity_bills');
  }
};
