import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:proyecto_flutter/shared/widgets/auth_text_field.dart';
import 'package:proyecto_flutter/app/demo/demo_runtime.dart';

class ContainerTresLogin extends StatefulWidget {
  const ContainerTresLogin({super.key});

  @override
  State<ContainerTresLogin> createState() => _ContainerTresLoginState();
}

class _ContainerTresLoginState extends State<ContainerTresLogin> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  String? emailError;
  String? passwordError;
  bool _isLoading = false;

  bool _esErrorDeRed(Object e) {
    if (e is SocketException) return true;
    if (e is FirebaseException &&
        (e.code == 'unavailable' ||
            e.code == 'network-request-failed' ||
            e.code == 'deadline-exceeded')) {
      return true;
    }
    final texto = e.toString().toLowerCase();
    return texto.contains('socketexception') ||
        texto.contains('failed host lookup') ||
        texto.contains('network is unreachable') ||
        texto.contains('connection closed') ||
        texto.contains('connection reset') ||
        texto.contains('network-request-failed');
  }

  Future<void> loginUser() async {
    if (_isLoading) return;
    final emailTexto = emailController.text.trim();
    final passwordTexto = passwordController.text.trim();
    if (emailTexto.isEmpty) {
      setState(() => emailError = "El correo es obligatorio");
      return;
    }
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(emailTexto)) {
      setState(() => emailError = "Formato de correo inválido");
      return;
    }
    if (passwordTexto.isEmpty) {
      setState(() => passwordError = "La contraseña es obligatoria");
      return;
    }
    if (passwordTexto.length < 6) {
      setState(() => passwordError = "Debe tener al menos 6 caracteres");
      return;
    }
    setState(() {
      emailError = null;
      passwordError = null;
      _isLoading = true;
    });
    try {
      final result = await DemoRuntime.login(emailTexto, passwordTexto);
      if (!mounted) return;
      final role = result['rol'];
      Navigator.pushReplacementNamed(
        context,
        role == 'admin'
            ? 'admin_main'
            : role == 'psicologo'
            ? 'psicologo_main'
            : 'main',
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(
        () => passwordError = e.code == 'network-request-failed'
            ? "Se perdió la conexión durante el inicio de sesión. Verifica tu red e inténtalo de nuevo."
            : e.code == 'account-locked'
            ? "Cuenta bloqueada temporalmente por 10 minutos por intentos fallidos. Revisa tu correo."
            : e.code == 'user-disabled'
            ? "Tu cuenta ha sido deshabilitada. Contacta al administrador."
            : "Correo o contraseña incorrectos.",
      );
    } catch (e) {
      if (!mounted) return;
      setState(
        () => passwordError = _esErrorDeRed(e)
            ? "Se perdió la conexión durante el inicio de sesión. Verifica tu red e inténtalo de nuevo."
            : "No se pudo iniciar sesión. Inténtalo de nuevo.",
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 48),
          const Text(
            'Correo Electrónico',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),
          AuthTextField(
            hint: 'usuario@empresa.example.test',
            icon: Icons.email_outlined,
            controller: emailController,
          ),
          if (emailError != null)
            Text(emailError!, style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 34),
          const Text(
            'Contraseña',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),
          AuthTextField(
            hint: '••••••••',
            icon: Icons.lock_outline,
            obscureText: true,
            controller: passwordController,
          ),
          if (passwordError != null)
            Text(passwordError!, style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 40),
          SizedBox(
            width: double.infinity,
            height: 72,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF43A047),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
                elevation: 5,
              ),
              onPressed: _isLoading ? null : loginUser,
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 3,
                      ),
                    )
                  : const Text(
                      "Iniciar Sesión",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 40),
          const Divider(),
        ],
      ),
    );
  }
}
