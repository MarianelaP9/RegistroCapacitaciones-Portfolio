import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:proyecto_flutter/features/admin/auditoria/views/widgets/auditoria_ui_helpers.dart';
import 'package:proyecto_flutter/features/admin/auditoria/views/widgets/detalle_auditoria_sheet.dart';
import 'package:proyecto_flutter/features/admin/auditoria/views/widgets/event_card.dart';
import 'package:proyecto_flutter/features/admin/auditoria/views/widgets/panel_filtros_sheet.dart';

class AdminAuditoriaScreen extends StatefulWidget {
  final VoidCallback? onReturnToInicio;

  const AdminAuditoriaScreen({super.key, this.onReturnToInicio});

  @override
  State<AdminAuditoriaScreen> createState() => _AdminAuditoriaScreenState();
}

class _AdminAuditoriaScreenState extends State<AdminAuditoriaScreen> {
  String _filtroTipo = 'todos';
  String _filtroModulo = 'todos';

  static const Color verdeBoton = AuditoriaUiHelpers.verdeBoton;
  static const Color fondoGrisPantalla = Color(0xFFF5F5F5);

  void _abrirDetalle(Map<String, dynamic> data) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DetalleAuditoriaSheet(data: data),
    );
  }

  void _mostrarPanelFiltros() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      backgroundColor: Colors.white,
      builder: (context) {
        return PanelFiltrosSheet(
          filtroModuloInicial: _filtroModulo,
          filtroTipoInicial: _filtroTipo,
          onAplicar: (modulo, tipo) {
            setState(() {
              _filtroModulo = modulo;
              _filtroTipo = tipo;
            });
          },
        );
      },
    );
  }

  void _manejarSalida() {
    if (widget.onReturnToInicio != null) {
      widget.onReturnToInicio!();
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: widget.onReturnToInicio == null,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _manejarSalida();
      },
      child: Scaffold(
        backgroundColor: fondoGrisPantalla,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new,
              color: verdeBoton,
              size: 22,
            ),
            onPressed: _manejarSalida,
          ),
          title: const Text(
            'Historial & Auditoría',
            style: TextStyle(
              color: Color(0xFF202124),
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
          actions: [
            Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.filter_alt_outlined, color: verdeBoton, size: 24),
                  onPressed: _mostrarPanelFiltros,
                ),
                if (_filtroModulo != 'todos' || _filtroTipo != 'todos')
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.redAccent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: Column(
          children: [
            if (_filtroModulo != 'todos' || _filtroTipo != 'todos')
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, size: 14, color: Color(0xFF757575)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Filtros activos: ' +
                            [
                              if (_filtroModulo != 'todos') 'Módulo: ${AuditoriaUiHelpers.labelModulo(_filtroModulo)}',
                              if (_filtroTipo != 'todos') 'Tipo: ${AuditoriaUiHelpers.labelTipo(_filtroTipo)}',
                            ].join(' | '),
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF757575),
                          fontWeight: FontWeight.w500,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _filtroModulo = 'todos';
                          _filtroTipo = 'todos';
                        });
                      },
                      child: const Text(
                        'Limpiar',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.redAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),

            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('auditoria')
                    .orderBy('fecha', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: verdeBoton,
                        strokeWidth: 2.5,
                      ),
                    );
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return _emptyState();
                  }

                  final docs = snapshot.data!.docs.where((doc) {
                    final d = doc.data() as Map<String, dynamic>;
                    final tipoOk =
                        _filtroTipo == 'todos' || d['tipo'] == _filtroTipo;
                    final moduloOk =
                        _filtroModulo == 'todos' ||
                        d['modulo'] == _filtroModulo;
                    return tipoOk && moduloOk;
                  }).toList();

                  if (docs.isEmpty) return _emptyState();

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
                    physics: const BouncingScrollPhysics(),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final d = docs[index].data() as Map<String, dynamic>;
                      return EventCard(
                        data: d,
                        onTap: () => _abrirDetalle(d),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: verdeBoton.withOpacity(0.08),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.history_outlined,
                size: 32,
                color: verdeBoton,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Sin registros aún',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFF202124),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Los cambios del sistema aparecerán aquí',
              style: TextStyle(fontSize: 12, color: Color(0xFF5F6368)),
            ),
          ],
        ),
      );
}
