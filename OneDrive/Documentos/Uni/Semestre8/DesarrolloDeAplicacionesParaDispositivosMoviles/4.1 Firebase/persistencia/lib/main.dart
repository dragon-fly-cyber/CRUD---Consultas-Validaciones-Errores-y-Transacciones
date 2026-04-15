import 'package:flutter/material.dart';
import 'pages/lista_contactos_page.dart'; // Importamos tu nueva pantalla

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); 
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'App de Contactos',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: ListaContactosPage(), // Le decimos a Flutter que esta es la pantalla inicial
    );
  }
}