import 'dart:async';
import 'package:car_fixer/utils/shared_preferences_helper.dart';
import 'package:car_fixer/view/auth_screen.dart';
import 'package:car_fixer/view/dashboard.dart';
import 'package:car_fixer/view_model/appointment_view_model.dart';
import 'package:car_fixer/view_model/auth_view_model.dart';
import 'package:car_fixer/view_model/car_view_model.dart';
import 'package:car_fixer/view_model/notification_view_model.dart';
import 'package:car_fixer/view_model/service_view_model.dart';
import 'package:car_fixer/view_model/user_view_model.dart';
import 'package:car_fixer/view_model/workshop_view_model.dart';
import 'package:car_fixer/services/firebase_notification_listener.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'firebase_options.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

Future<void> main() async {
  tz.initializeTimeZones();
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  Stripe.publishableKey = 'pk_test_51S9AJLRrMeLQBy4k0ezF7qqG9mTwtpphMCnoliZ7weiP8j8TM3zlHa0VJGXpGrP0im9HiJ2wgbbA1BhSVA30pWOv00aZLMT0qB';


  await SharedPreferencesHelper.init();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => WorkshopViewModel()),
        ChangeNotifierProvider(create: (context) => ServiceViewModel()),
        ChangeNotifierProvider(create: (context) => CarViewModel()),
        ChangeNotifierProvider(create: (context) => AuthViewModel()),
        ChangeNotifierProvider(create: (context) => AppointmentViewModel()),
        ChangeNotifierProvider(create: (context) => NotificationViewModel()),
        ChangeNotifierProvider(create: (context) => UserViewModel()),
      ],
      child: const CarFixerApp(),
    ),
  );
}

class CarFixerApp extends StatefulWidget {
  const CarFixerApp({super.key});

  @override
  State<CarFixerApp> createState() => _CarFixerAppState();
}

class _CarFixerAppState extends State<CarFixerApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Initialize Firebase listener for automatic notifications
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeFirebaseListener();
    });
  }

  void _initializeFirebaseListener() async {
    try {
      // Use the improved initialization method
      FirebaseNotificationListener.initializeWithRetry();
      debugPrint('🚀 Firebase notification listener initialized successfully');
    } catch (e) {
      debugPrint('❌ Failed to initialize Firebase listener: $e');
      // Retry after a delay if initialization fails
      Timer(const Duration(seconds: 5), () {
        _initializeFirebaseListener();
      });
    }
  }

  @override
  void dispose() {
    // Clean up Firebase listener
    FirebaseNotificationListener.cleanup();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    switch (state) {
      case AppLifecycleState.resumed:
      // Restart listener when app comes back to foreground
        debugPrint('📱 App resumed - restarting notification listener');
        Future.delayed(const Duration(milliseconds: 500), () {
          FirebaseNotificationListener.initializeWithRetry();
        });
        break;

      case AppLifecycleState.paused:
      // Optionally keep listener running in background for notifications
      // You can uncomment the next line if you want to stop listener when paused
      // FirebaseNotificationListener.stopListening();
        debugPrint('⏸️ App paused - listener continues running');
        break;

      case AppLifecycleState.inactive:
        debugPrint('😴 App inactive');
        break;

      case AppLifecycleState.detached:
      // Clean up when app is terminated
        FirebaseNotificationListener.cleanup();
        debugPrint('🛑 App detached - cleaned up notification listener');
        break;

      case AppLifecycleState.hidden:
        debugPrint('🫥 App hidden');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CarFixer',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'SF Pro Display',
      ),
      home: const AuthWrapper(),
      routes: {
        '/login': (context) => const AuthScreen(),
        '/home': (context) => const Dashboard(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({Key? key}) : super(key: key);

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    final carViewModel = Provider.of<CarViewModel>(context, listen: false);
    final notificationViewModel = Provider.of<NotificationViewModel>(context, listen: false);

    try {
      // Initialize auth view model first
      await authViewModel.init();

      // If user is logged in, initialize other services
      if (authViewModel.isUserLoggedIn() && authViewModel.currentUser != null) {
        final userId = authViewModel.currentUser!.userId;

        // Initialize car data
        carViewModel.setCurrentUserId(userId);
        await carViewModel.loadUserCars(userId);

        // Initialize notifications for the user
        await notificationViewModel.initializeForUser(userId);
        debugPrint('✅ Initialized notifications for user: $userId');

        // Refresh status tracking in Firebase listener
        await FirebaseNotificationListener.refreshStatusTracking();
        debugPrint('✅ Refreshed Firebase listener status tracking');
      }

      setState(() {
        _isInitialized = true;
      });
    } catch (e) {
      debugPrint('❌ Error initializing app: $e');
      setState(() {
        _isInitialized = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Initializing CarFixer...'),
            ],
          ),
        ),
      );
    }

    return Consumer<AuthViewModel>(
      builder: (context, authViewModel, child) {
        if (authViewModel.isUserLoggedIn()) {
          return const Dashboard();
        } else {
          return const AuthScreen();
        }
      },
    );
  }
}