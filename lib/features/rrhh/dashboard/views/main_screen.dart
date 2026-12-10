import 'package:flutter/material.dart';
import 'package:proyecto_flutter/features/rrhh/dashboard/views/dashboard_screen.dart';
import 'package:proyecto_flutter/features/rrhh/trabajadores/views/lista_empleados_screen.dart';
import 'package:proyecto_flutter/features/rrhh/capacitaciones/views/capacitaciones_screen.dart';
import 'package:proyecto_flutter/shared/widgets/custom_bottom_nav_bar.dart';
import 'package:proyecto_flutter/shared/widgets/crear_burbujas.dart';
import 'package:proyecto_flutter/features/rrhh/perfil/views/perfil_rrhh_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  int _returnIndex = 0; 
  String? _returnToProfileId; 
  bool _showBurbujas = false;
  String _filtroCapacitaciones = 'todas';
  bool _argumentsLoaded = false; 

  
  
  List<Widget> get _screens => [
    DashboardPage(
      onVerEmpleados: () {
        setState(() {
          _returnIndex = 0;
          _currentIndex = 1;
        });
      },
      onVerCapacitaciones: (filtro) {
        setState(() {
          _filtroCapacitaciones = filtro;
          _returnIndex = 0;
          _currentIndex = 3;
        });
      },
    ),
    ListaEmpleadosPage(
      onReturnToDashboard: () {
        setState(() {
          _currentIndex = (_returnIndex == 1) ? 0 : _returnIndex;
        });
      },
    ),
    const SizedBox.shrink(), 
    CapacitacionesPage(
      
      filtroInicial: _filtroCapacitaciones,
      onReturnToDashboard: () {
        if (_returnToProfileId != null) {
          setState(() {
            _currentIndex = 1; 
            final String id = _returnToProfileId!;
            _returnToProfileId = null; 
            Navigator.pushNamed(context, 'perfil_empleado', arguments: id);
          });
        } else {
          setState(() {
            _currentIndex = (_returnIndex == 3) ? 0 : _returnIndex;
            _filtroCapacitaciones = 'todas'; 
          });
        }
      },
    ),
    PerfilRRHHScreen(
      onReturnToDashboard: () {
        if (_returnToProfileId != null) {
          setState(() {
            _currentIndex = 1; 
            final String id = _returnToProfileId!;
            _returnToProfileId = null; 
            Navigator.pushNamed(context, 'perfil_empleado', arguments: id);
          });
        } else {
          setState(() {
            _currentIndex = (_returnIndex == 4) ? 0 : _returnIndex;
          });
        }
      },
    ),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_argumentsLoaded) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map<String, dynamic>) {
        setState(() {
          _currentIndex = args['index'] ?? 0;
          _showBurbujas = args['showBurbujas'] ?? false;
          _returnIndex = args['returnIndex'] ?? 0;
          _returnToProfileId = args['returnToProfileId'];
          if (args.containsKey('filtroCapacitaciones')) {
            _filtroCapacitaciones = args['filtroCapacitaciones'];
          }
        });
      }
      _argumentsLoaded = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F4),
      body: Stack(
        children: [
          
          IndexedStack(index: _currentIndex, children: _screens),

          if (_showBurbujas)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () => setState(() => _showBurbujas = false),
                child: Container(color: Colors.black.withValues(alpha: 0.05)),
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
        currentIndex: _currentIndex,
        onTap: (index) {
          if (index == 2) {
            setState(() => _showBurbujas = !_showBurbujas);
          } else {
            setState(() {
              if (index != _currentIndex) {
                _returnIndex = _currentIndex;
              }
              _currentIndex = index;
              _showBurbujas = false;
              _filtroCapacitaciones = 'todas'; 
              _returnToProfileId = null; 
            });
          }
        },
      ),
    );
  }
}