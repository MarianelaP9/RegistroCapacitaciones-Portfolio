import 'package:flutter/material.dart';
import 'package:proyecto_flutter/features/rrhh/capacitaciones/services/capacitaciones_service.dart';

class ContainerCapacitacionesDos extends StatefulWidget {
  
  final String filtroInicial;

  const ContainerCapacitacionesDos({
    super.key,
    this.filtroInicial = 'todas', 
  });

  @override
  State<ContainerCapacitacionesDos> createState() =>
      _ContainerCapacitacionesDosState();
}

class _ContainerCapacitacionesDosState
    extends State<ContainerCapacitacionesDos> {
  late Future<Map<String, int>> _conteoFuture;
  final CapacitacionesService _service = CapacitacionesService();
  
  
  late String _filtroSeleccionado;

  @override
  void initState() {
    super.initState();
    _filtroSeleccionado = widget.filtroInicial;
    _cargarConteos();
  }
  void _cargarConteos() {
    _conteoFuture = _service.obtenerConteos();
  }
  void _cambiarFiltro(String nuevoFiltro) {
    setState(() {
      _filtroSeleccionado = nuevoFiltro;
    });
  }
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, int>>(
      future: _conteoFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      'Error de conexión al cargar totales.',
                      style: TextStyle(color: Colors.redAccent, fontSize: 13),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh, color: Color(0xFF2E7D32)),
                    onPressed: () {
                      setState(() {
                        _cargarConteos();
                      });
                    },
                  ),
                ],
              ),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final data = snapshot.data!;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildCard(
                      'Pendientes',
                      data['pendientes']!,
                      Colors.orange,
                      Icons.schedule,
                      filtro: 'pendiente',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildCard(
                      'Realizadas',
                      data['realizadas']!,
                      const Color(0xFF2E7D32),
                      Icons.check_circle,
                      filtro: 'realizada',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildCard(
                'Totales',
                data['totales']!,
                const Color(0xFF2E7D32),
                Icons.school,
                fullWidth: true,
                filtro: 'todas',
              ),                                                  
            ],
          ),
        );
      },
    );
  }
  
  Widget _buildCard(
    String titulo,
    int cantidad,
    Color color,
    IconData icono, {
    bool fullWidth = false,
    required String filtro, 
  }) {
    
    final bool esSeleccionada = _filtroSeleccionado == filtro;

    return InkWell(
      onTap: () => _cambiarFiltro(filtro),
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 90,
        width: fullWidth ? double.infinity : null,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          
          border: Border.all(
            color: esSeleccionada ? color : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: esSeleccionada ? color.withOpacity(0.15) : Colors.black12, 
              blurRadius: esSeleccionada ? 6 : 4, 
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icono, color: color, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    cantidad.toString(),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}