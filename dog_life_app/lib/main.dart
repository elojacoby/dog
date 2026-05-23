import 'package:flutter/material.dart';
import 'package:dog_life_app/telas/home_screen.dart'; // Ajuste o nome do import se sua tela principal tiver outro nome

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dog Life',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.orange,
        fontFamily: 'Nunito'
      ),
      home: const HomeScreen(), // Aqui ele chama a sua tela principal do app
    );
  }
}