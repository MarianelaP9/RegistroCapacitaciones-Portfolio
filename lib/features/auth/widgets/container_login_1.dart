import 'package:flutter/material.dart';

class ContainerUno extends StatefulWidget {
  final int tipoLogin; 

  const ContainerUno({super.key, required this.tipoLogin});

  @override
  State<ContainerUno> createState() => _ContainerUnoState();
}

class _ContainerUnoState extends State<ContainerUno> {
  late String titulo;
  late String subtitulo;
  late IconData icono;
  late Color colorFondo;

  @override
  void initState() {
    super.initState();

    
    switch (widget.tipoLogin) {
      case 1:
        titulo = "Sistema RRHH";
        subtitulo = "Gestión de Recursos Humanos";
        icono = Icons.groups_2_outlined;
        colorFondo = const Color(0xFF43A047); 
        break;
      case 2:
        titulo = "Sistema RRHH";
        subtitulo = "Gestión de Administrador";
        icono = Icons.admin_panel_settings;
        colorFondo = Colors.blue; 
        break;
      case 3:
        titulo = "Sistema Médico";
        subtitulo = "Gestión de Psicólogo";
        icono = Icons.psychology;
        colorFondo = Colors.red; 
        break;
      default:
        titulo = "Sistema";
        subtitulo = "Login";
        icono = Icons.lock_outline;
        colorFondo = Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Container(
      width: screenWidth, 
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
      color: colorFondo,
      child: Column(
        children: [
          
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Icon(
              icono,
              color: Colors.white,
              size: 70,
            ),
          ),
          const SizedBox(height: 36),
          
          Text(
            titulo,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 42,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          
          Text(
            subtitulo,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 22,
            ),
          ),
        ],
      ),
    );
  }
}

