import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'services/servicio_autenticacion.dart';
import 'screens/pantalla_login.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializa AuthService con la URL de tu backend
  final authService = AuthService(
    baseUrl: 'http://10.0.2.2:8000', // ⚡ usa 10.0.2.2 para emulador Android
  );

  // Revisar si ya hay un token guardado
  final token = await authService.getAccessToken();
  final isLogged = token != null;

  runApp(MyApp(authService: authService, isLogged: isLogged));
}

class MyApp extends StatelessWidget {
  final AuthService authService;
  final bool isLogged;
  const MyApp({super.key, required this.authService, required this.isLogged});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Condominio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: isLogged
          ? HomeScreen(authService: authService)
          : LoginScreen(authService: authService),
    );
  }
}
