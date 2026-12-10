import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:proyecto_flutter/features/admin/auditoria/views/widgets/auditoria_ui_helpers.dart';

class EventCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback onTap;

  const EventCard({
    super.key,
    required this.data,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final String tipo = data['tipo'] ?? 'otro';
    final String quien = data['quien'] ?? 'Sistema';
    final String? rolAnterior = data['rolAnterior'];
    final String? rolNuevo = data['rolNuevo'];
    final String? modulo = data['modulo'];
    final bool tieneDetalle =
        data['camposAntes'] != null || data['camposDespues'] != null;
    final Color color = AuditoriaUiHelpers.colorPorTipo(tipo);
    final Color colorMod = AuditoriaUiHelpers.colorModulo(modulo);

    String fechaStr = '';
    if (data['fecha'] != null) {
      fechaStr = DateFormat(
        "d MMM, HH:mm",
        'es_ES',
      ).format((data['fecha'] as Timestamp).toDate());
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFEAEAEA), width: 1.5),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(AuditoriaUiHelpers.iconPorTipo(tipo), color: color, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              AuditoriaUiHelpers.buildBadge(AuditoriaUiHelpers.labelTipo(tipo), color),
                              if (modulo != null)
                                AuditoriaUiHelpers.buildBadge(AuditoriaUiHelpers.labelModulo(modulo), colorMod),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          fechaStr,
                          style: const TextStyle(
                            color: Color(0xFF757575),
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.person_outline,
                          size: 13,
                          color: Color(0xFF757575),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            quien,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF202124),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    if (rolAnterior != null && rolNuevo != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F3F4),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFEAEAEA)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AuditoriaUiHelpers.buildRolChip(rolAnterior, isOld: true),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 4),
                              child: Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 9,
                                color: Color(0xFF757575),
                              ),
                            ),
                            AuditoriaUiHelpers.buildRolChip(rolNuevo, isOld: false),
                          ],
                        ),
                      ),
                    ],
                    if (tieneDetalle &&
                        (rolAnterior == null || rolNuevo == null)) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.touch_app_outlined,
                            size: 13,
                            color: color.withOpacity(0.8),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Ver campos modificados',
                            style: TextStyle(
                              fontSize: 11,
                              color: color,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFFBCC1C6),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
