import 'package:proyecto_flutter/app/demo/demo_runtime.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; 
import 'dart:convert';

class ContainerPerfilPsicologoSiete extends StatefulWidget {
  const ContainerPerfilPsicologoSiete({super.key});

  @override
  State<ContainerPerfilPsicologoSiete> createState() => _ContainerPerfilPsicologoSieteState();
}

class _ContainerPerfilPsicologoSieteState extends State<ContainerPerfilPsicologoSiete> {
  final _formKey = GlobalKey<FormState>();
  
  TextEditingController? _currentPasswordController = TextEditingController();
  TextEditingController? _newPasswordController = TextEditingController();
  TextEditingController? _confirmPasswordController = TextEditingController();
  
  final _currentUser = FirebaseAuth.instance.currentUser;
  bool _isLoading = false;
  
  String? _errorMessage;
  Color _errorColor = Colors.red;

  @override
  void dispose() {
    _currentPasswordController?.dispose();
    _newPasswordController?.dispose();
    _confirmPasswordController?.dispose();
    _currentPasswordController = null;
    _newPasswordController = null;
    _confirmPasswordController = null;
    super.dispose();
  }



  String? _validarEstructuraContrasena(String? value, String nombreCampo) {
    if (value == null || value.isEmpty) {
      return 'Por favor, rellena este campo.';
    }
    if (value.length < 6) {
      return '$nombreCampo debe tener al menos 6 dígitos.';
    }
    final RegExp estructuraAlfanumerica = RegExp(r'^[a-zA-Z0-9]+$');
    if (!estructuraAlfanumerica.hasMatch(value)) {
      return 'Solo se admiten letras y números (sin puntos ni signos).';
    }
    return null;
  }

  Future<void> _validarYProcesarCambio(BuildContext modalContext, StateSetter setModalState) async {
    setModalState(() {
      _errorMessage = null;
    });

    if (!_formKey.currentState!.validate()) {
      return; 
    }

    if (_currentPasswordController == null || _newPasswordController == null || _currentUser == null || _currentUser.email == null) {
      return;
    }

    final String currentPasswordSnap = _currentPasswordController!.text;
    final String newPasswordSnap = _newPasswordController!.text;

    setModalState(() => _isLoading = true);

    try {
      AuthCredential credential = EmailAuthProvider.credential(
        email: _currentUser.email!,
        password: currentPasswordSnap,
      );

      await _currentUser.reauthenticateWithCredential(credential);
      
      setModalState(() => _isLoading = false);

      if (!modalContext.mounted) return;
      _mostrarDialogoConfirmacion(modalContext, setModalState, newPasswordSnap);

    } on FirebaseAuthException catch (e) {
      setModalState(() {
        _isLoading = false;
        _errorColor = Colors.red;
        if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
          _errorMessage = 'La contraseña actual es incorrecta';
        } else if (e.code == 'too-many-requests') {
          _errorMessage = 'Demasiados intentos. Inténtalo más tarde.';
        } else {
          _errorMessage = 'Error al verificar credenciales';
        }
      });
    } catch (e) {
      setModalState(() {
        _isLoading = false;
        _errorColor = Colors.red;
        _errorMessage = 'Ocurrió un error inesperado.';
      });
    }
  }

  void _mostrarDialogoConfirmacion(BuildContext modalContext, StateSetter setModalState, String nuevaContrasena) {
    showDialog(
      context: modalContext,
      barrierDismissible: false, 
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 28),
              SizedBox(width: 10),
              Text('¿Confirmar cambio?'),
            ],
          ),
          content: const Text(
            'La contraseña actual es correcta.\n\n¿Estás seguro de que deseas guardar la nueva contraseña? Se cerrará tu sesión por seguridad.',
            style: TextStyle(color: Colors.black87),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext), 
              child: const Text('Cancelar', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF388E3C),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () {
                Navigator.pop(dialogContext); 
                _ejecutarCambioFinal(modalContext, setModalState, nuevaContrasena); 
              },
              child: const Text('Sí, cambiar', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _ejecutarCambioFinal(BuildContext modalContext, StateSetter setModalState, String nuevaContrasena) async {
    setModalState(() => _isLoading = true);

    if (_currentUser == null) return;

    try {
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('trabajadores') 
          .doc(_currentUser.uid)
          .get();

      String nombre = 'Profesional';
      String emailPersonal = '';
      String emailCorp = _currentUser.email ?? '';


      if (userDoc.exists) {
        final data = userDoc.data() as Map<String, dynamic>;
        nombre = data['nombre'] ?? 'Profesional';
        emailPersonal = data['correoPersonal'] ?? '';
      }

      if (emailPersonal.isEmpty) {
        emailPersonal = emailCorp;
      }

      await _currentUser.updatePassword(nuevaContrasena);

      final url = Uri.parse(DemoRuntime.emailEndpoint);
      final response = await DemoRuntime.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'service_id': 'local-demo',
          'template_id': 'local-demo',
          'user_id': 'local-demo',
          'template_params': {
            'to_email': emailPersonal,
            'to_name': nombre,
            'subject_email': 'Notificación: Tu contraseña ha sido actualizada',
            'mensaje_cuerpo': 'Se ha procesado con éxito la actualización de tus credenciales.',
            'corporate_email': emailCorp,
            'temporary_password': nuevaContrasena,
            'nota_seguridad': 'Si no realizaste esta acción, contacta al administrador.',
          },
        }),
      );

      if (response.statusCode != 200) {
 
      }

      _currentPasswordController?.clear();
      _newPasswordController?.clear();
      _confirmPasswordController?.clear();

      if (modalContext.mounted) Navigator.pop(modalContext);
      await FirebaseAuth.instance.signOut();
      
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, 'login', (route) => false);
      }

    } catch (e) {
 

      setModalState(() {
        _isLoading = false;
        _errorColor = Colors.red;
        _errorMessage = 'No pudimos procesar el cambio en este momento. Por favor, intenta nuevamente más tarde.';
      });
    }
  }

  void _showChangePasswordBottomSheet(BuildContext context) {
    setState(() {
      _errorMessage = null;
    });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext modalContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                top: 24,
                left: 24,
                right: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey, 
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Cambiar Contraseña',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: _isLoading ? null : () => Navigator.pop(modalContext),
                          )
                        ],
                      ),
                      const SizedBox(height: 10),

                      if (_errorMessage != null) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: _errorColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: _errorColor.withValues(alpha: 0.5)),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.error_outline, color: _errorColor),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _errorMessage!,
                                  style: TextStyle(color: _errorColor, fontWeight: FontWeight.w600, fontSize: 14),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      
                      TextFormField(
                        controller: _currentPasswordController,
                        obscureText: true,
                        enabled: !_isLoading,
                        decoration: _inputDecoration('Contraseña Actual', Icons.lock_outline),
                        validator: (value) => _validarEstructuraContrasena(value, 'La contraseña actual'),
                      ),
                      const SizedBox(height: 16),
                      
                      TextFormField(
                        controller: _newPasswordController,
                        obscureText: true,
                        enabled: !_isLoading,
                        decoration: _inputDecoration('Nueva Contraseña', Icons.lock_reset_outlined),
                        validator: (value) => _validarEstructuraContrasena(value, 'La nueva contraseña'),
                      ),
                      const SizedBox(height: 16),
                      
                      TextFormField(
                        controller: _confirmPasswordController,
                        obscureText: true,
                        enabled: !_isLoading,
                        decoration: _inputDecoration('Confirmar Nueva Contraseña', Icons.check_circle_outline),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Por favor, confirma tu nueva contraseña.';
                          }
                          if (value != _newPasswordController?.text) {
                            return 'La confirmación no coincide con la nueva contraseña.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),

                      _isLoading
                          ? const Center(child: CircularProgressIndicator(color: Color(0xFF388E3C)))
                          : ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF388E3C),
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              onPressed: () => _validarYProcesarCambio(modalContext, setModalState),
                              child: const Text(
                                'Guardar',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.grey),
      prefixIcon: Icon(icon, color: const Color(0xFF388E3C)),
      focusedBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: Color(0xFF388E3C), width: 2),
      ),
      errorStyle: const TextStyle(color: Colors.red, fontWeight: FontWeight.w500),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 8,
          ),
        ],
      ),
      child: _buildActionRow(
        icon: Icons.lock_open_outlined,
        title: 'Cambiar Contraseña',
        color: const Color(0xFF388E3C),
        onTap: () => _showChangePasswordBottomSheet(context),
      ),
    );
  }

  Widget _buildActionRow({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        child: Row(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}