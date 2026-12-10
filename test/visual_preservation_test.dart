import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proyecto_flutter/features/auth/views/login_screen.dart';
import 'fixtures/original_login_reference.dart';

Future<void> fonts() async {
  var root=File(Platform.resolvedExecutable).parent;
  for(var i=0;i<10;i++){
    final directory=Directory('${root.path}/bin/cache/artifacts/material_fonts');
    if(directory.existsSync()){
      final available={for(final file in directory.listSync().whereType<File>()) file.uri.pathSegments.last.toLowerCase():file};
      File font(String name){
        final result=available[name.toLowerCase()];
        if(result==null)throw StateError('Required Flutter test font missing: $name; available: ${available.keys.join(",")}');
        return result;
      }
      final loader=FontLoader('Roboto');
      for(final name in ['roboto-regular.ttf','roboto-medium.ttf','roboto-bold.ttf']){
        final bytes=font(name).readAsBytesSync();
        loader.addFont(Future.value(ByteData.sublistView(bytes)));
      }
      await loader.load();
      final icons=FontLoader('MaterialIcons');
      icons.addFont(Future.value(ByteData.sublistView(font('materialicons-regular.otf').readAsBytesSync())));
      await icons.load();return;
    }
    root=root.parent;
  }
  throw StateError('Flutter SDK fonts not located; reference must use actual readable fonts.');
}
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(fonts);
  for(final size in [const Size(390,844),const Size(1440,1000)]){
    testWidgets('Only the declared demo-domain substitution changes login pixels at ${size.width.toInt()}px',(tester) async {
      tester.view.devicePixelRatio=1;
      tester.view.physicalSize=size;
      addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
      final images=<String,List<int>>{};
      for(final mode in ['original','expected','portfolio']){
        final key=GlobalKey();
        await tester.pumpWidget(RepaintBoundary(key:key,child:MaterialApp(debugShowCheckedModeBanner:false,home:mode=='portfolio'?const LoginScreen():ReferenceLoginScreen(neutralDomain:mode=='expected'))));
        await tester.pumpAndSettle();
        expect(tester.takeException(),isNull);
        final name=mode;
        final bytes=await tester.runAsync(() async {
          final boundary=key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image=await boundary.toImage(pixelRatio:1);
          final data=(await image.toByteData(format:ui.ImageByteFormat.png))!.buffer.asUint8List();
          final folder=Directory('.local/visual');await folder.create(recursive:true);
          await File('${folder.path}/$name-${size.width.toInt()}.png').writeAsBytes(data);
          return data;
        });
        images[name]=bytes!;
      }
      expect(images['portfolio'],orderedEquals(images['expected']!),reason:'Only the explicitly declared domain placeholder may change; layout and styling must remain identical.');
    });
  }
}
