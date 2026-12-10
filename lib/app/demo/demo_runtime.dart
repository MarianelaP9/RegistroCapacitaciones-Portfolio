import 'dart:convert';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;

class DemoRuntime {
  static const host = String.fromEnvironment(
    'DEMO_HOST',
    defaultValue: '127.0.0.1',
  );
  static const projectId = 'demo-registro-portfolio';
  static const corporateDomain = 'empresa.example.test';
  static String get baseUrl => 'http://$host:54292';
  static String get emailEndpoint => '$baseUrl/mail/send';
  static String get accountEndpoint => '$baseUrl/admin/accounts';
  static void assertLocal() {
    if (!['127.0.0.1', 'localhost', '10.0.2.2'].contains(host)) {
      throw StateError(
        'Esta copia admite únicamente servicios locales de demostración.',
      );
    }
  }

  static Future<http.Response> post(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Encoding? encoding,
  }) async {
    assertLocal();
    if (url.host != host || url.scheme != 'http' || url.port != 54292) {
      throw StateError('Se rechazó una conexión fuera del adaptador local.');
    }
    final token = await FirebaseAuth.instance.currentUser?.getIdToken();
    return http
        .post(
          url,
          headers: {
            ...?headers,
            if (token != null) 'Authorization': 'Bearer $token',
          },
          body: body,
          encoding: encoding,
        )
        .timeout(const Duration(seconds: 15));
  }

  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    assertLocal();
    http.Response response;
    try {
      response = await http
          .post(
            Uri.parse('$baseUrl/session/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email.trim(), 'password': password}),
          )
          .timeout(const Duration(seconds: 12));
    } catch (_) {
      throw FirebaseAuthException(code: 'network-request-failed');
    }
    if (kDebugMode)
      debugPrint('DEMO_AUTH_STAGE gateway_http ${response.statusCode}');
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 200) {
      final code =
          (data['error'] as Map?)?['code']?.toString() ??
          'INVALID_LOGIN_CREDENTIALS';
      throw FirebaseAuthException(
        code: code == 'ACCOUNT_LOCKED'
            ? 'account-locked'
            : code == 'ACCOUNT_DISABLED'
            ? 'user-disabled'
            : response.statusCode == 503
            ? 'network-request-failed'
            : 'invalid-credential',
      );
    }
    UserCredential credential;
    try {
      credential = await FirebaseAuth.instance.signInWithCustomToken(
        data['customToken'] as String,
      );
      if (kDebugMode) debugPrint('DEMO_AUTH_STAGE firebase_sdk ok');
    } on FirebaseAuthException catch (error) {
      if (kDebugMode) debugPrint('DEMO_AUTH_STAGE firebase_sdk ${error.code}');
      rethrow;
    }
    final random = Random.secure();
    final token = base64UrlEncode(
      List<int>.generate(32, (_) => random.nextInt(256)),
    );
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('token_sesion_local', token);
    // Profile permissions and lockout are verified by the local adapter before authentication.
    await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(credential.user!.uid)
        .update({'dispositivo_activo': token});
    return {'success': true, 'rol': data['role']};
  }
}
