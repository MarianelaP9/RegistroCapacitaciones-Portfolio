import 'package:flutter_test/flutter_test.dart';
import 'package:proyecto_flutter/core/utils/text_utils.dart';
import 'package:proyecto_flutter/core/utils/date_input_formatter.dart';
import 'package:proyecto_flutter/app/demo/demo_runtime.dart';

void main(){
  test('Búsqueda original normaliza tildes y mayúsculas',(){expect(TextUtils.quitarTildes('ÁÉÍÓÚ Ñandú'),'aeiou nandu');});
  test('Fecha original conserva formato día mes año',(){final r=DateInputFormatter().formatEditUpdate(TextEditingValue.empty,const TextEditingValue(text:'07122026'));expect(r.text,'07/12/2026');});
  test('Fecha con día fuera del límite conserva el valor previo',(){const old=TextEditingValue(text:'3');expect(DateInputFormatter().formatEditUpdate(old,const TextEditingValue(text:'39')),old);});
  test('La configuración no contiene un proyecto cloud',(){expect(DemoRuntime.projectId,startsWith('demo-'));expect(DemoRuntime.baseUrl,startsWith('http://127.0.0.1:'));DemoRuntime.assertLocal();});
}
