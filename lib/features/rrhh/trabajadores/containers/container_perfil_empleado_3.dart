import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class ContainerPerfilEmpleadoTres extends StatelessWidget {
  final String empleadoId;

  const ContainerPerfilEmpleadoTres({super.key, required this.empleadoId});

  String _formatearFecha(dynamic fecha) {
    if (fecha is Timestamp) {
      return DateFormat('dd/MM/yyyy HH:mm').format(fecha.toDate());
    }
    return fecha?.toString() ?? 'N/A';
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('empleados')
          .doc(empleadoId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(color: Color(0xFF2E7D32)));
        }

        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Center(child: Text('Sin datos de perfil psicológico.'));
        }

        final data = snapshot.data!.data() as Map<String, dynamic>? ?? {};
        final bool esDerivado = data['derivado'] ?? false;
        final estado = data['estado'] ?? 'Sin estado';
        final derivacionFecha = data['derivacionFecha'];
        final List informesRaw = data['informes'] ?? [];

        List informesOrdenados = List.from(informesRaw);

        informesOrdenados.sort((a, b) {
          final fechaA = a['fecha_subida'];
          final fechaB = b['fecha_subida'];
          
          if (fechaA is Timestamp && fechaB is Timestamp) {
            return fechaB.compareTo(fechaA); 
          }
          return b['fecha_subida'].toString().compareTo(a['fecha_subida'].toString()); 
        });

  
        final informesUltimosCuatro = informesOrdenados.take(4).toList();

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFE8F5E9),
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Perfil Psicológico',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2E7D32),
                ),
              ),
              const SizedBox(height: 12),

              if (esDerivado) ...[
                Row(
                  children: [
                    const Icon(Icons.assignment_ind, color: Color(0xFF2E7D32)),
                    const SizedBox(width: 8),
                    Text('Estado: $estado',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.calendar_today,
                        color: Color(0xFF2E7D32), size: 18),
                    const SizedBox(width: 8),
                    Text('Derivado el: ${_formatearFecha(derivacionFecha)}'),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.attach_file, color: Color(0xFF2E7D32)),
                    const SizedBox(width: 8),
                    Text('Informes adjuntos totales: ${informesRaw.length}'),
                  ],
                ),
              ] else ...[
                const Text(
                  'Este empleado aún no tiene informes psicológicos registrados.',
                  style: TextStyle(color: Colors.black87),
                ),
              ],

              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final controller = TextEditingController();
                    await showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (context) {
                        String? errorMessage;

                        return StatefulBuilder(
                          builder: (context, setState) {
                            return AlertDialog(
                              title: const Text('Derivar al psicólogo'),
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  TextField(
                                    controller: controller,
                                    decoration: const InputDecoration(
                                      labelText: 'Correo del psicólogo',
                                      hintText: 'ej: psicologo@empresa.example.test',
                                    ),
                                  ),
                                  if (errorMessage != null) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      errorMessage!,
                                      style: const TextStyle(
                                          color: Colors.red, fontSize: 13),
                                    ),
                                  ],
                                ],
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Cancelar'),
                                ),
                                ElevatedButton(
                                  onPressed: () async {
                                    final email = controller.text.trim();

                                    final regex = RegExp(r'^[\w\.-]+@[\w\.-]+\.\w+$');
                                    if (!regex.hasMatch(email)) {
                                      setState(() {
                                        errorMessage =
                                            'El correo ingresado no tiene un formato válido.';
                                      });
                                      return;
                                    }

                                    final query = await FirebaseFirestore.instance
                                        .collection('trabajadores')
                                        .where('rol', isEqualTo: 'psicologo')
                                        .where('email', isEqualTo: email)
                                        .limit(1)
                                        .get();

                                    if (query.docs.isEmpty) {
                                      setState(() {
                                        errorMessage =
                                            'El correo ingresado no corresponde a ningún psicólogo de la empresa.';
                                      });
                                      return;
                                    }

                                    await FirebaseFirestore.instance
                                        .collection('empleados')
                                        .doc(empleadoId)
                                        .update({
                                      'derivado': true,
                                      'psicologoEmail': email,
                                      'derivacionFecha': Timestamp.now(),
                                      'estado': 'Pendiente',
                                    });

                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                              'Empleado derivado al psicólogo: $email'),
                                          backgroundColor: Colors.green,
                                        ),
                                      );
                                    }

                                    Navigator.pop(context); 
                                  },
                                  child: const Text('Derivar'),
                                ),
                              ],
                            );
                          },
                        );
                      },
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.send),
                  label: const Text('Derivar al psicólogo',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),

              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Historial de Informes',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  if (informesRaw.length > 4)
                    const Text(
                      '(Últimos 4)',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                        fontStyle: FontStyle.italic
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),

              informesUltimosCuatro.isEmpty
                  ? const Text(
                      'No se registran informes cargados.',
                      style: TextStyle(color: Colors.black54),
                    )
                  : Column(
                      children: informesUltimosCuatro.map((inf) {
                        return Container(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: const [
                              BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 4,
                                  offset: Offset(0, 2)),
                            ],
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.picture_as_pdf,
                                  color: Colors.redAccent),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(inf['nombre_archivo'] ?? 'PDF',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600)),
                                    Text(
                                        'Subido: ${_formatearFecha(inf['fecha_subida'])}',
                                        style: const TextStyle(
                                            color: Colors.black54,
                                            fontSize: 13)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
            ],
          ),
        );
      },
    );
  }
}