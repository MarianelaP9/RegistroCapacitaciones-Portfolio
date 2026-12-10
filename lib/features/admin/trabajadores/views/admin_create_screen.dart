import 'package:proyecto_flutter/app/demo/demo_runtime.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:math';
import 'dart:convert';
import 'package:proyecto_flutter/features/admin/auditoria/services/auditoria_admin_service.dart';
import 'package:proyecto_flutter/features/admin/trabajadores/views/rut_formatter.dart';

class AdminCreateScreen extends StatefulWidget {
  final VoidCallback? onReturnToInicio;

  const AdminCreateScreen({super.key, this.onReturnToInicio});

  @override
  State<AdminCreateScreen> createState() => _AdminCreateScreenState();
}

class _AdminCreateScreenState extends State<AdminCreateScreen> {
  
  final _formKey = GlobalKey<FormState>();

  final _nombreController = TextEditingController();
  final _rutController = TextEditingController();
  final _usuarioCorporativoController = TextEditingController();
  final _correoPersonalController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _claveController = TextEditingController();

  
  final FocusNode _rutFocusNode = FocusNode();
  final FocusNode _usuarioFocusNode = FocusNode();
  final FocusNode _correoPersonalFocusNode = FocusNode();
  final FocusNode _telefonoFocusNode = FocusNode();

  
  String? _rutError;
  bool _isRutValid = false;
  String? _usuarioError;
  bool _isUsuarioValid = false;
  String? _correoPersonalError;
  bool _isCorreoPersonalValid = false;
  String? _telefonoError;
  bool _isTelefonoValid = false;
  bool _isLoading = false;
  String _selectedRole = 'RRHH';

  @override
  void initState() {
    super.initState();
    _rutFocusNode.addListener(_onRutFocusChange);
    _usuarioFocusNode.addListener(_onUsuarioFocusChange);
    _correoPersonalFocusNode.addListener(_onCorreoPersonalFocusChange);
    _telefonoFocusNode.addListener(_onTelefonoFocusChange);
    _generarClaveAleatoria();
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _rutController.dispose();
    _usuarioCorporativoController.dispose();
    _correoPersonalController.dispose();
    _telefonoController.dispose();
    _claveController.dispose();
    _rutFocusNode.removeListener(_onRutFocusChange);
    _rutFocusNode.dispose();
    _usuarioFocusNode.removeListener(_onUsuarioFocusChange);
    _usuarioFocusNode.dispose();
    _correoPersonalFocusNode.removeListener(_onCorreoPersonalFocusChange);
    _correoPersonalFocusNode.dispose();
    _telefonoFocusNode.removeListener(_onTelefonoFocusChange);
    _telefonoFocusNode.dispose();
    super.dispose();
  }

  void _generarClaveAleatoria() {
    const caracteres =
        'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random();
    String claveNueva = List.generate(
      6,
      (index) => caracteres[random.nextInt(caracteres.length)],
    ).join();
    setState(() {
      _claveController.text = claveNueva;
    });
  }

  void _onRutFocusChange() {
    if (!_rutFocusNode.hasFocus) _validarRutInmediato();
  }

  void _onUsuarioFocusChange() {
    if (!_usuarioFocusNode.hasFocus) _validarUsuarioInmediato();
  }

  void _onCorreoPersonalFocusChange() {
    if (!_correoPersonalFocusNode.hasFocus) _validarCorreoPersonalInmediato();
  }

  void _onTelefonoFocusChange() {
    if (!_telefonoFocusNode.hasFocus) _validarTelefonoInmediato();
  }

  Future<void> _enviarCorreoNotificacion({
    required String nombreEmpleado,
    required String correoPersonal,
    required String correoCorporativo,
    required String claveProvisoria,
  }) async {
    const String serviceId = 'local-demo';
    const String templateId = 'local-demo';
    const String userId = 'local-demo';

    final url = Uri.parse(DemoRuntime.emailEndpoint);

    try {
      final response = await DemoRuntime.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'service_id': serviceId,
          'template_id': templateId,
          'user_id': userId,
          'template_params': {
            'to_name': nombreEmpleado,
            'to_email': correoPersonal,
            'corporate_email': correoCorporativo,
            'temporary_password': claveProvisoria,
          },
        }),
      );
      if (response.statusCode == 200) {
        print('📧 EmailJS: Correo enviado con éxito.');
      } else {

      }
    } catch (e) {

    }
  }

  Future<void> _validarUsuarioInmediato() async {
    String usuario = _usuarioCorporativoController.text.trim().toLowerCase();
    if (usuario.isEmpty) {
      setState(() {
        _usuarioError = null;
        _isUsuarioValid = false;
      });
      return;
    }
    String correoCompleto = '$usuario@empresa.example.test';
    try {
      final resultado = await FirebaseFirestore.instance
          .collection('trabajadores')
          .where('email', isEqualTo: correoCompleto)
          .get();

      if (resultado.docs.isNotEmpty) {
        setState(() {
          _usuarioError = 'El correo $correoCompleto ya está ocupado.';
          _isUsuarioValid = false;
        });
      } else {
        setState(() {
          _usuarioError = 'Disponible: $correoCompleto';
          _isUsuarioValid = true;
        });
      }
    } catch (e) {
      setState(() {
        _usuarioError = 'Error al verificar disponibilidad.';
        _isUsuarioValid = false;
      });
    }
  }

  void _validarCorreoPersonalInmediato() {
    String email = _correoPersonalController.text.trim();
    if (email.isEmpty) {
      setState(() {
        _correoPersonalError = null;
        _isCorreoPersonalValid = false;
      });
      return;
    }
    final RegExp emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(email)) {
      setState(() {
        _correoPersonalError = 'Formato inválido (Falta @ o dominio).';
        _isCorreoPersonalValid = false;
      });
    } else {
      setState(() {
        _correoPersonalError =
            null; 
        _isCorreoPersonalValid = true;
      });
    }
  }


String _obtenerTelefonoLimpio(String texto) {
  String numeros = texto.replaceAll(RegExp(r'[^0-9]'), '');


  if (numeros.startsWith('56')) {
    numeros = numeros.substring(2);
  }

  return numeros;
}

void _formatearTelefonoEnVivo(String valor) {
  String numeros = _obtenerTelefonoLimpio(valor);

  if (numeros.length > 9) {
    numeros = numeros.substring(0, 9);
  }

 
  if (numeros.isEmpty) {
    if (_telefonoController.text.isNotEmpty) {
      _telefonoController.clear();
    }

    setState(() {
      _isTelefonoValid = true; 
      _telefonoError = null;
    });

    return;
  }

  final telefonoFormateado = '+56 $numeros';

  if (_telefonoController.text != telefonoFormateado) {
    _telefonoController.value = TextEditingValue(
      text: telefonoFormateado,
      selection: TextSelection.collapsed(
        offset: telefonoFormateado.length,
      ),
    );
  }

  setState(() {
    _isTelefonoValid = numeros.length == 9;
    _telefonoError = null; 
  });
}

void _validarTelefonoInmediato() {
  final texto = _telefonoController.text.trim();

  if (texto.isEmpty) {
    setState(() {
      _isTelefonoValid = true; 
      _telefonoError = null;
    });
    return;
  }

  final numeros = _obtenerTelefonoLimpio(texto);

  setState(() {
    _isTelefonoValid = numeros.length == 9;
    _telefonoError = null; 
  });
}

  Future<void> _validarRutInmediato() async {
    
    String rutLimpio = _rutController.text
        .trim()
        .replaceAll('.', '')
        .replaceAll('-', '')
        .toUpperCase();
    
    
    if (rutLimpio.isEmpty) {
      setState(() {
        _rutError = null;
        _isRutValid = false;
      });
      return;
    }

    if (rutLimpio.length < 2) {
      setState(() {
        _rutError = 'El RUT debe tener al menos 2 caracteres.';
        _isRutValid = false;
      });
      return;
    }

    if (!RegExp(r'^[0-9K]+$').hasMatch(rutLimpio)) {
      setState(() {
        _rutError = 'El RUT solo puede contener números y la letra K.';
        _isRutValid = false;
      });
      return;
    }

    if (!_validarAlgoritmoRut(rutLimpio)) {
      setState(() {
        _rutError = 'El RUT ingresado no es válido.';
        _isRutValid = false;
      });
      return;
    }

    try {
      final resultado = await FirebaseFirestore.instance
          .collection('trabajadores')
          .where('rut', isEqualTo: _rutController.text.trim())
          .get();
      
      if (resultado.docs.isNotEmpty) {
        setState(() {
          _rutError = 'Este RUT ya ha sido usado.';
          _isRutValid = false;
        });
      } else {
        setState(() {
          _rutError = null; 
          _isRutValid = true;
        });
      }
    } catch (e) {
      setState(() {
        _rutError = 'Error al verificar RUT.';
        _isRutValid = false;
      });
    }
  }

  bool _validarAlgoritmoRut(String rut) {
    if (rut.length < 2) return false;
    String dv = rut.substring(rut.length - 1);
    String cuerpo = rut.substring(0, rut.length - 1);
    int? rutNums = int.tryParse(cuerpo);
    if (rutNums == null) return false;
    int suma = 0, multiplicador = 2;
    for (int i = cuerpo.length - 1; i >= 0; i--) {
      suma += int.parse(cuerpo[i]) * multiplicador;
      multiplicador = multiplicador == 7 ? 2 : multiplicador + 1;
    }
    int dvEsperadoNum = 11 - (suma % 11);
    String dvEsperado = dvEsperadoNum == 11
        ? '0'
        : dvEsperadoNum == 10
        ? 'K'
        : dvEsperadoNum.toString();
    return dv == dvEsperado;
  }

  Future<void> _crearTrabajadorEnFirebase() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('trabajadores')
          .doc(currentUser.uid)
          .get();

      if (!userDoc.exists || userDoc.data()?['rol'] != 'admin') {
        _mostrarSnackBar(
          'Error: No tienes permisos de administrador para realizar esta acción.',
          Colors.red,
        );
        return;
      }
    } catch (e) {
      _mostrarSnackBar('Error de validación de permisos: $e', Colors.red);
      return;
    }

    await _validarRutInmediato();
    await _validarUsuarioInmediato();
    _validarCorreoPersonalInmediato();
    _validarTelefonoInmediato();

    
    bool formularioNativoValido = _formKey.currentState!.validate();

    if (!formularioNativoValido ||
        !_isRutValid ||
        !_isUsuarioValid ||
        !_isCorreoPersonalValid) {
      _mostrarSnackBar(
        'Por favor, corrige los campos marcados en rojo.',
        Colors.red,
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    String emailCorporativoFinal =
        '${_usuarioCorporativoController.text.trim().toLowerCase()}@empresa.example.test';
    String claveGenerada = _claveController.text.trim();
    String correoPersonalDestino = _correoPersonalController.text.trim();
    String nombreTrabajador = _nombreController.text.trim();

    try {
      final urlAuth = Uri.parse(
        DemoRuntime.accountEndpoint,
      );

      final responseAuth = await DemoRuntime.post(
        urlAuth,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': emailCorporativoFinal,
          'password': claveGenerada,
          'returnSecureToken': false,
          'role': _selectedRole == 'RRHH' ? 'rrhh' : 'psicologo',
          'name': nombreTrabajador,
        }),
      );

      if (responseAuth.statusCode != 200) {
        final errorBody = jsonDecode(responseAuth.body);
        String mensajeError =
            errorBody['error']['message'] ?? 'Error al crear credenciales';
        if (mensajeError == 'EMAIL_EXISTS') {
          mensajeError = 'Ese nombre de usuario corporativo ya está tomado.';
        }
        throw Exception(mensajeError);
      }

      final dataAuth = jsonDecode(responseAuth.body);
      String uid = dataAuth['localId'];
      String rolFirebase = _selectedRole == 'RRHH' ? 'rrhh' : 'psicologo';

      await FirebaseFirestore.instance.collection('trabajadores').doc(uid).set({
        'uid': uid,
        'nombre': nombreTrabajador,
        'rut': _rutController.text.trim(),
        'email': emailCorporativoFinal,
        'correoPersonal': correoPersonalDestino,
        'telefono': _telefonoController.text.trim().isEmpty
            ? ''
            : _telefonoController.text.trim(),
        'rol': rolFirebase,
        'activo': true,
        'fechaCreacion': FieldValue.serverTimestamp(),
      });

      await _enviarCorreoNotificacion(
        nombreEmpleado: nombreTrabajador,
        correoPersonal: correoPersonalDestino,
        correoCorporativo: emailCorporativoFinal,
        claveProvisoria: claveGenerada,
      );

      await AuditoriaAdminService.adminCreoUsuario(
        nombre: nombreTrabajador,
        rol: rolFirebase,
        email: emailCorporativoFinal,
      );

      _nombreController.clear();
      _rutController.clear();
      _usuarioCorporativoController.clear();
      _correoPersonalController.clear();
      _telefonoController.clear();
      _generarClaveAleatoria();

      setState(() {
        _rutError = null;
        _isRutValid = false;
        _usuarioError = null;
        _isUsuarioValid = false;
        _correoPersonalError = null;
        _isCorreoPersonalValid = false;
        _telefonoError = null;
        _isTelefonoValid = false;
      });

      _mostrarSnackBar(
        '¡Trabajador creado y credenciales enviadas!',
        const Color(0xFF2E7D32),
      );
    } catch (e) {
      _mostrarSnackBar(e.toString().replaceAll('Exception: ', ''), Colors.red);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _mostrarSnackBar(String mensaje, Color colorFondo) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          mensaje,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        backgroundColor: colorFondo,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _manejarSalida() {
    if (widget.onReturnToInicio != null) {
      widget.onReturnToInicio!();
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color verdeBoton = Color(0xFF008744);
    const Color fondoGrisPantalla = Color(0xFFF5F5F5);

    return PopScope(
      canPop: widget.onReturnToInicio == null,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _manejarSalida();
      },
      child: Scaffold(
        backgroundColor: fondoGrisPantalla,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new,
              color: verdeBoton,
              size: 22,
            ),
            onPressed: _manejarSalida,
          ),
          title: const Text(
            'Crear Trabajador',
            style: TextStyle(
              color: Color(0xFF202124),
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 24.0,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInputField(
                    label: 'Nombre Completo *',
                    hint: 'Ej: Juan Pérez González',
                    controller: _nombreController,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'El nombre completo es obligatorio';
                      }
                      return null;
                    },
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'[a-zA-ZáéíóúÁÉÍÓÚñÑ\s]'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _buildInputField(
                    label: 'RUT *',
                    hint: '12.345.678-9',
                    controller: _rutController,
                    focusNode: _rutFocusNode,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty)
                        return 'El RUT es obligatorio';
                      if (!_isRutValid)
                        return _rutError ?? 'RUT inválido o ya registrado';
                      return null;
                    },
                    inputFormatters: [
                      
                      FilteringTextInputFormatter.allow(
                        RegExp(r'[0-9kK\.\-]')
                      ),
                      
                      LengthLimitingTextInputFormatter(12),
                      RutFormatter(),
                    ],
                  ),
                  const SizedBox(height: 20),
                  
                  _buildInputField(
                    label: 'Usuario Corporativo *',
                    hint: 'ej: jperez',
                    controller: _usuarioCorporativoController,
                    focusNode: _usuarioFocusNode,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty)
                        return 'El usuario es obligatorio';
                      if (!_isUsuarioValid)
                        return _usuarioError ?? 'Usuario no disponible';
                      return null;
                    },
                    suffixIcon: const Padding(
                      padding: EdgeInsets.only(right: 16.0, top: 14.0),
                      child: Text(
                        '@empresa.example.test',
                        style: TextStyle(
                          color: Color(0xFF757575),
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  if (_usuarioError != null) ...[
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.only(left: 2),
                      child: Text(
                        _usuarioError!,
                        style: TextStyle(
                          color: _isUsuarioValid
                              ? const Color(0xFF388E3C)
                              : Colors.red,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  _buildInputField(
                    label: 'Correo Personal (Notificación) *',
                    hint: 'ejemplo@gmail.com',
                    controller: _correoPersonalController,
                    keyboardType: TextInputType.emailAddress,
                    focusNode: _correoPersonalFocusNode,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty)
                        return 'El correo personal es obligatorio';
                      if (!_isCorreoPersonalValid)
                        return _correoPersonalError ??
                            'Formato de correo inválido';
                      return null;
                    },
                  ),
                  if (_correoPersonalError != null) ...[
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.only(left: 2),
                      child: Text(
                        _correoPersonalError!,
                        style: TextStyle(
                          color: _isCorreoPersonalValid
                              ? const Color(0xFF388E3C)
                              : Colors.red,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                const SizedBox(height: 20),
                  _buildInputField(
                    label: 'Teléfono',
                    hint: 'Ej: 91234567',
                    controller: _telefonoController,
                    keyboardType: TextInputType.phone,
                    focusNode: _telefonoFocusNode,
                    onChanged: _formatearTelefonoEnVivo,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return null; 
                      }

                      final numeros = _obtenerTelefonoLimpio(val);

                      if (numeros.length != 9) {
                        return 'Debe contener 9 dígitos.';
                      }

                      return null;
                    },
                    inputFormatters: [LengthLimitingTextInputFormatter(14)],
                  ),
                  if (_telefonoError != null) ...[
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.only(left: 2),
                      child: Text(
                        _telefonoError!,
                        style: TextStyle(
                          color: _isTelefonoValid
                              ? const Color(0xFF388E3C)
                              : Colors.red,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  const Padding(
                    padding: EdgeInsets.only(bottom: 8.0, left: 2),
                    child: Text(
                      'Rol Asignado *',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF202124),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F3F4),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFF757575).withOpacity(0.6),
                        width: 1,
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedRole,
                        isExpanded: true,
                        icon: const Icon(
                          Icons.keyboard_arrow_down,
                          color: Color(0xFF757575),
                        ),
                        dropdownColor: Colors.white,
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 16,
                        ),
                        items: <String>['RRHH', 'Psicólogo'].map((
                          String value,
                        ) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                        onChanged: (newValue) => setState(() {
                          _selectedRole = newValue!;
                        }),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  _buildInputField(
                    label: 'Clave Provisoria Autogenerada *',
                    hint: 'Generando...',
                    controller: _claveController,
                    readOnly: true, 
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.refresh, color: Color(0xFF757575)),
                      onPressed: _generarClaveAleatoria,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Generando...',
                      filled: true,
                      fillColor: const Color(0xFFE8E8E8), 
                      hintStyle: const TextStyle(color: Color(0xFF757575), fontSize: 15),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.refresh, color: Color(0xFF757575)),
                        onPressed: _generarClaveAleatoria,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: const Color(0xFF757575).withOpacity(0.4),
                          width: 1,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: Color(0xFF008744),
                          width: 1.5,
                        ),
                      ),
                      disabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: const Color(0xFF757575).withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: Colors.red, width: 1.2),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: Colors.red, width: 1.8),
                      ),
                      errorStyle: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(height: 36),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: verdeBoton,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: const BorderSide(
                            color: Color(0xFF007038),
                            width: 1,
                          ),
                        ),
                        elevation: 1,
                      ),
                      onPressed: _isLoading ? null : _crearTrabajadorEnFirebase,
                      icon: _isLoading
                          ? const SizedBox.shrink()
                          : const Icon(
                              Icons.download_outlined,
                              color: Colors.white,
                              size: 22,
                            ),
                      label: _isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            )
                          : const Text(
                              'Crear e Informar Trabajador',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required String hint,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    bool isObscure = false,
    bool readOnly = false, 
    FocusNode? focusNode,
    List<TextInputFormatter>? inputFormatters,
    ValueChanged<String>? onChanged,
    String? Function(String?)? validator,
    Widget? suffixIcon,
    Widget? prefixIcon,
    InputDecoration? decoration,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8.0, left: 2),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Color(0xFF202124),
            ),
          ),
        ),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: isObscure,
          readOnly: readOnly, 
          focusNode: focusNode,
          inputFormatters: inputFormatters,
          onChanged: onChanged,
          validator: validator,
          style: TextStyle(
            color: readOnly ? Colors.grey[700] : Colors.black87, 
            fontSize: 16
          ),
          decoration: decoration ?? InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: readOnly ? const Color(0xFFE8E8E8) : const Color(0xFFF1F3F4),
            hintStyle: const TextStyle(color: Color(0xFF757575), fontSize: 15),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            suffixIcon: suffixIcon,
            prefixIcon: prefixIcon,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: const Color(0xFF757575).withOpacity(0.6),
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: Color(0xFF008744),
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Colors.red, width: 1.2),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Colors.red, width: 1.8),
            ),
            errorStyle: const TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: const Color(0xFF757575).withOpacity(0.3),
                width: 1,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
