import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // <--- Pastikan baris ini wujud untuk membaca fail konfigurasi anda!
import 'screens/login_screen.dart';
import 'screens/task_list_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';

void main() async {
  // 1. Memastikan binding Flutter sedia sebelum Firebase bermula
  WidgetsFlutterBinding.ensureInitialized();
  
  // 2. Memasukkan DefaultFirebaseOptions supaya platform Web/Edge boleh berhubung
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(const MyTaskManagerApp());
}

class MyTaskManagerApp extends StatelessWidget {
  const MyTaskManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Task Manager',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        useMaterial3: true,
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasData) {
            return const TaskListScreen();
          }
          return const LoginScreen();
        },
      ),
    );
  }
}