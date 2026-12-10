import 'package:proyecto_flutter/app/demo/demo_runtime.dart';

class AuthService {
  Future<Map<String, dynamic>> login(String email, String password) =>
      DemoRuntime.login(email, password);
}
