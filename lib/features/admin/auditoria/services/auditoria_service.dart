import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';


enum TipoAuditoria {
  cambioRol,
  modificacionUsuario,
  creacionUsuario,
  eliminacionUsuario,
  cambioEstado,       
  loginSistema,
  creacionCapacitacion,
  modificacionCapacitacion,
  eliminacionCapacitacion,
  creacionDerivacion,
  actualizacionDerivacion,
  otro,
}

extension TipoAuditoriaExt on TipoAuditoria {
  String get value {
    switch (this) {
      case TipoAuditoria.cambioRol:            return 'cambio_rol';
      case TipoAuditoria.modificacionUsuario:  return 'modificacion_usuario';
      case TipoAuditoria.creacionUsuario:      return 'creacion_usuario';
      case TipoAuditoria.eliminacionUsuario:   return 'eliminacion_usuario';
      case TipoAuditoria.cambioEstado:         return 'cambio_estado';
      case TipoAuditoria.loginSistema:         return 'login';
      case TipoAuditoria.creacionCapacitacion: return 'creacion_capacitacion';
      case TipoAuditoria.modificacionCapacitacion: return 'modificacion_capacitacion';
      case TipoAuditoria.eliminacionCapacitacion:  return 'eliminacion_capacitacion';
      case TipoAuditoria.creacionDerivacion:   return 'creacion_derivacion';
      case TipoAuditoria.actualizacionDerivacion: return 'actualizacion_derivacion';
      case TipoAuditoria.otro:                 return 'otro';
    }
  }

  String get label {
    switch (this) {
      case TipoAuditoria.cambioRol:            return 'Cambio de Rol';
      case TipoAuditoria.modificacionUsuario:  return 'Modificación';
      case TipoAuditoria.creacionUsuario:      return 'Nuevo Usuario';
      case TipoAuditoria.eliminacionUsuario:   return 'Eliminación';
      case TipoAuditoria.cambioEstado:         return 'Cambio de Estado';
      case TipoAuditoria.loginSistema:         return 'Acceso';
      case TipoAuditoria.creacionCapacitacion: return 'Nueva Capacitación';
      case TipoAuditoria.modificacionCapacitacion: return 'Edición Capacitación';
      case TipoAuditoria.eliminacionCapacitacion:  return 'Eliminar Capacitación';
      case TipoAuditoria.creacionDerivacion:   return 'Nueva Derivación';
      case TipoAuditoria.actualizacionDerivacion: return 'Actualización Derivación';
      case TipoAuditoria.otro:                 return 'Evento';
    }
  }
}

class AuditoriaService {
  static final _db   = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;

  

  static Future<void> registrar({
    required TipoAuditoria tipo,
    required String descripcion,
    String? modulo,           
    String? rolQuien,         
    String? rolAnterior,
    String? rolNuevo,
    Map<String, dynamic>? datosExtra,
  }) async {
    try {
      final user  = _auth.currentUser;
      final quien = user?.email ?? 'Sistema';

      await _db.collection('auditoria').add({
        'tipo':        tipo.value,
        'quien':       quien,
        'descripcion': descripcion,
        if (modulo    != null) 'modulo':      modulo,
        if (rolQuien  != null) 'rolQuien':    rolQuien,
        if (rolAnterior != null) 'rolAnterior': rolAnterior,
        if (rolNuevo    != null) 'rolNuevo':    rolNuevo,
        'fecha': FieldValue.serverTimestamp(),
        if (datosExtra != null) ...datosExtra,
      });
    } catch (e) {

    }
  }
}
