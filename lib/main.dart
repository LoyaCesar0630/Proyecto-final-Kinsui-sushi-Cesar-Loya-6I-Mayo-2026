import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';

// Importaciones de Providers
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/shop_provider.dart';

// Importación de Pantalla Inicial
import 'screens/intro_screen.dart';
import 'theme/colors.dart';

void main() async {
  // Asegura que los bindings de los widgets estén listos antes de inicializar Firebase
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform
  );
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => ShopProvider()),
      ],
      child: MaterialApp(
        title: 'Kinsui Express',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          // Fondo general de la aplicación configurado en Blanco
          scaffoldBackgroundColor: AppColors.fondoBlanco,
          // Color primario de la app (Café)
          primaryColor: AppColors.primaryCafe,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primaryCafe,
            primary: AppColors.primaryCafe,
            secondary: AppColors.accentNegro,
          ),
          // Estilo predeterminado de inputs para mantener la consistencia café
          inputDecorationTheme: const InputDecorationTheme(
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.primaryCafe),
            ),
            labelStyle: TextStyle(color: AppColors.primaryCafe),
          ),
          useMaterial3: true,
        ),
        home: const IntroScreen(),
      ),
    );
  }
}