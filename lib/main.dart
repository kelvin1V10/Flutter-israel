import 'package:flutter/material.dart';
import 'screens/cadastrar_sensor.dart'; 

void main() {
  runApp(const AppMonitoramento());
}

class AppMonitoramento extends StatelessWidget {
  const AppMonitoramento({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sistema de Monitoramento Kelvin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        useMaterial3: false, 
      ),
      home: const TelaRegistroPonto(),
    );
  }
}