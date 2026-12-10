
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ContainerDerivacionesContador extends StatelessWidget {
  final String? psicologoEmail;
  final String? filtroEstado; 

  const ContainerDerivacionesContador({
    super.key,
    required this.psicologoEmail,
    this.filtroEstado, 
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('empleados')
          .where('derivado', isEqualTo: true)
          .where('psicologoEmail', isEqualTo: psicologoEmail)
          .snapshots(),
      builder: (context, snapshot) {
        int contadorDinamico = 0;
        
        
        Color backgroundColor = const Color(0xFF2E7D32); 
        String tituloBanner = 'Total de Casos Activos';

        
        if (filtroEstado == 'en proceso') {
          backgroundColor = const Color(0xFF1976D2); 
          tituloBanner = 'Casos En Proceso en Bandeja';
        } else if (filtroEstado == 'pendientes') {
          backgroundColor = const Color.fromARGB(255, 233, 147, 62); 
          tituloBanner = 'Casos Pendientes en Bandeja';
        }

        
        if (snapshot.hasData && snapshot.data != null) {
          for (var doc in snapshot.data!.docs) {
            final datos = doc.data() as Map<String, dynamic>;
            String estadoLimpio = (datos['estado'] ?? 'Pendiente')
                .toString()
                .trim()
                .toLowerCase();

            
            if (filtroEstado == 'en proceso') {
              if (estadoLimpio == 'en proceso' || estadoLimpio == 'activo') {
                contadorDinamico++;
              }
            } else if (filtroEstado == 'pendientes') {
              if (estadoLimpio != 'en proceso' && estadoLimpio != 'activo' && estadoLimpio != 'completado') {
                contadorDinamico++;
              }
            } else {
              if (estadoLimpio != 'completado') {
                contadorDinamico++;
              }
            }
          }
        }

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: backgroundColor, 
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tituloBanner, 
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$contadorDinamico', 
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}