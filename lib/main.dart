import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'follow_paws_provider.dart';
import 'login.dart';
import 'registro.dart';
import 'inicio.dart';
import 'historial_clinico.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => FollowPawsProvider(),
      child: const FollowPawsApp(),
    ),
  );
}

class FollowPawsApp extends StatelessWidget {
  const FollowPawsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Follow Paws',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const Login(),
        '/registro': (context) => const Registro(),
        '/inicio': (context) => const Inicio(),
        '/historial': (context) => const HistorialClinico(),
      },
    );
  }
}