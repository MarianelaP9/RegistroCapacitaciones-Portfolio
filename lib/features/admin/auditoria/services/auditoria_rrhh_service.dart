import 'package:proyecto_flutter/features/admin/auditoria/services/auditoria_service.dart';

class AuditoriaRrhhService {
  
  static Future<void> rrhhCreoCapacitacion({required String titulo}) async {
    await AuditoriaService.registrar(
      tipo: TipoAuditoria.creacionCapacitacion,
      descripcion: 'RRHH creó la capacitación "$titulo"',
      modulo: 'rrhh',
      rolQuien: 'rrhh',
      datosExtra: {'titulo': titulo},
    );
  }

  
  static Future<void> rrhhModificoCapacitacion({
    required String titulo,
    required List<String> campos,
  }) async {
    await AuditoriaService.registrar(
      tipo: TipoAuditoria.modificacionCapacitacion,
      descripcion: 'RRHH editó la capacitación "$titulo": ${campos.join(", ")}',
      modulo: 'rrhh',
      rolQuien: 'rrhh',
      datosExtra: {'titulo': titulo, 'campos': campos},
    );
  }

  
  static Future<void> rrhhEliminoCapacitacion({required String titulo}) async {
    await AuditoriaService.registrar(
      tipo: TipoAuditoria.eliminacionCapacitacion,
      descripcion: 'RRHH eliminó la capacitación "$titulo"',
      modulo: 'rrhh',
      rolQuien: 'rrhh',
      datosExtra: {'titulo': titulo},
    );
  }

  
  static Future<void> rrhhEditoEmpleado({
    required String nombre,
    required List<String> campos,
    Map<String, dynamic>? camposAntes,
    Map<String, dynamic>? camposDespues,
  }) async {
    await AuditoriaService.registrar(
      tipo: TipoAuditoria.modificacionUsuario,
      descripcion: 'RRHH editó el perfil de "$nombre": ${campos.join(", ")}',
      modulo: 'rrhh',
      rolQuien: 'rrhh',
      datosExtra: {
        'nombre': nombre,
        'campos': campos,
        if (camposAntes != null) 'camposAntes': camposAntes,
        if (camposDespues != null) 'camposDespues': camposDespues,
      },
    );
  }

  
  static Future<void> rrhhEliminoEmpleado({required String nombre}) async {
    await AuditoriaService.registrar(
      tipo: TipoAuditoria.eliminacionUsuario,
      descripcion: 'RRHH eliminó al empleado "$nombre"',
      modulo: 'rrhh',
      rolQuien: 'rrhh',
      datosExtra: {'nombre': nombre},
    );
  }
}
