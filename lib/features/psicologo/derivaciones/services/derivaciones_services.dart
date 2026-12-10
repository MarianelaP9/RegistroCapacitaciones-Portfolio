import 'package:cloud_firestore/cloud_firestore.dart';

class DerivacionService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  
  static Stream<List<Map<String, dynamic>>> obtenerDerivacionesPorPsicologo(String emailPsicologo) {
    return _db
        .collection('empleados')
        .where('derivado', isEqualTo: true)
        .where('psicologoEmail', isEqualTo: emailPsicologo)
        .snapshots()
        .map((snapshot) {
      List<Map<String, dynamic>> lista = [];
      
      for (var doc in snapshot.docs) {
        Map<String, dynamic> data = doc.data();
        
        
        data['id_documento'] = doc.id;
        
        
        data['nombre'] = data['nombre'] ?? '${data['nombres'] ?? ''} ${data['apellidos'] ?? ''}'.trim();
        if (data['nombre'].toString().isEmpty) {
          data['nombre'] = 'Empleado Sin Nombre';
        }
        
        
        data['rut'] = data['rut'] ?? doc.id;
        data['estado'] = data['estado'] ?? 'Pendiente';
        data['cargo'] = data['cargo'] ?? 'Sin cargo';
        data['area'] = data['area'] ?? 'No especificada';
        
        
        data['motivo'] = data['fichaPsicologica'] ?? data['motivo'] ?? 'No especificado';
        
        
        if (data['derivacionFecha'] != null) {
          
          data['fecha'] = data['derivacionFecha'];
        } else {
          data['fecha'] = 'Hoy'; 
        }

        lista.add(data);
      }
      return lista;
    });
  }

  
  static Stream<List<Map<String, dynamic>>> obtenerEmpleadosDesdeFirebase() {
    return _db.collection('empleados').snapshots().map((snapshot) {
      List<Map<String, dynamic>> lista = [];
      for (var doc in snapshot.docs) {
        Map<String, dynamic> data = doc.data();
        data['id_documento'] = doc.id;
        data['nombre'] = data['nombre'] ?? '${data['nombres'] ?? ''} ${data['apellidos'] ?? ''}'.trim();
        lista.add(data);
      }
      return lista;
    });
  }

  
  static Future<void> actualizarEstado(String idDoc, String nuevoEstado) async {
    await _db.collection('empleados').doc(idDoc).update({
      'estado': nuevoEstado,
    });
  }
}