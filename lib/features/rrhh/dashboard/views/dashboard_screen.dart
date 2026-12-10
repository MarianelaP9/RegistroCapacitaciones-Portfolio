import 'package:flutter/material.dart';
import 'package:proyecto_flutter/features/rrhh/dashboard/widgets/widgets_dashboard.dart';

class DashboardPage extends StatelessWidget {
  
  final VoidCallback onVerEmpleados;
  final ValueChanged<String> onVerCapacitaciones;

  const DashboardPage({
    super.key,
    required this.onVerEmpleados,
    required this.onVerCapacitaciones,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 20), 
        child: Column(
          children: [
            const ContainerDashboardUno(),
            const SizedBox(height: 16),
            
            ContainerDashboardDos(
              onVerEmpleados: onVerEmpleados,
              onVerCapacitaciones: onVerCapacitaciones,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}