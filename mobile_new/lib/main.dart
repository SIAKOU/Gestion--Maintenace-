// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:maintenance_pro/core/config/app_config.dart';
import 'package:maintenance_pro/core/services/service_initializer.dart';
import 'package:maintenance_pro/core/utils/logger.dart';
import 'package:maintenance_pro/injection_container.dart';
import 'package:maintenance_pro/presentation/blocs/auth/auth_bloc.dart';
import 'package:maintenance_pro/presentation/blocs/machine/machine_bloc.dart';
import 'package:maintenance_pro/presentation/blocs/maintenance/maintenance_bloc.dart';
import 'package:maintenance_pro/presentation/blocs/report/report_bloc.dart';
import 'package:maintenance_pro/presentation/blocs/user/user_bloc.dart';
import 'package:maintenance_pro/presentation/pages/auth/splash_page.dart';
import 'package:maintenance_pro/presentation/pages/auth/login_page.dart';
import 'package:maintenance_pro/presentation/pages/machines/machines_list_page.dart';
import 'package:maintenance_pro/presentation/pages/maintenance/maintenance_list_page.dart';
import 'package:maintenance_pro/presentation/pages/reports/reports_list_page.dart';
import 'package:maintenance_pro/presentation/pages/settings/settings_page.dart';
import 'package:maintenance_pro/presentation/widgets/common/app_bottom_nav.dart';
import 'package:maintenance_pro/theme/app_theme.dart';
import 'package:maintenance_pro/core/services/simple_auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Configuration de l'orientation
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  // Configuration de la barre de statut
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  
  // Initialisation des services et injection des dépendances
  await _initializeApp();
  
  runApp(const MaintenanceProApp());
}

Future<void> _initializeApp() async {
  try {
    // Initialisation du conteneur d'injection de dépendances
    await initializeDependencies();
    
    // Initialisation des services
    await ServiceInitializer.initialize();
    
    // Affichage de la configuration en mode debug
    AppConfig.printConfig();
    
    Logger.info('Application initialisée avec succès', 'Main');
  } catch (e, stackTrace) {
    Logger.error('Erreur lors de l\'initialisation de l\'application', 'Main', e);
    Logger.error('StackTrace: $stackTrace', 'Main');
  }
}

class MaintenanceProApp extends StatelessWidget {
  const MaintenanceProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) => sl<AuthBloc>(),
        ),
        BlocProvider<UserBloc>(
          create: (context) => sl<UserBloc>(),
        ),
        BlocProvider<MachineBloc>(
          create: (context) => sl<MachineBloc>(),
        ),
        BlocProvider<MaintenanceBloc>(
          create: (context) => sl<MaintenanceBloc>(),
        ),
        BlocProvider<ReportBloc>(
          create: (context) => sl<ReportBloc>(),
        ),
      ],
      child: MaterialApp(
        title: 'Maintenance Pro',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        
        // Configuration de la localisation
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('fr', 'FR'),
          Locale('en', 'US'),
        ],
        locale: const Locale('fr', 'FR'),
        
        // Routes de navigation
        initialRoute: '/',
        routes: _buildRoutes(),
        onGenerateRoute: _generateRoute,
      ),
    );
  }

  Map<String, WidgetBuilder> _buildRoutes() {
    return {
      '/': (context) => const SplashScreen(),
      '/login': (context) => const LoginPage(),
      '/main': (context) => const MainLayout(),
      '/dashboard': (context) => const DashboardPage(),
      '/machines': (context) => const MachinesListPage(),
      '/maintenance': (context) => const MaintenanceListPage(),
      '/reports': (context) => const ReportsListPage(),
      '/settings': (context) => const SettingsPage(),
    };
  }

  Route<dynamic>? _generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/machine-detail':
        final machineId = settings.arguments as String?;
        if (machineId != null) {
          return MaterialPageRoute(
            builder: (context) => MachineDetailPage(machineId: machineId),
            settings: settings,
          );
        }
        break;
        
      case '/maintenance-detail':
        final maintenanceId = settings.arguments as String?;
        if (maintenanceId != null) {
          return MaterialPageRoute(
            builder: (context) => MaintenanceDetailPage(maintenanceId: maintenanceId),
            settings: settings,
          );
        }
        break;
        
      case '/report-detail':
        final reportId = settings.arguments as String?;
        if (reportId != null) {
          return MaterialPageRoute(
            builder: (context) => ReportDetailPage(reportId: reportId),
            settings: settings,
          );
        }
        break;
    }
    
    // Route par défaut si aucune correspondance
    return MaterialPageRoute(
      builder: (context) => const NotFoundPage(),
      settings: settings,
    );
  }
}

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> 
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    
    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    ));
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              colorScheme.primary.withValues(alpha: 0.1),
              colorScheme.secondary.withValues(alpha: 0.05),
            ],
          ),
        ),
        child: SafeArea(
          child: AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Logo et icône
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: colorScheme.primary.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.precision_manufacturing_rounded,
                            size: 80,
                            color: colorScheme.primary,
                          ),
                        ),
                        
                        const SizedBox(height: 32),
                        
                        // Titre principal
                        Text(
                          'FACAM Maintenance',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onSurface,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Sous-titre
                        Text(
                          'Application de gestion de maintenance industrielle',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: colorScheme.onSurface.withValues(alpha: 0.7),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        
                        const SizedBox(height: 8),
                        
                        // Version
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            'Version 1.0.0',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colorScheme.onPrimaryContainer,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 48),
                        
                        // Statut
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.check_circle_rounded,
                              color: Colors.green,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Application prête à l\'utilisation',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.green,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: 48),
                        
                        // Boutons d'action
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () {
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(
                                    builder: (context) => const MaintenanceHomePage(),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.rocket_launch_rounded),
                              label: const Text(
                                'Démarrer l\'application',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            
                            const SizedBox(height: 16),
                            
                            OutlinedButton.icon(
                              onPressed: () {
                                _showAboutDialog(context);
                              },
                              icon: const Icon(Icons.info_outline_rounded),
                              label: const Text('À propos'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
  
  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.info_outline_rounded),
              SizedBox(width: 8),
              Text('À propos'),
            ],
          ),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'FACAM Maintenance Pro',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              SizedBox(height: 8),
              Text('Version: 1.0.0'),
              Text('Développé pour la gestion de maintenance industrielle'),
              SizedBox(height: 16),
              Text(
                'Fonctionnalités:',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              Text('• Gestion des équipements'),
              Text('• Planification de la maintenance'),
              Text('• Suivi des interventions'),
              Text('• Rapports et analyses'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Fermer'),
            ),
          ],
        );
      },
    );
  }
}

class MaintenanceHomePage extends StatefulWidget {
  const MaintenanceHomePage({super.key});

  @override
  State<MaintenanceHomePage> createState() => _MaintenanceHomePageState();
}

class _MaintenanceHomePageState extends State<MaintenanceHomePage> {
  int _selectedIndex = 0;
  
  final List<Widget> _pages = [
    const DashboardPage(),
    const EquipmentPage(),
    const MaintenancePage(),
    const ReportsPage(),
  ];
  
  final List<NavigationDestination> _destinations = [
    const NavigationDestination(
      icon: Icon(Icons.dashboard_outlined),
      selectedIcon: Icon(Icons.dashboard),
      label: 'Tableau de bord',
    ),
    const NavigationDestination(
      icon: Icon(Icons.precision_manufacturing_outlined),
      selectedIcon: Icon(Icons.precision_manufacturing),
      label: 'Équipements',
    ),
    const NavigationDestination(
      icon: Icon(Icons.build_outlined),
      selectedIcon: Icon(Icons.build),
      label: 'Maintenance',
    ),
    const NavigationDestination(
      icon: Icon(Icons.analytics_outlined),
      selectedIcon: Icon(Icons.analytics),
      label: 'Rapports',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Maintenance Pro'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => _showNotifications(context),
          ),
          IconButton(
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => _showUserProfile(context),
          ),
        ],
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: _destinations,
      ),
    );
  }
  
  void _showNotifications(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.notifications_outlined),
              SizedBox(width: 8),
              Text('Notifications'),
            ],
          ),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.warning_amber_outlined, color: Colors.orange),
                title: Text('Maintenance préventive due'),
                subtitle: Text('Équipement #001 - Compresseur'),
                dense: true,
              ),
              ListTile(
                leading: Icon(Icons.info_outline, color: Colors.blue),
                title: Text('Rapport mensuel disponible'),
                subtitle: Text('Consultez les statistiques du mois'),
                dense: true,
              ),
              ListTile(
                leading: Icon(Icons.check_circle_outline, color: Colors.green),
                title: Text('Intervention terminée'),
                subtitle: Text('Équipement #005 - Pompe'),
                dense: true,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Fermer'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Toutes les notifications marquées comme lues'),
                  ),
                );
              },
              child: const Text('Tout marquer lu'),
            ),
          ],
        );
      },
    );
  }
  
  void _showUserProfile(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.account_circle_outlined),
              SizedBox(width: 8),
              Text('Profil utilisateur'),
            ],
          ),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListTile(
                leading: CircleAvatar(
                  child: Icon(Icons.person),
                ),
                title: Text(
                  'Technicien FACAM',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                subtitle: Text('maintenance@facam.com'),
                contentPadding: EdgeInsets.zero,
              ),
              SizedBox(height: 16),
              Text(
                'Informations:',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 8),
              Text('• Rôle: Technicien de maintenance'),
              Text('• Département: Production'),
              Text('• Accès: Niveau 2'),
              Text('• Dernière connexion: Aujourd\'hui'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Fermer'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Fonctionnalité de paramètres à implémenter'),
                  ),
                );
              },
              child: const Text('Paramètres'),
            ),
          ],
        );
      },
    );
  }
}

// Pages de contenu
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tableau de bord',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),
          Expanded(
            child: Center(
              child: Text(
                'Contenu du tableau de bord à implémenter',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class EquipmentPage extends StatelessWidget {
  const EquipmentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Gestion des équipements',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),
          Expanded(
            child: Center(
              child: Text(
                'Liste des équipements à implémenter',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MaintenancePage extends StatelessWidget {
  const MaintenancePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Maintenance',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),
          Expanded(
            child: Center(
              child: Text(
                'Gestion de la maintenance à implémenter',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rapports et analyses',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),
          Expanded(
            child: Center(
              child: Text(
                'Rapports et statistiques à implémenter',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Layout principal avec navigation bottom
class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  BottomNavItem _currentItem = BottomNavItem.dashboard;
  
  final Map<BottomNavItem, Widget> _pages = const {
    BottomNavItem.dashboard: DashboardPage(),
    BottomNavItem.machines: MachinesListPage(),
    BottomNavItem.maintenance: MaintenanceListPage(),
    BottomNavItem.reports: ReportsListPage(),
    BottomNavItem.profile: SettingsPage(),
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FACAM Maintenance'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: SimpleAuthService.instance.userName,
            onPressed: () => _showUserMenu(context),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Déconnexion',
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: _pages[_currentItem] ?? const DashboardPage(),
      bottomNavigationBar: AppBottomNav(
        currentItem: _currentItem,
        onItemSelected: (item) {
          setState(() {
            _currentItem = item;
          });
        },
      ),
    );
  }

  void _showUserMenu(BuildContext context) {
    final user = SimpleAuthService.instance;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Profil utilisateur'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.person),
              ),
              title: Text(user.userName),
              subtitle: Text(user.userEmail),
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 16),
            Text('Rôle: ${user.userRole}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Déconnecter'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await SimpleAuthService.instance.logout();
      if (mounted && context.mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    }
  }
}

// Page placeholder pour les détails de machines
class MachineDetailPage extends StatelessWidget {
  final String machineId;
  
  const MachineDetailPage({super.key, required this.machineId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail Machine'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.build_circle, size: 80),
            const SizedBox(height: 16),
            Text('Machine ID: $machineId'),
            const SizedBox(height: 16),
            const Text('Détail de la machine à implémenter'),
          ],
        ),
      ),
    );
  }
}

// Page placeholder pour les détails de maintenance
class MaintenanceDetailPage extends StatelessWidget {
  final String maintenanceId;
  
  const MaintenanceDetailPage({super.key, required this.maintenanceId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail Maintenance'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.build, size: 80),
            const SizedBox(height: 16),
            Text('Maintenance ID: $maintenanceId'),
            const SizedBox(height: 16),
            const Text('Détail de la maintenance à implémenter'),
          ],
        ),
      ),
    );
  }
}

// Page placeholder pour les détails de rapport
class ReportDetailPage extends StatelessWidget {
  final String reportId;
  
  const ReportDetailPage({super.key, required this.reportId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail Rapport'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.assignment, size: 80),
            const SizedBox(height: 16),
            Text('Rapport ID: $reportId'),
            const SizedBox(height: 16),
            const Text('Détail du rapport à implémenter'),
          ],
        ),
      ),
    );
  }
}

// Page 404 pour les routes non trouvées
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Page non trouvée'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 80,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            const Text(
              'Page non trouvée',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'La page que vous recherchez n\'existe pas.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/main',
                  (route) => false,
                );
              },
              child: const Text('Retour à l\'accueil'),
            ),
          ],
        ),
      ),
    );
  }
}

