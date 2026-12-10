import 'package:flutter/material.dart';
import 'package:proyecto_flutter/features/rrhh/trabajadores/widgets/widgets_editar_empleado.dart';

class EditarEmpleadoRRHHScreen extends StatelessWidget {
  final String empleadoId;

  const EditarEmpleadoRRHHScreen({super.key, required this.empleadoId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              
              const ContainerEditarEmpleadoUno(),

              const SizedBox(height: 20),

              
              ContainerEditarEmpleadoDos(empleadoId: empleadoId),
            ],
          ),
        ),
      ),
    );
  }
}
