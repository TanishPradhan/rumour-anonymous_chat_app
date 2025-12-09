import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:rumour/data/dao/user_identity_data_source.dart';
import 'package:rumour/firebase_options.dart';
import 'package:rumour/injection/injection.dart';
import 'package:rumour/presentation/splash_screen.dart';
import 'package:rumour/utils/colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Enable offline persistence
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
  );

  // Dependency injection (GetIt)
  Injection().inject();

  // Hive init
  await Hive.initFlutter();
  await mainModule<UserIdentityDataSource>().init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        scaffoldBackgroundColor: CustomColors.backgroundColor,
      ),
      home: const SplashScreen(),
    );
  }
}
