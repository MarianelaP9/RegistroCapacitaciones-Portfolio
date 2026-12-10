import 'package:flutter/material.dart';

export 'package:proyecto_flutter/features/rrhh/trabajadores/containers/container_crear_empleado_1.dart';
export 'package:proyecto_flutter/features/rrhh/trabajadores/containers/container_crear_empleado_2.dart';
export 'package:proyecto_flutter/shared/widgets/icon_text.dart';

class EmpleadosProvider extends ChangeNotifier {
  int _version = 0;
  int get version => _version;

  void notificarNuevoEmpleado() {
    _version++;
    notifyListeners();
  }
}
