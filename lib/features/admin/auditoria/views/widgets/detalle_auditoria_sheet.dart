import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:proyecto_flutter/features/admin/auditoria/views/widgets/auditoria_ui_helpers.dart';

class DetalleAuditoriaSheet extends StatelessWidget {
  final Map<String, dynamic> data;
  const DetalleAuditoriaSheet({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final String tipo = data['tipo'] ?? 'otro';
    final String quien = data['quien'] ?? 'Sistema';
    final String descripcion = data['descripcion'] ?? '';
    final String? rolAnterior = data['rolAnterior'];
    final String? rolNuevo = data['rolNuevo'];
    final String? modulo = data['modulo'];
    final Color color = AuditoriaUiHelpers.colorPorTipo(tipo);
    final Color colorMod = AuditoriaUiHelpers.colorModulo(modulo);

    final Map<String, dynamic> camposAntes = Map<String, dynamic>.from(
      data['camposAntes'] ?? {},
    );
    final Map<String, dynamic> camposDespues = Map<String, dynamic>.from(
      data['camposDespues'] ?? {},
    );
    final Set<String> allKeys = {...camposAntes.keys, ...camposDespues.keys};

    String fechaStr = '';
    if (data['fecha'] != null) {
      fechaStr = DateFormat(
        "EEEE, d 'de' MMMM yyyy · HH:mm",
        'es_ES',
      ).format((data['fecha'] as Timestamp).toDate());
      fechaStr = fechaStr.substring(0, 1).toUpperCase() + fechaStr.substring(1);
    }

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (_, scrollCtrl) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 4),
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAEAEA),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(AuditoriaUiHelpers.iconPorTipo(tipo), color: color, size: 18),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Detalle del Registro',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF202124),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F3F4),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: Color(0xFF5F6368),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: Color(0xFFEAEAEA)),
              Expanded(
                child: ListView(
                  controller: scrollCtrl,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        AuditoriaUiHelpers.buildBadge(AuditoriaUiHelpers.labelTipo(tipo), color),
                        AuditoriaUiHelpers.buildBadge(AuditoriaUiHelpers.labelModulo(modulo), colorMod),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _infoRow(Icons.person_outline, 'Realizado por', quien),
                    const SizedBox(height: 12),
                    if (fechaStr.isNotEmpty)
                      _infoRow(
                        Icons.access_time_outlined,
                        'Fecha y hora',
                        fechaStr,
                      ),
                    const SizedBox(height: 12),
                    _infoRow(
                      Icons.description_outlined,
                      'Descripción completa',
                      descripcion,
                    ),

                    if (rolAnterior != null && rolNuevo != null) ...[
                      const SizedBox(height: 20),
                      _seccionTitulo(
                        'Cambio de Rol',
                        Icons.manage_accounts_outlined,
                        color,
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9F9F9),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFEAEAEA)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AuditoriaUiHelpers.buildRolChip(rolAnterior, isOld: true),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 10),
                              child: Icon(
                                Icons.arrow_forward_ios_rounded,
                                color: Color(0xFF757575),
                                size: 12,
                              ),
                            ),
                            AuditoriaUiHelpers.buildRolChip(rolNuevo, isOld: false),
                          ],
                        ),
                      ),
                    ],

                    if (allKeys.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      _seccionTitulo(
                        '${allKeys.length} campo${allKeys.length > 1 ? "s" : ""} modificado${allKeys.length > 1 ? "s" : ""}',
                        Icons.compare_arrows_outlined,
                        color,
                      ),
                      const SizedBox(height: 10),
                      ...allKeys.map(
                        (campo) => _campoDiff(
                          campo: campo,
                          antes: camposAntes[campo]?.toString() ?? '—',
                          despues: camposDespues[campo]?.toString() ?? '—',
                          color: color,
                        ),
                      ),
                    ],

                    if (allKeys.isEmpty && rolAnterior == null) ...[
                      const SizedBox(height: 20),
                      _seccionTitulo(
                        'Información adicional',
                        Icons.info_outline,
                        const Color(0xFF5F6368),
                      ),
                      const SizedBox(height: 10),
                      ..._extraFields(data),
                    ],
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _infoRow(IconData icon, String label, String value) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 15, color: const Color(0xFF5F6368)),
      const SizedBox(width: 8),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF5F6368),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF202124),
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _seccionTitulo(String titulo, IconData icon, Color color) => Row(
    children: [
      Icon(icon, size: 15, color: color),
      const SizedBox(width: 6),
      Text(
        titulo,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    ],
  );

  Widget _campoDiff({
    required String campo,
    required String antes,
    required String despues,
    required Color color,
  }) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFFEAEAEA)),
      color: Colors.white,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: const BoxDecoration(
            color: Color(0xFFF9F9F9),
            borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
            border: Border(bottom: BorderSide(color: Color(0xFFEAEAEA))),
          ),
          child: Text(
            campo,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
              color: Color(0xFF202124),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.remove_circle_outline,
                          size: 12,
                          color: Color(0xFFC62828),
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Antes',
                          style: TextStyle(
                            fontSize: 10,
                            color: Color(0xFF757575),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF5F5),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(0xFFFFCDD2).withOpacity(0.5),
                        ),
                      ),
                      child: Text(
                        antes,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFFC62828),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 12,
                  color: Color(0xFF757575),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.add_circle_outline,
                          size: 12,
                          color: AuditoriaUiHelpers.verdeBoton,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Después',
                          style: TextStyle(
                            fontSize: 10,
                            color: AuditoriaUiHelpers.colorPorTipo('creacion_usuario'),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AuditoriaUiHelpers.verdeBoton.withOpacity(0.2)),
                      ),
                      child: Text(
                        despues,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AuditoriaUiHelpers.verdeBoton,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  List<Widget> _extraFields(Map<String, dynamic> data) {
    final campos = {
      'Nombre': data['nombre'],
      'Email': data['email'],
      'Rol': data['rol'],
      'Activo': data['activo'] != null ? (data['activo'] ? 'Sí' : 'No') : null,
      'Título capacitación': data['titulo'],
      'Empleado': data['empleado'],
      'Estado derivación': data['estado'],
      'Motivo': data['motivo'],
    };

    return campos.entries
      .where((e) => e.value != null && e.value.toString().isNotEmpty)
      .map(
        (e) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _infoRow(Icons.info_outline, e.key, e.value.toString()),
        ),
      )
      .toList();
  }
}
