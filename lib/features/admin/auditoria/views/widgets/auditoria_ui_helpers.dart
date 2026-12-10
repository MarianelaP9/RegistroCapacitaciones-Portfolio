import 'package:flutter/material.dart';

class AuditoriaUiHelpers {
  static const Color verdeBoton = Color(0xFF008744);

  static Color colorPorTipo(String tipo) {
    switch (tipo) {
      case 'cambio_rol':
        return const Color(0xFF6A1B9A);
      case 'modificacion_usuario':
        return const Color(0xFF1A73E8);
      case 'creacion_usuario':
        return verdeBoton;
      case 'eliminacion_usuario':
        return const Color(0xFFC62828);
      case 'cambio_estado':
        return const Color(0xFFE65100);
      case 'login':
        return const Color(0xFF00796B);
      case 'creacion_capacitacion':
        return const Color(0xFF1A73E8);
      case 'modificacion_capacitacion':
        return const Color(0xFF0288D1);
      case 'eliminacion_capacitacion':
        return const Color(0xFFC62828);
      case 'creacion_derivacion':
        return const Color(0xFF00796B);
      case 'actualizacion_derivacion':
        return const Color(0xFF00897B);
      default:
        return const Color(0xFF757575);
    }
  }

  static IconData iconPorTipo(String tipo) {
    switch (tipo) {
      case 'cambio_rol':
        return Icons.manage_accounts_outlined;
      case 'modificacion_usuario':
        return Icons.edit_note_outlined;
      case 'creacion_usuario':
        return Icons.person_add_alt_1_outlined;
      case 'eliminacion_usuario':
        return Icons.person_off_outlined;
      case 'cambio_estado':
        return Icons.toggle_on_outlined;
      case 'login':
        return Icons.login_outlined;
      case 'creacion_capacitacion':
        return Icons.school_outlined;
      case 'modificacion_capacitacion':
        return Icons.edit_calendar_outlined;
      case 'eliminacion_capacitacion':
        return Icons.delete_outline;
      case 'creacion_derivacion':
        return Icons.psychology_outlined;
      case 'actualizacion_derivacion':
        return Icons.update_outlined;
      default:
        return Icons.history_outlined;
    }
  }

  static Color colorModulo(String? modulo) {
    switch (modulo) {
      case 'admin':
        return const Color(0xFF6A1B9A);
      case 'rrhh':
        return const Color(0xFF1A73E8);
      case 'psicologo':
        return const Color(0xFF00796B);
      default:
        return const Color(0xFF757575);
    }
  }

  static String labelModulo(String? modulo) {
    switch (modulo) {
      case 'admin':
        return 'Admin';
      case 'rrhh':
        return 'RRHH';
      case 'psicologo':
        return 'Psicólogo';
      default:
        return 'Sistema';
    }
  }

  static String labelTipo(String tipo) {
    switch (tipo) {
      case 'cambio_rol':
        return 'Cambio de Rol';
      case 'modificacion_usuario':
        return 'Modificación';
      case 'creacion_usuario':
        return 'Nuevo Usuario';
      case 'eliminacion_usuario':
        return 'Eliminación';
      case 'cambio_estado':
        return 'Cambio Estado';
      case 'login':
        return 'Acceso';
      case 'creacion_capacitacion':
        return 'Nueva Capacitación';
      case 'modificacion_capacitacion':
        return 'Edición Capac.';
      case 'eliminacion_capacitacion':
        return 'Eliminar Capac.';
      case 'creacion_derivacion':
        return 'Nueva Derivación';
      case 'actualizacion_derivacion':
        return 'Actualiz. Derivación';
      default:
        return 'Evento';
    }
  }

  static Widget buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.15), width: 1),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  static Widget buildRolChip(String rol, {required bool isOld}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: isOld ? const Color(0xFFEAEAEA) : verdeBoton.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isOld ? const Color(0xFFD2D2D2) : verdeBoton.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Text(
        rol.toUpperCase(),
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.bold,
          color: isOld ? const Color(0xFF5F6368) : verdeBoton,
        ),
      ),
    );
  }
}
