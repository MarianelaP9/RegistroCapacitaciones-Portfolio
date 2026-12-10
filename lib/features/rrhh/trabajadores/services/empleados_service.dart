import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:proyecto_flutter/core/utils/text_utils.dart';

class EmpleadosService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<QuerySnapshot> obtenerEmpleados() {
    return _firestore.collection('empleados').snapshots();
  }

  Stream<QuerySnapshot> buscarEnFirestore(String query) {
    return _firestore
        .collection('empleados')
        .where('nombres', isGreaterThanOrEqualTo: query)
        .where('nombres', isLessThanOrEqualTo: query + '\uf8ff')
        .limit(50)
        .snapshots();
  }

  List<Map<String, dynamic>> convertirEmpleados(
    QuerySnapshot snapshot,
  ) {
    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;

      return {
        'id': doc.id,
        'nombres': data['nombres'] ?? '',
        'apellidos': data['apellidos'] ?? '',
        'rut': data['rut'] ?? '',
        'estado': data['estado'] ?? '',
      };
    }).toList();
  }


  List<Map<String, dynamic>> filtrarEmpleados(
    List<Map<String, dynamic>> empleados,
    String query,
  ) {
    if (query.isEmpty) return empleados;
    

    final queryLimpio = TextUtils.quitarTildes(query.trim().toLowerCase()).replaceAll(RegExp(r'\s+'), ' ');

    final esBusquedaRut = RegExp(r'^[0-9.kK-]+$').hasMatch(queryLimpio);

    if (esBusquedaRut) {
      final queryRutPlano = queryLimpio.replaceAll(RegExp(r'[^0-9kK]'), '');
      return empleados.where((empleado) {
        final rutEmpleadoLimpio = empleado['rut'].toString().replaceAll(RegExp(r'[^0-9kK]'), '').toLowerCase();
        return rutEmpleadoLimpio.contains(queryRutPlano);
      }).toList();
    }


    List<String> palabrasBuscadas = queryLimpio.split(' ');

    Map<String, int> conteoBusqueda = {};
    for (var palabra in palabrasBuscadas) {
      conteoBusqueda[palabra] = (conteoBusqueda[palabra] ?? 0) + 1;
    }

    return empleados.where((empleado) {
      final nombreCompleto = "${empleado['nombres']} ${empleado['apellidos']}".toLowerCase();
      final nombreCompletoNormalizado = TextUtils.quitarTildes(nombreCompleto);

      List<String> palabrasEmpleado = nombreCompletoNormalizado.split(' ');

      return conteoBusqueda.entries.every((entry) {
        final palabraABuscar = entry.key;
        final cantidadRequerida = entry.value;

        int cantidadEnEmpleado = palabrasEmpleado.where((p) => p.contains(palabraABuscar)).length;

        return cantidadEnEmpleado >= cantidadRequerida;
      });
    }).toList();
  }

  bool esBusquedaMayusculas(String query) {
    return query.contains(RegExp(r'[A-Z]')) && !query.contains(RegExp(r'[a-z]'));
  }
}