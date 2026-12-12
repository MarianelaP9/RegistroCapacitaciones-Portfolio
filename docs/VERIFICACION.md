# Verificación de la edición independiente

Referencia original: `e3b678da9c10731af20dc20104cfe9d17bbbb51a`, rama main del 22 de junio de 2026, 09:30 UTC. Los 284 archivos originales conservan sus SHA-256, el mismo HEAD y estado Git limpio. La evidencia completa permanece en el informe privado.

## Código y compilación

Código de aplicación comprobado: `eb2e6a89a5602a9dac7ac5804e6ca34ae4fad74c`. [Compilación y servicios](https://github.com/MarianelaP9/RegistroCapacitaciones-Portfolio/actions/runs/48910117219).

| Comprobación | Resultado y alcance |
| --- | --- |
| Flutter analyze | Aprobado, sin errores ni warnings; avisos informativos históricos no fatales |
| Flutter test | 15 aprobadas: validación de acceso, utilidades, configuración por plataforma y preservación visual |
| APK debug | Compilado con Flutter 3.44.2 / Dart 3.12.2, Java 21; host demo Android `10.0.2.2` |
| Web | Compilación aprobada; 11 recorridos reales de tres roles aprobados en Edge |
| Integración HTTP | 14 aprobadas sobre Auth/Firestore Emulator, Supabase Storage/PostgREST y Mailpit reales |
| Secretos | Gitleaks sin hallazgos; búsqueda adicional de valores originales y secretos locales en árbol público y APK sin coincidencias |
| Dependencias | npm del adaptador: 0 vulnerabilidades; consulta OSV de 136 paquetes Dart resueltos: 0 hallazgos en la revisión |
| Android: ejecución | Aprobada: 18 comprobaciones, con cuatro validaciones previas de credenciales, acceso de los tres roles, pantallas, formulario vacío y desconexión/recuperación |
| Windows | No ejecutado: Visual Studio Build Tools incompleto; no se afirma compatibilidad integral |
| iOS/macOS | Opciones demo conservadas y verificadas por tests; no compilados ni ejecutados en este equipo Windows |
| Linux | Permanece sin configuración Firebase compatible, como en el original |

[Ejecución Android aprobada](https://github.com/MarianelaP9/RegistroCapacitaciones-Portfolio/actions/runs/48911204512): usa exactamente el APK compilado en el run anterior. Los jobs de compilación y servicios aparecen omitidos en este segundo run porque ya habían aprobado; no se reconstruyó el APK. El fallo Android del primer run correspondía a campos fuera de pantalla/escritura incompleta del comprobador ADB; se corrigió el comprobador sin cambiar el formulario ni la aplicación.

El código de la aplicación no cambió después de esta compilación; los ajustes posteriores pertenecen al comprobador Android, a CI y a documentación. CI admite `workflow_dispatch` con `apk_run_id` para repetir solo la prueba móvil sobre un APK existente, evitando reconstrucciones innecesarias. Un push normal mantiene todas las comprobaciones.

## Alcance funcional

La integración comprueba las tres cuentas, contraseñas incorrectas, bloqueo de administrador, acceso anónimo denegado, límites de roles, altas/lecturas/cambios/bajas de fichas y capacitaciones, auditoría inmutable, aprovisionamiento sin cambiar la sesión administradora, PDF privado con firma y rechazo de firmas alteradas, subida/borrado por rol y correo capturado solo para dominios `.test`.

Los recorridos web verifican inicio y navegación en empleados, capacitaciones y perfil de RRHH; derivaciones, historial y perfil de psicología; trabajadores y auditoría de administración. Las capturas corresponden a datos ficticios reales del entorno local. La interfaz web también verificó campos obligatorios de empleados, rechazo de RUT ficticio duplicado, botón de capacitación vacío deshabilitado, creación y rechazo de título duplicado y apertura de un caso psicológico ficticio, con cambio a En Proceso y reversión a Pendiente desde la interfaz. Las pruebas HTTP no equivalen a comprobar cada interacción del selector nativo de archivos. El visor `flutter_pdfview` y operaciones `dart:io` eran móviles; no se sustituyeron para prometer compatibilidad total con web/Windows.

## Preservación visual

Referencia renderizada con los widgets de acceso originales, sin inicializar ni consultar sus servicios. Dos tamaños: 390×844 y 1440×1000. La comparación exacta con el único cambio declarado de dominio del correo coincide; frente a la referencia original cambian 525 píxeles en cada tamaño, exclusivamente en ese sufijo. Esto demuestra la conservación del acceso y se complementa con la revisión de código y capturas de otras pantallas; no afirma una comparación visual exhaustiva del sistema original en funcionamiento.

## Entorno local

Flutter doctor detectó herramientas Android de línea de comandos ausentes y Visual Studio incompleto. El intento local de build/AVD se detuvo por falta de espacio, sin modificar SDK, otros repositorios ni servidores del equipo. Se retiraron únicamente intermedios y cachés creados por esta tarea y documentados privadamente. La compilación y ejecución Android se comprobaron en runners estándar de GitHub, sin despliegues ni servicios contratados.

El proyecto original incluía una prueba de contador de plantilla ajena a la app; se conservó privadamente y se reemplazó por pruebas de la pantalla y utilidades reales. Ninguna prueba necesita datos personales ni credenciales originales. Los resultados representan las versiones y escenarios revisados, no una garantía de ausencia de vulnerabilidades futuras.
