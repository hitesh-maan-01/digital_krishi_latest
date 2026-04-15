import '../notification/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'screens/splash_screen.dart';
import 'screens/home_page.dart';
import 'screens/profile_page.dart';
import 'community/community_list_page.dart';
import 'Authentication/onboarding_page.dart';
import 'services/log_service.dart';
import 'store/krishi_store_page.dart';

import 'package:firebase_core/firebase_core.dart';

Future<void> main() async {
  // Ensure Flutter binding is initialized
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://rbilszglquhqzbghdvrg.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InJiaWxzemdscXVocXpiZ2hkdnJnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjM5NzUzMzMsImV4cCI6MjA3OTU1MTMzM30.irvi16r2bLYWYrre69MY4SqGQpUFlEVXCtLmsMN4Vv4',
    realtimeClientOptions: const RealtimeClientOptions(
      logLevel: RealtimeLogLevel.info,
    ),
  );

  //Initialize Firebase
  await Firebase.initializeApp(); // ADDED

  // Initialize Hive
  await Hive.initFlutter();

  // Open Hive box for storing market prices
  await Hive.openBox('marketPrices');

  //notification
  WidgetsFlutterBinding.ensureInitialized();
  await LogService.init();
  LogService.write("App Started");

  await NotificationService.init();

  runApp(const DigitalKrishiApp());
}

class DigitalKrishiApp extends StatelessWidget {
  const DigitalKrishiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Digital Krishi',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.green),
      initialRoute: '/', // Start with splash screen
      routes: {
        '/': (context) => const AuthGate(),
        '/splash': (context) => const SplashScreen(),
        '/login': (context) => const OnboardingPage(),
        '/main': (context) => const MainScreen(),
      },
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final session = Supabase.instance.client.auth.currentSession;
    if (session != null) {
      return const SplashScreen();
    } else {
      return const OnboardingPage();
    }
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const HomePage(),
    const CommunityListPage(),
    KrishiStorePage(),
    FarmerProfilePage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens.elementAt(_selectedIndex),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Community'),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: 'Store',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: const Color.fromARGB(255, 5, 150, 105),
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}
