// Script de création d'utilisateurs de test
require('dotenv').config({ path: './backend/.env' });
const { sequelize, User, AuditLog } = require('./models');

async function createTestUsers() {
  const transaction = await sequelize.transaction();
  try {
    console.log('🔄 Création des utilisateurs de test...');

    // Désactiver temporairement les triggers sur la table users
    await sequelize.query('ALTER TABLE users DISABLE TRIGGER USER;', { transaction });

    // Vider les tables dans le bon ordre
    await AuditLog.destroy({ where: {}, transaction });
    await User.destroy({ where: {}, transaction });

    // Réactiver les triggers
    await sequelize.query('ALTER TABLE users ENABLE TRIGGER USER;', { transaction });

    // Créer les utilisateurs
    const usersToCreate = [
      {
        firstName: 'Admin',
        lastName: 'Système',
        email: 'admin@maintenance.com',
        password: 'admin123',
        role: 'admin',
        isActive: true,
        phone: '+33123456789',
      },
      {
        firstName: 'Jean',
        lastName: 'Dupont',
        email: 'technicien@maintenance.com',
        password: 'tech123',
        role: 'technician',
        isActive: true,
        phone: '+33987654321',
      },
      {
        firstName: 'Marie',
        lastName: 'Martin',
        email: 'admin.bureau@maintenance.com',
        password: 'bureau123',
        role: 'administration',
        isActive: true,
        phone: '+33456789012',
      },
      {
        firstName: 'Test',
        lastName: 'User',
        email: 'test@example.com',
        password: 'password123',
        role: 'technician',
        isActive: true,
      }
    ];

    const createdUsers = await User.bulkCreate(usersToCreate, { transaction, individualHooks: true });

    await transaction.commit();

    console.log('✅ Utilisateurs créés avec succès :');
    console.log(`   👨‍💼 Admin: ${usersToCreate[0].email} / ${usersToCreate[0].password}`);
    console.log(`   🔧 Technicien: ${usersToCreate[1].email} / ${usersToCreate[1].password}`);
    console.log(`   📋 Administration: ${usersToCreate[2].email} / ${usersToCreate[2].password}`);
    console.log(`   🧪 Test: ${usersToCreate[3].email} / ${usersToCreate[3].password}`);

    console.log('\n🎯 Vous pouvez maintenant tester l\'authentification !');
    
    process.exit(0);
  } catch (error) {
    if (transaction) await transaction.rollback();
    console.error('❌ Erreur lors de la création des utilisateurs:', error);
    process.exit(1);
  }
}

createTestUsers();
