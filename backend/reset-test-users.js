// Script de réinitialisation et création d'utilisateurs de test
require('dotenv').config();
const { sequelize } = require('./models');
const bcrypt = require('bcryptjs');

async function resetAndCreateTestUsers() {
  try {
    console.log('🔄 Réinitialisation de la base de données et création des utilisateurs de test...');

    // Désactiver les triggers temporairement
    await sequelize.query('SET session_replication_role = replica;');
    
    // Supprimer toutes les données des tables dans l'ordre correct
    await sequelize.query('TRUNCATE TABLE audit_logs CASCADE;');
    await sequelize.query('TRUNCATE TABLE file_attachments CASCADE;');
    await sequelize.query('TRUNCATE TABLE interventions CASCADE;');
    await sequelize.query('TRUNCATE TABLE reports CASCADE;');
    await sequelize.query('TRUNCATE TABLE maintenance_schedules CASCADE;');
    await sequelize.query('TRUNCATE TABLE machines CASCADE;');
    await sequelize.query('TRUNCATE TABLE users CASCADE;');
    
    // Réactiver les triggers
    await sequelize.query('SET session_replication_role = DEFAULT;');

    console.log('✅ Tables vidées avec succès');

    // Hacher les mots de passe
    const adminPassword = await bcrypt.hash('admin123', 12);
    const techPassword = await bcrypt.hash('tech123', 12);
    const bureauPassword = await bcrypt.hash('bureau123', 12);
    const testPassword = await bcrypt.hash('password123', 12);

    // Créer les utilisateurs avec des requêtes SQL directes
    const [adminResult] = await sequelize.query(`
      INSERT INTO users (first_name, last_name, email, password, role, is_active, phone, created_at, updated_at)
      VALUES ('Admin', 'Système', 'admin@maintenance.com', ?, 'admin', true, '+33123456789', NOW(), NOW())
      RETURNING id, email;
    `, {
      replacements: [adminPassword]
    });

    const [technicianResult] = await sequelize.query(`
      INSERT INTO users (first_name, last_name, email, password, role, is_active, phone, created_at, updated_at)
      VALUES ('Jean', 'Dupont', 'technicien@maintenance.com', ?, 'technician', true, '+33987654321', NOW(), NOW())
      RETURNING id, email;
    `, {
      replacements: [techPassword]
    });

    const [adminstrativeResult] = await sequelize.query(`
      INSERT INTO users (first_name, last_name, email, password, role, is_active, phone, created_at, updated_at)
      VALUES ('Marie', 'Martin', 'admin.bureau@maintenance.com', ?, 'administration', true, '+33456789012', NOW(), NOW())
      RETURNING id, email;
    `, {
      replacements: [bureauPassword]
    });

    const [testResult] = await sequelize.query(`
      INSERT INTO users (first_name, last_name, email, password, role, is_active, created_at, updated_at)
      VALUES ('Test', 'User', 'test@example.com', ?, 'technician', true, NOW(), NOW())
      RETURNING id, email;
    `, {
      replacements: [testPassword]
    });

    console.log('✅ Utilisateurs créés avec succès :');
    console.log(`   👨‍💼 Admin: ${adminResult[0].email} / admin123`);
    console.log(`   🔧 Technicien: ${technicianResult[0].email} / tech123`);
    console.log(`   📋 Administration: ${adminstrativeResult[0].email} / bureau123`);
    console.log(`   🧪 Test: ${testResult[0].email} / password123`);

    console.log('\n🎯 Vous pouvez maintenant tester l\'authentification !');
    console.log('🔗 Exemple de test : node test_api_communication.js');
    
    process.exit(0);
  } catch (error) {
    console.error('❌ Erreur lors de la réinitialisation:', error);
    
    try {
      // S'assurer de réactiver les triggers en cas d'erreur
      await sequelize.query('SET session_replication_role = DEFAULT;');
    } catch (resetError) {
      console.error('❌ Erreur lors de la réactivation des triggers:', resetError);
    }
    
    process.exit(1);
  }
}

// Exécuter le script
resetAndCreateTestUsers();
