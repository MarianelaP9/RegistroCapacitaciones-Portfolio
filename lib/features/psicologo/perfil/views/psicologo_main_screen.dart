
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:proyecto_flutter/features/psicologo/dashboard/views/psicologo_dashboard_screen.dart';
import 'package:proyecto_flutter/features/psicologo/derivaciones/views/psicologo_derivaciones_screen.dart';
import 'package:proyecto_flutter/features/psicologo/historial/views/psicologo_historial_screen.dart';
import 'package:proyecto_flutter/shared/widgets/custom_psicologo_bottom_nav_bar.dart';

import 'package:proyecto_flutter/features/psicologo/perfil/containers/container_perfil_psicologo_1.dart';
import 'package:proyecto_flutter/features/psicologo/perfil/containers/container_perfil_psicologo_2.dart';
import 'package:proyecto_flutter/features/psicologo/perfil/containers/container_perfil_psicologo_3.dart';
import 'package:proyecto_flutter/features/psicologo/perfil/containers/container_perfil_psicologo_4.dart';
import 'package:proyecto_flutter/features/psicologo/perfil/containers/container_perfil_psicologo_5.dart';
import 'package:proyecto_flutter/features/psicologo/perfil/containers/container_perfil_psicologo_6.dart';
import 'package:proyecto_flutter/features/psicologo/perfil/containers/container_perfil_psicologo_7.dart';

class PsicologoMainScreen extends StatefulWidget {
  const PsicologoMainScreen({super.key});

  @override
  State<PsicologoMainScreen> createState() => _PsicologoMainScreenState();
}

class _PsicologoMainScreenState extends State<PsicologoMainScreen> {
  int _currentIndex = 0;
  int _dashboardRefreshTrigger = 0;
  late Future<Map<String, dynamic>?> _perfilTrabajadorFuture;

  
  String? _filtroEstadoActual;

  @override
  void initState() {
    super.initState();
    _perfilTrabajadorFuture = _obtenerDatosPsicologo();
  }

  Future<Map<String, dynamic>?> _obtenerDatosPsicologo() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        var doc = await FirebaseFirestore.instance
            .collection('trabajadores')
            .doc(user.uid)
            .get();

        if (doc.exists && doc.data() != null) {
          return doc.data();
        }
      }
    } catch (e) {

    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      PsicologoDashboardScreen(
        key: ValueKey('dashboard_$_dashboardRefreshTrigger'),
        
        onCambiarPestana: (index, filtro) {
          setState(() {
            _currentIndex = index;
            _filtroEstadoActual = filtro; 
          });
        },
      ),
      
      PsicologoDerivacionesScreen(
        key: ValueKey('derivaciones_filter_$_filtroEstadoActual'),
        filtroEstado: _filtroEstadoActual,
      ),
      const PsicologoHistorialScreen(),

      FutureBuilder<Map<String, dynamic>?>(
        future: _perfilTrabajadorFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const ContainerPerfilPsicologoCinco();
          }

          final datosReales =
              snapshot.data ??
              ContainerPerfilPsicologoSeis.obtenerDatosPorDefecto();

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 14.0,
              ),
              child: Column(
                children: [
                  ContainerPerfilPsicologoUno(datos: datosReales),
                  const SizedBox(height: 16),
                  ContainerPerfilPsicologoDos(datos: datosReales),
                  const SizedBox(height: 16),
                  ContainerPerfilPsicologoTres(datos: datosReales),
                  const SizedBox(height: 24),
                  const ContainerPerfilPsicologoSiete(),
                  const SizedBox(height: 16),
                  const ContainerPerfilPsicologoCuatro(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F4),
      appBar: _currentIndex == 2 || _currentIndex == 3
          ? AppBar(
              automaticallyImplyLeading: false,
              title: Text(
                _currentIndex == 2 ? 'Historial de Informes' : 'Mi Perfil',
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
              backgroundColor: Colors.white,
              elevation: 0,
              centerTitle: false,
            )
          : null,
      body: IndexedStack(index: _currentIndex, children: screens),
      bottomNavigationBar: CustomPsicologoBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
            _dashboardRefreshTrigger++;
            
            if (index != 1) {
              _filtroEstadoActual = null;
            }
          });
        },
      ),
    );
  }
}