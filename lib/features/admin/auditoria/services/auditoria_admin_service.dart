import 'package:proyecto_flutter/features/admin/auditoria/services/auditoria_service.dart';

class AuditoriaAdminService {
  
  static Future<void> adminCreoUsuario({
    required String nombre,
    required String rol,
    required String email,
  }) async {
    await AuditoriaService.registrar(
      tipo: TipoAuditoria.creacionUsuario,
      descripcion: 'Admin creó al usuario "$nombre" con rol $rol',
      modulo: 'admin',
      rolQuien: 'admin',
      datosExtra: {'nombre': nombre, 'rol': rol, 'email': email},
    );
  }

  
  static Future<void> adminCambioRol({
    required String nombre,
    required String rolAnterior,
    required String rolNuevo,
  }) async {
    await AuditoriaService.registrar(
      tipo: TipoAuditoria.cambioRol,
      descripcion: 'Admin cambió el rol de "$nombre": $rolAnterior → $rolNuevo',
      modulo: 'admin',
      rolQuien: 'admin',
      rolAnterior: rolAnterior,
      rolNuevo: rolNuevo,
      datosExtra: {'nombre': nombre},
    );
  }

  
  static Future<void> adminModificoUsuario({
    required String nombre,
    required List<String> campos,
    Map<String, dynamic>? camposAntes,
    Map<String, dynamic>? camposDespues,
  }) async {
    await AuditoriaService.registrar(
      tipo: TipoAuditoria.modificacionUsuario,
      descripcion: 'Admin editó datos de "$nombre": ${campos.join(", ")}',
      modulo: 'admin',
      rolQuien: 'admin',
      datosExtra: {
        'nombre': nombre,
        'campos': campos,
        if (camposAntes != null) 'camposAntes': camposAntes,
        if (camposDespues != null) 'camposDespues': camposDespues,
      },
    );
  }

  
  static Future<void> adminCambioEstado({
    required String nombre,
    required bool activado,
  }) async {
    await AuditoriaService.registrar(
      tipo: TipoAuditoria.cambioEstado,
      descripcion: 'Admin ${activado ? "activó" : "desactivó"} al usuario "$nombre"',
      modulo: 'admin',
      rolQuien: 'admin',
      datosExtra: {'nombre': nombre, 'activo': activado},
    );
  }

  
  static Future<void> adminEliminoUsuario({required String nombre}) async {
    await AuditoriaService.registrar(
      tipo: TipoAuditoria.eliminacionUsuario,
      descripcion: 'Admin eliminó al usuario "$nombre"',
      modulo: 'admin',
      rolQuien: 'admin',
      datosExtra: {'nombre': nombre},
    );
  }
}
