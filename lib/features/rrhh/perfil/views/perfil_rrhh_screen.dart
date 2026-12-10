import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart'; 
import 'package:proyecto_flutter/features/rrhh/perfil/widgets/widgets_perfil_rrhh.dart';

class PerfilRRHHScreen extends StatelessWidget {
  final VoidCallback? onReturnToDashboard; 

  const PerfilRRHHScreen({super.key, this.onReturnToDashboard});

  @override
  Widget build(BuildContext context) {
    
    final User? user = FirebaseAuth.instance.currentUser;
    final String currentUid = user?.uid ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F4), 
      body: currentUid.isEmpty 
          ? const Center(child: Text("No hay un usuario autenticado"))
          : SafeArea(
              child: Column(
                children: [
                  
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    color: Colors.white,
                    child: Row(
                      children: [
                        InkWell(
                          onTap: () {
                            if (onReturnToDashboard != null) {
                              onReturnToDashboard!(); 
                            } else {
                              Navigator.pop(context); 
                            }
                          },
                          child: const Icon(
                            Icons.arrow_back_ios_new,
                            color: Color(0xFF2E7D32), 
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Perfil Analista RRHH',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),

                  
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          
                          ContainerPerfilRRHHUno(uid: currentUid),
                          const SizedBox(height: 20),

                          ContainerPerfilRRHHDos(uid: currentUid),
                          const SizedBox(height: 20),

                          ContainerPerfilRRHHTres(uid: currentUid),
                          const SizedBox(height: 20),

                          const ContainerPerfilRRHHCinco(),
                          const SizedBox(height: 20),

                          
                          const ContainerPerfilRRHHCuatro(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}