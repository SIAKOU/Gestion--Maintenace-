// test_api_communication.js
// Script de test pour vérifier la communication entre les plateformes

const axios = require('axios');

// Configuration des URLs
const BACKEND_URL = 'http://localhost:5000'; // Port corrigé
const API_BASE = `${BACKEND_URL}/api`;

// Couleurs pour l'affichage (fallback sans chalk)
const log = {
  success: (msg) => console.log('\x1b[32m✅ ' + msg + '\x1b[0m'),
  error: (msg) => console.log('\x1b[31m❌ ' + msg + '\x1b[0m'),
  info: (msg) => console.log('\x1b[34mℹ️ ' + msg + '\x1b[0m'),
  warning: (msg) => console.log('\x1b[33m⚠️ ' + msg + '\x1b[0m'),
  test: (msg) => console.log('\x1b[36m🧪 ' + msg + '\x1b[0m'),
};

// Fonction de test générique
async function testEndpoint(method, endpoint, data = null, token = null) {
  try {
    const config = {
      method,
      url: `${API_BASE}${endpoint}`,
      headers: {},
    };

    if (token) {
      config.headers['Authorization'] = `Bearer ${token}`;
    }

    if (data) {
      config.data = data;
    }

    const response = await axios(config);
    return {
      success: true,
      status: response.status,
      data: response.data,
    };
  } catch (error) {
    return {
      success: false,
      status: error.response?.status || 500,
      error: error.response?.data || error.message,
    };
  }
}

// Tests de l'API
async function runTests() {
  console.log('\x1b[1m\n🚀 Tests de Communication API\n\x1b[0m');

  let authToken = null;

  // 1. Test de santé du serveur
  log.test('Test de santé du serveur...');
  const healthCheck = await testEndpoint('GET', '/health');
  if (healthCheck.success) {
    log.success(`Serveur accessible (${healthCheck.status})`);
  } else {
    log.error(`Serveur inaccessible: ${JSON.stringify(healthCheck.error)}`);
    return;
  }

  // 2. Test de configuration
  log.test('Test de vérification de configuration...');
  const configCheck = await testEndpoint('GET', '/config-check');
  if (configCheck.success) {
    log.success('Configuration serveur OK');
    log.info(`CORS Origins: ${JSON.stringify(configCheck.data.corsOrigins)}`);
  } else {
    log.warning('Impossible de récupérer la configuration');
  }

  // 3. Test d'authentification - Login (admin@example.com)
  log.test('Test de login en tant qu\'admin...');
  const loginTest = await testEndpoint('POST', '/auth/login', {
    email: 'admin@maintenance.com', // Utilisation d'un utilisateur qui devrait exister
    password: 'admin123',
  });

  if (loginTest.success) {
    authToken = loginTest.data.token;
    log.success('Connexion réussie');
    log.info(`Token reçu: ${authToken ? 'OK' : 'MANQUANT'}`);
  } else {
    log.error(`Échec de connexion (${loginTest.status}): ${JSON.stringify(loginTest.error)}`);
    log.warning('Assurez-vous que les utilisateurs de test ont été créés (node create-test-users.js)');
  }

  // 3. Test du profil utilisateur (avec token si disponible)
  if (authToken) {
    log.test('Test de récupération du profil...');
    const profileTest = await testEndpoint('GET', '/auth/profile', null, authToken);
    
    if (profileTest.success) {
      log.success('Profil récupéré avec succès');
    } else {
      log.error(`Échec récupération profil (${profileTest.status}): ${JSON.stringify(profileTest.error)}`);
    }
  }

  // 4. Test des endpoints des machines
  log.test('Test de récupération des machines...');
  const machinesTest = await testEndpoint('GET', '/machines', null, authToken);
  
  if (machinesTest.success) {
    log.success(`Machines récupérées (${machinesTest.data.machines.length || 0} items)`);
  } else {
    log.error(`Échec récupération machines (${machinesTest.status}): ${JSON.stringify(machinesTest.error)}`);
  }

  // 5. Test des endpoints des rapports
  log.test('Test de récupération des rapports...');
  const reportsTest = await testEndpoint('GET', '/reports', null, authToken);
  
  if (reportsTest.success) {
    log.success(`Rapports récupérés (${reportsTest.data.reports.length || 0} items)`);
  } else {
    log.error(`Échec récupération rapports (${reportsTest.status}): ${JSON.stringify(reportsTest.error)}`);
  }

  // 6. Test des endpoints des utilisateurs (admin seulement)
  log.test('Test de récupération des utilisateurs (devrait réussir)...');
  const usersTest = await testEndpoint('GET', '/users', null, authToken);
  
  if (usersTest.success) {
    log.success(`Utilisateurs récupérés (${usersTest.data.users.length || 0} items)`);
  } else {
    log.error(`Échec récupération utilisateurs (${usersTest.status}): ${JSON.stringify(usersTest.error)}`);
  }

  // 7. Test des endpoints de maintenance
  log.test('Test de récupération des plannings de maintenance...');
  const maintenanceTest = await testEndpoint('GET', '/maintenance-schedules', null, authToken);
  
  if (maintenanceTest.success) {
    log.success(`Plannings récupérés (${maintenanceTest.data.schedules.length || 0} items)`);
  } else {
    log.error(`Échec récupération maintenance (${maintenanceTest.status}): ${JSON.stringify(maintenanceTest.error)}`);
  }

  // 8. Test de déconnexion
  if (authToken) {
    log.test('Test de déconnexion...');
    const logoutTest = await testEndpoint('POST', '/auth/logout', {}, authToken);
    
    if (logoutTest.success) {
      log.success('Déconnexion réussie');
    } else {
      log.error(`Échec déconnexion (${logoutTest.status}): ${JSON.stringify(logoutTest.error)}`);
    }
  }

  // 9. Test des endpoints des factures d\'électricité
  log.test('Test de récupération des factures d\'électricité...');
  const electricityBillsTest = await testEndpoint('GET', '/electricity-bills', null, authToken);
  
  if (electricityBillsTest.success) {
    log.success(`Factures d\'électricité récupérées (${electricityBillsTest.data.electricityBills.length || 0} items)`);
  } else {
    log.error(`Échec récupération factures d\'électricité (${electricityBillsTest.status}): ${JSON.stringify(electricityBillsTest.error)}`);
  }

  // 10. Test de création d\'une facture d\'électricité
  log.test('Test de création d\'une facture d\'électricité...');
  const newElectricityBill = {
    provider: 'Test Provider',
    billDate: '2025-09-05',
    periodStart: '2025-08-01',
    periodEnd: '2025-08-31',
    consumptionKwh: 100,
    amount: 50.5,
    isPaid: false,
  };
  const createElectricityBillTest = await testEndpoint('POST', '/electricity-bills', newElectricityBill, authToken);
  let newBillId = null;

  if (createElectricityBillTest.success) {
    log.success('Facture d\'électricité créée avec succès');
    newBillId = createElectricityBillTest.data.electricityBill.id;
  } else {
    log.error(`Échec création facture d\'électricité (${createElectricityBillTest.status}): ${JSON.stringify(createElectricityBillTest.error)}`);
  }

  // 11. Test de récupération d\'une facture d\'électricité par ID
  if (newBillId) {
    log.test(`Test de récupération de la facture d\'électricité ID: ${newBillId}...`);
    const getElectricityBillTest = await testEndpoint('GET', `/electricity-bills/${newBillId}`, null, authToken);

    if (getElectricityBillTest.success) {
      log.success('Facture d\'électricité récupérée avec succès');
    } else {
      log.error(`Échec récupération facture d\'électricité (${getElectricityBillTest.status}): ${JSON.stringify(getElectricityBillTest.error)}`);
    }
  }

  // 12. Test de mise à jour d\'une facture d\'électricité
  if (newBillId) {
    log.test(`Test de mise à jour de la facture d\'électricité ID: ${newBillId}...`);
    const updatedElectricityBill = {
      isPaid: true,
    };
    const updateElectricityBillTest = await testEndpoint('PUT', `/electricity-bills/${newBillId}`, updatedElectricityBill, authToken);

    if (updateElectricityBillTest.success) {
      log.success('Facture d\'électricité mise à jour avec succès');
    } else {
      log.error(`Échec mise à jour facture d\'électricité (${updateElectricityBillTest.status}): ${JSON.stringify(updateElectricityBillTest.error)}`);
    }
  }

  // 13. Test de suppression d\'une facture d\'électricité
  if (newBillId) {
    log.test(`Test de suppression de la facture d\'électricité ID: ${newBillId}...`);
    const deleteElectricityBillTest = await testEndpoint('DELETE', `/electricity-bills/${newBillId}`, null, authToken);

    if (deleteElectricityBillTest.success) {
      log.success('Facture d\'électricité supprimée avec succès');
    } else {
      log.error(`Échec suppression facture d\'électricité (${deleteElectricityBillTest.status}): ${JSON.stringify(deleteElectricityBillTest.error)}`);
    }
  }

  // 14. Test des statistiques des factures d\'électricité
  log.test('Test de récupération des statistiques des factures d\'électricité...');
  const electricityStatsTest = await testEndpoint('GET', '/electricity-bills/stats', null, authToken);
  
  if (electricityStatsTest.success) {
    log.success('Statistiques des factures d\'électricité récupérées avec succès');
  } else {
    log.error(`Échec récupération statistiques des factures d\'électricité (${electricityStatsTest.status}): ${JSON.stringify(electricityStatsTest.error)}`);
  }

  console.log('\x1b[1m\n✨ Tests terminés\n\x1b[0m');
}

// Exécution des tests
runTests().catch((error) => {
  log.error(`Erreur générale: ${error.message}`);
  process.exit(1);
});
