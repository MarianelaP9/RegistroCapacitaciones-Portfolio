import 'package:flutter/material.dart';
import 'package:proyecto_flutter/features/admin/auditoria/views/widgets/auditoria_ui_helpers.dart';

class PanelFiltrosSheet extends StatefulWidget {
  final String filtroModuloInicial;
  final String filtroTipoInicial;
  final Function(String modulo, String tipo) onAplicar;

  const PanelFiltrosSheet({
    super.key,
    required this.filtroModuloInicial,
    required this.filtroTipoInicial,
    required this.onAplicar,
  });

  @override
  State<PanelFiltrosSheet> createState() => _PanelFiltrosSheetState();
}

class _PanelFiltrosSheetState extends State<PanelFiltrosSheet> {
  late String _filtroModulo;
  late String _filtroTipo;

  final List<Map<String, dynamic>> _filtrosTipo = [
    {'label': 'Todos', 'valor': 'todos', 'icon': Icons.list_alt_outlined},
    {
      'label': 'Roles',
      'valor': 'cambio_rol',
      'icon': Icons.manage_accounts_outlined,
    },
    {
      'label': 'Usuarios',
      'valor': 'modificacion_usuario',
      'icon': Icons.edit_outlined,
    },
    {
      'label': 'Creaciones',
      'valor': 'creacion_usuario',
      'icon': Icons.person_add_alt_1_outlined,
    },
    {
      'label': 'Estado',
      'valor': 'cambio_estado',
      'icon': Icons.toggle_on_outlined,
    },
    {
      'label': 'Capacitac.',
      'valor': 'creacion_capacitacion',
      'icon': Icons.school_outlined,
    },
    {
      'label': 'Derivaciones',
      'valor': 'creacion_derivacion',
      'icon': Icons.psychology_outlined,
    },
  ];

  final List<Map<String, dynamic>> _filtrosModulo = [
    {'label': 'Todos', 'valor': 'todos', 'color': const Color(0xFF757575)},
    {'label': 'Admin', 'valor': 'admin', 'color': const Color(0xFF6A1B9A)},
    {'label': 'RRHH', 'valor': 'rrhh', 'color': const Color(0xFF1A73E8)},
    {'label': 'Psicólogo', 'valor': 'psicologo', 'color': const Color(0xFF00796B)},
  ];

  @override
  void initState() {
    super.initState();
    _filtroModulo = widget.filtroModuloInicial;
    _filtroTipo = widget.filtroTipoInicial;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Filtrar Historial',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF202124),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const Divider(),
          const SizedBox(height: 12),
          const Text(
            'Por Módulo:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF757575),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _filtrosModulo.map((f) {
              final sel = _filtroModulo == f['valor'];
              final col = f['color'] as Color;
              return GestureDetector(
                onTap: () {
                  setState(() => _filtroModulo = f['valor']);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: sel ? col.withOpacity(0.12) : const Color(0xFFF1F3F4),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: sel ? col : Colors.transparent,
                      width: sel ? 1.5 : 1,
                    ),
                  ),
                  child: Text(
                    f['label'] as String,
                    style: TextStyle(
                      color: sel ? col : const Color(0xFF5F6368),
                      fontWeight: sel ? FontWeight.bold : FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          const Text(
            'Por Tipo de Evento:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF757575),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _filtrosTipo.map((f) {
              final sel = _filtroTipo == f['valor'];
              return GestureDetector(
                onTap: () {
                  setState(() => _filtroTipo = f['valor']);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: sel ? AuditoriaUiHelpers.verdeBoton.withOpacity(0.12) : const Color(0xFFF1F3F4),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: sel ? AuditoriaUiHelpers.verdeBoton : Colors.transparent,
                      width: sel ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        f['icon'] as IconData,
                        size: 14,
                        color: sel ? AuditoriaUiHelpers.verdeBoton : const Color(0xFF5F6368),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        f['label'] as String,
                        style: TextStyle(
                          color: sel ? AuditoriaUiHelpers.verdeBoton : const Color(0xFF5F6368),
                          fontWeight: sel ? FontWeight.bold : FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _filtroModulo = 'todos';
                      _filtroTipo = 'todos';
                    });
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFD2D2D2)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text(
                    'Restablecer',
                    style: TextStyle(color: Color(0xFF5F6368)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    widget.onAplicar(_filtroModulo, _filtroTipo);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AuditoriaUiHelpers.verdeBoton,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text(
                    'Aplicar',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
