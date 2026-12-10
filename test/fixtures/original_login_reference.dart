// Original visual reference from e3b678d. Authentication is not executed in this render-only fixture.
import 'package:flutter/material.dart';
import 'package:proyecto_flutter/shared/widgets/auth_text_field.dart';
import 'package:proyecto_flutter/features/auth/widgets/widgets_login.dart';
class ReferenceContainerTresLogin extends StatefulWidget {
  final bool neutralDomain;
  const ReferenceContainerTresLogin({super.key,this.neutralDomain=false});
  @override
  State<ReferenceContainerTresLogin> createState()=>_ReferenceLoginState();
}
class _ReferenceLoginState extends State<ReferenceContainerTresLogin> {
  final emailController=TextEditingController();
  final passwordController=TextEditingController();
  String? emailError;
  String? passwordError;
  bool _isLoading=false;
  void loginUser(){}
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
            hint: widget.neutralDomain ? 'usuario@empresa.example.test' : 'usuario@empresa.cl',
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

class ReferenceLoginScreen extends StatelessWidget {
  final bool neutralDomain;
  const ReferenceLoginScreen({super.key,this.neutralDomain=false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          
          padding: const EdgeInsets.only(top: 16, bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              
              ContainerUno(tipoLogin: 1), 
              
              

              const SizedBox(height: 20),

              
              ContainerDosLogin(tipoLogin: 1),

              const SizedBox(height: 20),

              
              ReferenceContainerTresLogin(neutralDomain:neutralDomain),

              const SizedBox(height: 20),

              
              const ContainerCuatroLogin(),
            ],
          ),
        ),
      ),
    );
  }
}
