import 'package:flutter/material.dart';
import 'package:proyecto_flutter/features/rrhh/trabajadores/widgets/widgets_perfil_empleado.dart';
import 'package:proyecto_flutter/shared/widgets/custom_bottom_nav_bar.dart';
import 'package:proyecto_flutter/shared/widgets/crear_burbujas.dart';

class PerfilEmpleadoScreen extends StatefulWidget {
  const PerfilEmpleadoScreen({super.key});

  @override
  State<PerfilEmpleadoScreen> createState() => _PerfilEmpleadoScreenState();
}

class _PerfilEmpleadoScreenState extends State<PerfilEmpleadoScreen> {
  bool _showBurbujas = false;

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments;
    if (args == null || args is! String) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, 'main');
      });
      return const Scaffold(
        backgroundColor: Color(0xFFF4F4F4),
        body: Center(child: CircularProgressIndicator()),
      );
    }
    final String empleadoId = args;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F4),
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 80),
              child: Column(
                children: [
                  const ContainerPerfilEmpleadoUno(),
                  const SizedBox(height: 16),
                  ContainerPerfilEmpleadoDos(empleadoId: empleadoId),
                  const SizedBox(height: 16),
                  ContainerPerfilEmpleadoTres(empleadoId: empleadoId),
                  const SizedBox(height: 16),
                  ContainerPerfilEmpleadoCuatro(empleadoId: empleadoId),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          if (_showBurbujas)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () => setState(() => _showBurbujas = false),
                child: Container(color: Colors.black.withOpacity(0.05)),
              ),
            ),
          if (_showBurbujas)
            CrearBurbujas(
              onCrearEmpleado: () {
                setState(() => _showBurbujas = false);
                Navigator.pushNamed(context, 'crear_empleado');
              },
              onCrearCapacitacion: () {
                setState(() => _showBurbujas = false);
                Navigator.pushNamed(context, 'crear_capacitacion');
              },
            ),
        ],
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 1, 
        onTap: (index) {
          if (index == 2) {
            setState(() => _showBurbujas = !_showBurbujas);
          } else {
            setState(() => _showBurbujas = false);

            if (index == 1) {
              Navigator.pop(context);
            } else {
              Navigator.pushNamedAndRemoveUntil(
                context,
                'main',
                (route) => false,
                arguments: {
                  'index': index,
                  'showBurbujas': false,
                  'returnIndex': 1,
                  'returnToProfileId': empleadoId 
                },
              );
            }
          }
        },
      ),
    );
  }
}