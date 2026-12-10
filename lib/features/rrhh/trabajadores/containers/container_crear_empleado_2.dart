import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:proyecto_flutter/features/rrhh/trabajadores/widgets/widgets_crear_empleado.dart';
import 'package:proyecto_flutter/core/utils/date_input_formatter.dart';

class ContainerCrearEmpleadoDos extends StatefulWidget {
  const ContainerCrearEmpleadoDos({super.key});

  @override
  State<ContainerCrearEmpleadoDos> createState() =>
      _ContainerCrearEmpleadoDosState();
}

class _ContainerCrearEmpleadoDosState extends State<ContainerCrearEmpleadoDos> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _apellidoController = TextEditingController();
  final _rutController = TextEditingController();
  final _salarioController = TextEditingController();
  final _cargoController = TextEditingController();
  final _edadController = TextEditingController();
  final _fechaIngresoController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _apellidoController.dispose();
    _rutController.dispose();
    _salarioController.dispose();
    _cargoController.dispose();
    _edadController.dispose();
    _fechaIngresoController.dispose();
    super.dispose();
  }

  
  bool validarRut(String rut) {
    rut = rut.replaceAll('.', '').replaceAll('-', '');
    if (rut.length < 2) return false;

    String dvIngresado = rut.substring(rut.length - 1).toUpperCase();
    String cuerpo = rut.substring(0, rut.length - 1);

    int suma = 0;
    int factor = 2;

    for (int i = cuerpo.length - 1; i >= 0; i--) {
      try {
        suma += int.parse(cuerpo[i]) * factor;
      } catch (e) {
        return false;
      }
      factor = (factor == 7) ? 2 : factor + 1;
    }

    int resto = 11 - (suma % 11);
    String dvCalculado;
    if (resto == 11) {
      dvCalculado = "0";
    } else if (resto == 10) {
      dvCalculado = "K";
    } else {
      dvCalculado = resto.toString();
    }

    return dvIngresado == dvCalculado;
  }

  
  void _formatearRut(String value) {
    String limpio = value.replaceAll(RegExp(r'[^0-9kK]'), '');
    if (limpio.isEmpty) {
      _rutController.text = '';
      return;
    }
    if (limpio.length > 9) {
      limpio = limpio.substring(0, 9);
    }

    String cuerpo = limpio.length > 1
        ? limpio.substring(0, limpio.length - 1)
        : limpio;
    String dv = limpio.length > 1 ? limpio.substring(limpio.length - 1) : '';

    final buffer = StringBuffer();
    int contador = 0;
    for (int i = cuerpo.length - 1; i >= 0; i--) {
      buffer.write(cuerpo[i]);
      contador++;
      if (contador == 3 && i != 0) {
        buffer.write('.');
        contador = 0;
      }
    }
    String cuerpoFormateado = buffer.toString().split('').reversed.join('');
    String rutFormateado = dv.isNotEmpty
        ? '$cuerpoFormateado-$dv'
        : cuerpoFormateado;

    _rutController.value = TextEditingValue(
      text: rutFormateado,
      selection: TextSelection.collapsed(offset: rutFormateado.length),
    );
  }

  
  void _formatearSalario(String value) {
    if (value.isEmpty) {
      _salarioController.text = '';
      return;
    }
    String limpio = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (limpio.length > 7) {
      limpio = limpio.substring(0, 7);
    }

    final numero = int.tryParse(limpio);
    if (numero == null) return;
    final formateado = '\$${NumberFormat.decimalPattern('es_CL').format(numero)}';
    _salarioController.value = TextEditingValue(
      text: formateado,
      selection: TextSelection.collapsed(offset: formateado.length),
    );
  }

  
  Future<void> _guardarEmpleado() async {
    if (!_formKey.currentState!.validate() || _isLoading) return;

    
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;
    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(currentUser.uid)
          .get();

      if (!userDoc.exists || (userDoc.data()?['rol'] != 'rrhh' && userDoc.data()?['rol'] != 'admin')) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error: No tienes permisos para crear empleados.')),
        );
        return;
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error de validación de permisos: $e')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final rutLimpio = _rutController.text.replaceAll('.', '').replaceAll('-', '').toUpperCase();
    final fechaIngreso = _fechaIngresoController.text.trim();
    final edadLimpia = int.tryParse(_edadController.text) ?? 0;
    
    final salarioLimpio = int.tryParse(
      _salarioController.text.replaceAll(RegExp(r'[^0-9]'), ''),
    ) ?? 0;

    try {
      final docRef = FirebaseFirestore.instance
          .collection('empleados')
          .doc(rutLimpio);
      final docSnapshot = await docRef.get();

      if (docSnapshot.exists) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Este RUT ya ha sido registrado')),
        );
        return;
      }

      final empleado = {
        'nombres': _nombreController.text.trim(),
        'apellidos': _apellidoController.text.trim(),
        'rut': _rutController.text.trim().toUpperCase(),
        'cargo': _cargoController.text.trim(),
        'salario': salarioLimpio,
        'edad': edadLimpia,
        'fechaIngreso': fechaIngreso,
        'estado': 'activo',
        'fechaCreacion': FieldValue.serverTimestamp(),
      };

      await docRef.set(empleado);
    
      if (!mounted) return;

      context.read<EmpleadosProvider>().notificarNuevoEmpleado();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text('Empleado guardado correctamente'),
        ),
      );

      _formKey.currentState!.reset();
      _nombreController.clear();
      _apellidoController.clear();
      _rutController.clear();
      _cargoController.clear();
      _salarioController.clear();
      _edadController.clear();
      _fechaIngresoController.clear();
      
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al guardar: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView( 
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLabel('Nombres'),
              TextFormField(
                controller: _nombreController,
                enabled: !_isLoading,
                inputFormatters: [
                  FilteringTextInputFormatter.deny(RegExp(r'[0-9]')),
                  LengthLimitingTextInputFormatter(30),
                ],
                decoration: _inputDecoration('Ej: Juan Carlos'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'Ingrese los nombres';
                  if (value.trim().length < 3) return 'El nombre debe tener al menos 3 caracteres';
                  return null;
                },
              ),
              const SizedBox(height: 20),

              _buildLabel('Apellidos'),
              TextFormField(
                controller: _apellidoController,
                enabled: !_isLoading,
                inputFormatters: [
                  FilteringTextInputFormatter.deny(RegExp(r'[0-9]')),
                  LengthLimitingTextInputFormatter(40),
                ],
                decoration: _inputDecoration('Ej: Pérez González'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'Ingrese los apellidos';
                  if (value.trim().length < 2) return 'El apellido debe tener al menos 2 caracteres';
                  return null;
                },
              ),
              const SizedBox(height: 20),

              _buildLabel('RUT'),
              TextFormField(
                controller: _rutController,
                enabled: !_isLoading,
                keyboardType: TextInputType.text,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9kK]')),
                ],
                decoration: _inputDecoration('12.345.678-9'),
                onChanged: _formatearRut,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Ingrese el RUT';
                  final limpio = value.replaceAll('.', '').replaceAll('-', '');
                  if (limpio.length < 8 || limpio.length > 9) {
                    return 'El RUT debe tener entre 8 y 9 dígitos';
                  }
                  if (!validarRut(value)) return 'RUT inválido';
                  return null;
                },
              ),
              const SizedBox(height: 20),

              _buildLabel('Edad'),
              TextFormField(
                controller: _edadController,
                enabled: !_isLoading,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(3),
                ],
                decoration: _inputDecoration('Ej: 35'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'Ingrese la edad';
                  final numero = int.tryParse(value);
                  if (numero == null) return 'Ingrese una edad válida';
                  if (numero < 18) return 'La edad mínima requerida es 18 años';
                  if (numero > 75) return 'La edad máxima permitida es 75 años';
                  return null;
                },
              ),
              const SizedBox(height: 20),

              _buildLabel('Cargo'),
              TextFormField(
                controller: _cargoController,
                enabled: !_isLoading,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-ZáéíóúÁÉÍÓÚñÑ\s\-]')),
                  LengthLimitingTextInputFormatter(50), 
                ],
                decoration: _inputDecoration('Ej: Analista de RRHH'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'Ingrese el cargo';
                  if (value.trim().length < 3) return 'El cargo es muy corto';
                  return null;
                },
              ),
              const SizedBox(height: 20),

              _buildLabel('Fecha de Ingreso'),
              TextFormField(
                controller: _fechaIngresoController,
                enabled: !_isLoading,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(8),
                  DateInputFormatter(),
                ],
                decoration: _inputDecoration('DD/MM/YYYY').copyWith(
                  prefixIcon: const Icon(Icons.calendar_today),
                ),
                validator: (value) {
                  if (value == null || value.length != 10) return 'Formato: DD/MM/YYYY';

                  final partes = value.split('/');
                  final dia = int.tryParse(partes[0]) ?? 0;
                  final mes = int.tryParse(partes[1]) ?? 0;
                  final anio = int.tryParse(partes[2]) ?? 0;

                  if (anio < 1950 || anio > 2026) return 'Año fuera de rango (1950-2026)';
                  if (mes < 1 || mes > 12) return 'Mes inválido';

                  final diasEnMes = [0, 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
                  bool esBisiesto = (anio % 4 == 0 && anio % 100 != 0) || (anio % 400 == 0);
                  if (esBisiesto) diasEnMes[2] = 29;

                  if (dia < 1 || dia > diasEnMes[mes]) return 'Día inválido para el mes seleccionado';

                  return null;
                },
              ),
              const SizedBox(height: 20),

              _buildLabel('Salario (CLP)'),
              TextFormField(
                controller: _salarioController,
                enabled: !_isLoading,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                decoration: _inputDecoration('\$500.000'),
                onChanged: _formatearSalario,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Ingrese el salario';
                  
                  final limpio = value.replaceAll(RegExp(r'[^0-9]'), '');
                  if (limpio.isEmpty) return 'Ingrese el salario';

                  final numero = int.tryParse(limpio) ?? 0;
                  if (numero < 500000) return 'El salario debe ser al menos el mínimo legal (\$500.000)';
                  if (numero > 2000000) return 'El salario no puede superar los \$2.000.000';
                  return null;
                },
              ),
              const SizedBox(height: 30),

              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.only(bottom: 20),
                  child: Center(child: CircularProgressIndicator(color: Color(0xFF2E7D32))),
                ),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _guardarEmpleado,
                  icon: const Icon(Icons.save_alt, color: Colors.white),
                  label: const Text(
                    'Guardar Empleado',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
        ],
      );

  InputDecoration _inputDecoration(String hint) => InputDecoration(
        hintText: hint,
        border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.grey),
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF2E7D32), width: 2),
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      );
}