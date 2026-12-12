# Registro de Capacitaciones y Evaluación Psicológica · Portafolio

Aplicación académica colaborativa en **Flutter y Dart** para gestionar fichas de trabajadores, capacitaciones, derivaciones, informes y administración por roles. Reúne los flujos de RRHH y psicología y conserva las pantallas, componentes, colores y navegación del proyecto universitario.

La edición de portafolio ejecuta **servicios independientes con datos ficticios**. No utiliza ni modifica Firebase, Supabase o EmailJS del equipo. [Créditos y contribuciones verificables](CREDITS.md).

## Funcionalidades

- Inicio de sesión, perfiles, cuentas activas y roles administrador, RRHH y psicólogo.
- Administración de usuarios, confirmación de acciones y auditoría.
- Fichas de trabajadores, búsqueda, validaciones, edición y derivación.
- Capacitaciones, asignación de participantes y registro de realización.
- Seguimiento de casos, estados, historial, generación y carga de informes PDF.
- Documentos privados y enlaces firmados de corta duración; correo de demostración capturado localmente.
- Bloqueo temporal del administrador después de cinco intentos fallidos y manejo de desconexión.

## Arquitectura

La aplicación mantiene Flutter/Dart, Provider, Firebase Authentication, Cloud Firestore, Supabase y sus componentes PDF. Las dependencias originales declaraban rangos y no incluían lockfile; esta edición fija su resolución en `pubspec.lock`. Se verificó con Flutter 3.44.2 y Dart 3.12.2.

```mermaid
flowchart LR
    A[Flutter original] --> F[Firebase Auth y Firestore Emulator]
    A --> G[Adaptador local de compatibilidad]
    G --> F
    G --> S[Supabase Storage y PostgREST locales]
    S --> D[(PostgreSQL independiente)]
    G --> M[Mailpit local]
```

El adaptador conserva el uso real de Firebase y Supabase: verifica la sesión y el rol antes de permitir documentos o administración, y captura las notificaciones de EmailJS en Mailpit. Evita consultar perfiles personales antes de autenticarse. Solo admite el proyecto `demo-registro-portfolio` y hosts de loopback o el alias Android `10.0.2.2`. No es un backend simulado ni usa servicios cloud. [Contrato local](docs/local-api.openapi.json).

## Capturas reales

Ejecución web contra Firebase Emulator y Supabase locales, con personas y casos ficticios:

![Fichas de empleados de demostración](docs/capturas/web-rrhh-empleados.png)
![Capacitaciones de demostración](docs/capturas/web-rrhh-capacitaciones.png)
![Derivaciones ficticias](docs/capturas/web-psicologo-derivaciones.png)

[Administrador](docs/capturas/web-admin-inicio.png) · [Acceso original conservado, render de widget](docs/capturas/widget-acceso-390.png). La comparación de acceso a 390 y 1440 píxeles conserva todos los píxeles salvo el sufijo del correo de ejemplo; no se ejecutó el backend del equipo para producir la referencia.

Ejecución del APK en Android, con la interfaz original y datos ficticios:

<img src="docs/capturas/android-rrhh-empleados.png" alt="Empleados en Android" width="280"> <img src="docs/capturas/android-psicologo-derivaciones.png" alt="Derivaciones en Android" width="280">

## Instalar y ejecutar

Requisitos: Flutter 3.44.2 con Dart 3.12.2, Node 24, Python 3.10 o posterior, Java 21, Docker con Compose v2 y Firebase CLI 15.18.0. Para Android se necesitan SDK y emulador/dispositivo compatibles. No se requiere una cuenta ni un proyecto Firebase de pago.

```sh
git clone https://github.com/MarianelaP9/RegistroCapacitaciones-Portfolio.git
cd RegistroCapacitaciones-Portfolio
flutter pub get --enforce-lockfile
npm --prefix tools/local ci
npm install -g firebase-tools@15.18.0
python scripts/start_local.py
npm --prefix tools/local run seed
```

En Linux use `python3` si el comando `python` no está disponible y configure `JAVA_HOME` a su JDK 21. En Windows, el iniciador aprovecha el JDK 21 de Android Studio cuando está instalado, sin cambiar Java global.

Para un emulador Android estándar (el APK entregado también utiliza `10.0.2.2`):

```sh
flutter run -d <ID_DEL_EMULADOR> --dart-define=DEMO_HOST=10.0.2.2
```

Los identificadores de dispositivo se obtienen con `flutter devices`. Para web, en una instalación compatible:

```sh
flutter run -d chrome --dart-define=DEMO_HOST=127.0.0.1 --web-port=5207
```

El visor `flutter_pdfview` y algunas operaciones de archivos son originalmente móviles. La existencia de carpetas web/Windows no garantiza que todos los recorridos nativos funcionen en esas plataformas. No se sustituye el visor para forzar compatibilidad. Las verificaciones finales y limitaciones se documentan en [VERIFICACION](docs/VERIFICACION.md).

## Acceso local de demostración

El generador crea un archivo **`.env` ignorado** con contraseñas aleatorias; conserva un archivo existente y no imprime secretos.

| Rol | Correo ficticio | Contraseña local |
| --- | --- | --- |
| Administrador | `admin@empresa.example.test` | `DEMO_ADMIN_PASSWORD` de `.env` |
| RRHH | `rrhh@empresa.example.test` | `DEMO_RRHH_PASSWORD` de `.env` |
| Psicólogo | `psicologo@empresa.example.test` | `DEMO_PSICOLOGO_PASSWORD` de `.env` |

La bandeja de notificaciones está en http://127.0.0.1:54295 y los emuladores en http://127.0.0.1:54298. Los correos quedan en Mailpit; no se envían a personas reales. La carga incluye tres fichas de trabajadores, capacitaciones pendientes/realizadas, casos de demostración y un PDF expresamente ficticio, sin contenido clínico. Repetir `seed` preserva cuentas y contraseñas.

Los puertos 54290–54298 pertenecen exclusivamente a esta instalación; PostgreSQL no publica un puerto. Los emuladores conservan datos solo mientras están activos, salvo exportación explícita a una carpeta privada. No use información real ni exponga estos servicios a una red pública: los emuladores no son servicios de producción y sus tokens no tienen la garantía criptográfica de Firebase cloud.

## Pruebas y seguridad

```sh
flutter analyze --no-fatal-infos
flutter test
npm --prefix tools/local test
flutter build apk --debug --dart-define=DEMO_HOST=10.0.2.2
```

La suite de integración usa Firebase Emulator y Supabase Storage reales: comprueba autenticación, roles, rechazo de accesos anónimos, gestión de fichas/capacitaciones, archivos privados, correo local y bloqueo del administrador. No contacta al proyecto original.

El proyecto de referencia tenía una prueba de contador que no pertenecía a la aplicación. Se conserva privadamente como evidencia y se sustituye por pruebas de la pantalla real de acceso, validaciones y utilidades existentes. Los avisos informativos históricos se documentan; CI falla ante errores y warnings, sin rediseñar widgets para eliminar recomendaciones de estilo.

Se excluyen `.env`, tokens originales, configuraciones privadas, documentos internos, APK antiguos, cachés, logs y datos de emuladores. Los identificadores públicos Firebase y la clave anon de Supabase se distinguen de secretos; también se reemplazan porque esta copia no debe conectar a sus proyectos originales. El token EmailJS encontrado en el código se retiró de esta distribución; no se alteró ni revocó en el servicio del equipo. Los logs con RUT, nombres o respuestas del proveedor se retiraron.

[GitHub Actions](https://github.com/MarianelaP9/RegistroCapacitaciones-Portfolio/actions) comprueba análisis, pruebas, compilación Android/web, permisos y ausencia de secretos, sin despliegues. Se aprobaron 15 pruebas Flutter, 14 pruebas HTTP de integración y 11 recorridos web por rol. La ejecución del APK superó 18 comprobaciones Android, incluido acceso por roles, desconexión y recuperación. El detalle y las limitaciones por plataforma están en [VERIFICACION](docs/VERIFICACION.md).

## Trabajo colaborativo

Marianela Pareja participó en autenticación y controles de acceso, fichas y validaciones de empleados, capacitaciones, derivaciones y perfil RRHH, según los commits listados en [CREDITS.md](CREDITS.md). El sistema es trabajo del equipo completo y no se presenta como desarrollo individual.
