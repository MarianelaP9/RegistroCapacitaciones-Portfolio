import 'package:flutter/material.dart';
import 'package:proyecto_flutter/features/auth/widgets/widgets_login.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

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

              
              const ContainerTresLogin(),

              const SizedBox(height: 20),

              
              const ContainerCuatroLogin(),
            ],
          ),
        ),
      ),
    );
  }
}
