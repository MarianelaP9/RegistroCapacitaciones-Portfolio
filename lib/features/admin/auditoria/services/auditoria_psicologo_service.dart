import 'package:proyecto_flutter/features/admin/auditoria/services/auditoria_service.dart';

class AuditoriaPsicologoService {
  
  static Future<void> psicologoCreoDerivacion({
    required String nombreEmpleado,
    required String motivo,
  }) async {
    await AuditoriaService.registrar(
      tipo: TipoAuditoria.creacionDerivacion,
      descripcion: 'Psicólogo abrió derivación para "$nombreEmpleado": $motivo',
      modulo: 'psicologo',
      rolQuien: 'psicologo',
      datosExtra: {'empleado': nombreEmpleado, 'motivo': motivo},
    );
  }

  
  static Future<void> psicologoActualizoDerivacion({
    required String nombreEmpleado,
    required String estadoNuevo,
  }) async {
    await AuditoriaService.registrar(
      tipo: TipoAuditoria.actualizacionDerivacion,
      descripcion: 'Psicólogo actualizó derivación de "$nombreEmpleado" → $estadoNuevo',
      modulo: 'psicologo',
      rolQuien: 'psicologo',
      datosExtra: {'empleado': nombreEmpleado, 'estado': estadoNuevo},
    );
  }
}
