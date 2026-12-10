import 'package:flutter/material.dart';


const _verdeDashboard = Color(0xFF388E3C);
const _bienvenido = 'Bienvenido de vuelta';
const _rolUsuario = 'Jefe de RRHH';

class ContainerDashboardUno extends StatelessWidget {
  const ContainerDashboardUno({super.key});

  


  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 40),
      decoration: const BoxDecoration(
        color: _verdeDashboard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            _bienvenido,
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
            ),
          ),
          SizedBox(height: 12),
          Text(
            _rolUsuario,
            style: TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 20),
          
        ],
      ),
    );
  }
}