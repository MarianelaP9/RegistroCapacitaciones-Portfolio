import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'app/demo/demo_runtime.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:proyecto_flutter/app/routes/app_routes.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:proyecto_flutter/shared/widgets/container_auth_guardian.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';
import 'package:proyecto_flutter/features/rrhh/trabajadores/widgets/widgets_crear_empleado.dart';
import 'package:proyecto_flutter/features/rrhh/capacitaciones/containers/container_crear_capacitacion_dos.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  DemoRuntime.assertLocal();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  DemoRuntime.assertLocal();
  await FirebaseAuth.instance.useAuthEmulator(DemoRuntime.host, 54290);
  FirebaseFirestore.instance.useFirestoreEmulator(DemoRuntime.host, 54291);
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: false,
  );
  await Supabase.initialize(
    url: DemoRuntime.baseUrl,
    anonKey: 'demo-local-publishable',
    accessToken: () async => FirebaseAuth.instance.currentUser?.getIdToken(),
    debug: false,
  );

  await initializeDateFormatting('es_CL', null);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => EmpleadosProvider()),
        ChangeNotifierProvider(create: (_) => CapacitacionesProvider()),
      ],
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sistema RRHH',
      home: const ContainerAuthGuardian(),
      routes: AppRoutes.routes,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}

Future<void> loginUser(String email, String password) async {
  try {
    await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    print("Login exitoso");
  } catch (e) {

  }
}
