import 'package:flutter/material.dart';
import 'package:proyecto_flutter/features/auth/views/login_screen.dart';
import 'package:proyecto_flutter/features/rrhh/dashboard/views/dashboard_screen.dart';
import 'package:proyecto_flutter/shared/screens/error_screen.dart';
import 'package:proyecto_flutter/features/rrhh/trabajadores/views/lista_empleados_screen.dart';
import 'package:proyecto_flutter/features/rrhh/trabajadores/views/perfil_empleados_screen.dart';
import 'package:proyecto_flutter/features/rrhh/dashboard/views/main_screen.dart';
import 'package:proyecto_flutter/features/psicologo/perfil/views/psicologo_main_screen.dart';
import 'package:proyecto_flutter/features/admin/dashboard/views/admin_main_screen.dart';
import 'package:proyecto_flutter/features/admin/auditoria/views/admin_auditoria_screen.dart';
import 'package:proyecto_flutter/features/admin/trabajadores/views/admin_create_screen.dart';
import 'package:proyecto_flutter/features/rrhh/trabajadores/views/crear_empleado_screen.dart';
import 'package:proyecto_flutter/features/rrhh/capacitaciones/views/capacitaciones_screen.dart';
import 'package:proyecto_flutter/features/rrhh/perfil/views/perfil_rrhh_screen.dart';
import 'package:proyecto_flutter/shared/widgets/container_validador_rol.dart';
import 'package:proyecto_flutter/features/rrhh/capacitaciones/views/crear_capacitacion_screen.dart';
import 'package:proyecto_flutter/features/rrhh/trabajadores/views/editar_empleado_rrhh_screen.dart';
import 'package:proyecto_flutter/shared/screens/visor_pdf_screen.dart';
import 'package:proyecto_flutter/features/admin/trabajadores/views/editar_trabajador_admin_screen.dart';
import 'package:proyecto_flutter/features/psicologo/historial/views/psicologo_historial_informes_screen.dart';
import 'package:proyecto_flutter/features/psicologo/derivaciones/views/comprobante_preview_screen.dart';

class AppRoutes {
  static const initialRoute = 'login';

  static Map<String, Widget Function(BuildContext)> routes = {
    'login': (BuildContext context) => const LoginScreen(),

    'main': (BuildContext context) =>
        const ContainerRoleValidador(rolRequerido: 'rrhh', child: MainScreen()),

    'admin_main': (BuildContext context) => const ContainerRoleValidador(
      rolRequerido: 'admin',
      child: AdminMainScreen(),
    ),
    'admin_auditoria': (BuildContext context) => ContainerRoleValidador(
      rolRequerido: 'admin',
      child: AdminAuditoriaScreen(
        onReturnToInicio: () {
          Navigator.pop(context); 
        },
      ),
    ),

    'psicologo_main': (BuildContext context) => const ContainerRoleValidador(
      rolRequerido: 'psicologo',
      child: PsicologoMainScreen(),
    ),

    'dashboard': (BuildContext context) => ContainerRoleValidador(
      rolRequerido: 'rrhh',
      child: DashboardPage(
        onVerEmpleados: () => Navigator.pushNamed(context, 'empleados'),
        onVerCapacitaciones: (filtro) => Navigator.pushNamed(context, 'capacitaciones', arguments: filtro),
      ),
    ),

    'empleados': (BuildContext context) => ContainerRoleValidador(
      rolRequerido: 'rrhh',
      child: ListaEmpleadosPage(
        onReturnToDashboard: () => Navigator.pop(context),
      ),
    ),
    
    'perfil_empleado': (BuildContext context) => const ContainerRoleValidador(
      rolRequerido: 'rrhh',
      child: PerfilEmpleadoScreen(),
    ),
    'crear_empleado': (context) => const ContainerRoleValidador(
      rolRequerido: 'rrhh',
      child: CrearEmpleadoScreen(),
    ),

    'capacitaciones': (BuildContext context) {
      final filtroArgumento = ModalRoute.of(context)?.settings.arguments as String? ?? 'todas';
      return ContainerRoleValidador(
        rolRequerido: 'rrhh',
        child: CapacitacionesPage(
          filtroInicial: filtroArgumento,
          onReturnToDashboard: () => Navigator.pop(context),
        ),
      );
    },

    'perfil_rrhh': (BuildContext context) => const ContainerRoleValidador(
      rolRequerido: 'rrhh',
      child: PerfilRRHHScreen(),
    ),
    'crear_capacitacion': (context) => const ContainerRoleValidador(
      rolRequerido: 'rrhh',
      child: CrearCapacitacionScreen(),
    ),

    'create_worker': (context) => ContainerRoleValidador(
      rolRequerido: 'admin',
      child: AdminCreateScreen(
        onReturnToInicio: () {
          Navigator.pop(context);
        },
      ),
    ),

    'visor_pdf': (BuildContext context) => const ContainerRoleValidador(
      rolRequerido: 'psicologo',
      child: VisorPdfScreen(),
    ),
    'historial_informes': (BuildContext context) =>
        const ContainerRoleValidador(
          rolRequerido: 'psicologo',
          child: HistorialInformesScreen(),
        ),
    'comprobante_preview': (BuildContext context) =>
        const ContainerRoleValidador(
          rolRequerido: 'psicologo',
          child: ComprobantePreviewScreen(),
        ),
  };

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    if (settings.name == 'editar_empleado_rrhh') {
      final args = settings.arguments;
      if (args == null ||
          args is! Map<String, dynamic> ||
          args['empleadoId'] == null) {
        return MaterialPageRoute(
          builder: (context) => const ContainerRoleValidador(
            rolRequerido: 'rrhh',
            child: MainScreen(),
          ),
        );
      }
      final empleadoId = args['empleadoId'] as String;

      return MaterialPageRoute(
        builder: (context) => ContainerRoleValidador(
          rolRequerido: 'rrhh',
          child: EditarEmpleadoRRHHScreen(empleadoId: empleadoId),
        ),
      );
    }

    if (settings.name == 'editar_trabajador_admin') {
      final args = settings.arguments;
      if (args == null ||
          args is! Map<String, dynamic> ||
          args['trabajadorId'] == null) {
        return MaterialPageRoute(
          builder: (context) => const ContainerRoleValidador(
            rolRequerido: 'admin',
            child: AdminMainScreen(),
          ),
        );
      }
      final trabajadorId = args['trabajadorId'] as String;

      return MaterialPageRoute(
        builder: (context) => ContainerRoleValidador(
          rolRequerido: 'admin',
          child: EditarTrabajadorAdminScreen(trabajadorId: trabajadorId),
        ),
      );
    }

    return MaterialPageRoute(builder: (context) => const ErrorScreen());
  }
}