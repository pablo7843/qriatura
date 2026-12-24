import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:qriatura/core/blocklist.dart';
import 'package:qriatura/core/history.dart';
import 'package:qriatura/core/settings.dart';
import 'package:qriatura/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// With --dart-define=SHOTS=folder it also saves a picture of each screen.
const _shots = String.fromEnvironment('SHOTS');

class FakeCamera extends MobileScannerPlatform {
  final codes = StreamController<BarcodeCapture?>.broadcast();
  bool isOn = false;
  bool isAllowed = true;

  @override
  Stream<BarcodeCapture?> get barcodesStream => codes.stream;
  @override
  Stream<TorchState> get torchStateStream => const Stream.empty();
  @override
  Stream<double> get zoomScaleStateStream => const Stream.empty();

  @override
  Future<MobileScannerViewAttributes> start(StartOptions startOptions) async {
    if (!isAllowed) throw const MobileScannerException(errorCode: MobileScannerErrorCode.permissionDenied);
    isOn = true;
    return const MobileScannerViewAttributes(
      cameraDirection: CameraFacing.back,
      currentTorchMode: TorchState.off,
      size: Size(720, 1280),
    );
  }

  @override
  Future<void> stop() async => isOn = false;
  @override
  Future<void> updateScanWindow(Rect? window) async {}
  @override
  Future<void> dispose() async => isOn = false;

  @override
  Future<BarcodeCapture?> analyzeImage(String path, {List<BarcodeFormat> formats = const []}) async =>
      path.contains('empty') ? null : const BarcodeCapture(barcodes: [Barcode(rawValue: 'https://192.0.2.1/x')]);

  @override
  Widget buildCameraView() => ColoredBox(
        color: const Color(0xFF7A5C43),
        child: Center(
          child: Container(
            color: const Color(0xFFF6F1E7),
            padding: const EdgeInsets.all(36),
            child: QrImageView(data: 'https://ayto-valencia.es/turismo', size: 280, padding: EdgeInsets.zero),
          ),
        ),
      );
}

void main() {
  late FakeCamera camera;
  late Directory folder;
  late SharedPreferences prefs;
  final opened = <String>[];

  /// What the Android side would answer.
  final phone = <String, Object?>{};
  final asked = <MethodCall>[];

  setUp(() async {
    folder = Directory.systemTemp.createTempSync('qr_shield');
    opened.clear();
    phone.clear();
    asked.clear();
    MobileScannerPlatform.instance = camera = FakeCamera();
    SharedPreferences.setMockInitialValues({'languageCode': 'es', 'themeMode': 1});
    prefs = await SharedPreferences.getInstance();
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/url_launcher'), (call) async {
      opened.add((call.arguments as Map)['url'] as String);
      return true;
    });
    messenger.setMockMethodCallHandler(const MethodChannel('qriatura/phone'), (call) async {
      asked.add(call);
      return phone.remove(call.method);
    });
    // The real fonts: the one of the tests is much wider and pushes things off the screen
    Future<ByteData> font(String path) async => ByteData.sublistView(File(path).readAsBytesSync());
    final material = '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
    await (FontLoader('Jersey 15')..addFont(font('assets/fonts/Jersey15.ttf'))).load();
    await (FontLoader('Bricolage Grotesque')..addFont(font('assets/fonts/BricolageGrotesque.ttf'))).load();
    await (FontLoader('MaterialIcons')..addFont(font('$material/MaterialIcons-Regular.otf'))).load();
    final roboto = FontLoader('Roboto');
    for (final weight in ['Regular', 'Medium', 'Bold']) {
      roboto.addFont(font('$material/Roboto-$weight.ttf'));
    }
    await roboto.load();
  });
  tearDown(() => folder.deleteSync(recursive: true));

  Future<void> start(WidgetTester tester, {List<Scan> scans = const [], bool hasList = true}) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(780, 1688);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final list = ['correos-paquete.shop', for (var i = 0; i < 16000; i++) 'site$i.test'].join('\n');
    final blocklist = Blocklist(
      () async => folder,
      download: (_) async => hasList ? list : throw const SocketException('offline'),
    );
    await tester.runAsync(blocklist.load);
    final history = History(prefs);
    for (final scan in scans.reversed) {
      history.add(scan);
    }
    await tester.pumpWidget(App(Settings(prefs), history, blocklist));
    await tester.pumpAndSettle();
  }

  Future<void> shot(WidgetTester tester, String name) async {
    if (_shots.isEmpty) return;
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('$_shots/$name.png'));
  }

  Future<void> check(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text('Escribir enlace'));
    await tester.tap(find.text('Escribir enlace'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), text);
    await tester.tap(find.text('Comprobar'));
    await tester.pumpAndSettle();
  }

  testWidgets('a dangerous link asks before opening, and is saved', (tester) async {
    await start(tester);
    await shot(tester, 'escanear');
    await check(tester, 'correos-paquete.shop/login');
    expect(find.text('¡Muerde!'), findsOneWidget);
    expect(find.text('Está en la lista de webs peligrosas'), findsOneWidget);
    await shot(tester, 'peligro');

    await tester.tap(find.text('Abrir de todos modos'));
    await tester.pumpAndSettle();
    await shot(tester, 'aviso');
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(opened, isEmpty);

    await tester.tap(find.text('Abrir de todos modos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abrir de todos modos').last);
    await tester.pumpAndSettle();
    expect(opened, ['https://correos-paquete.shop/login']);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Colección'));
    await tester.pumpAndSettle();
    expect(find.text('correos-paquete.shop'), findsOneWidget);
  });

  testWidgets('the camera reads once and rests during the result', (tester) async {
    await start(tester);
    expect(camera.isOn, true);
    const code = BarcodeCapture(barcodes: [Barcode(rawValue: 'https://ayto-valencia.es')]);
    camera.codes
      ..add(code)
      ..add(code);
    await tester.pumpAndSettle();
    expect(find.text('Parece mansa'), findsOneWidget);
    expect(camera.isOn, false);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Dame un QR'), findsOneWidget);
    expect(camera.isOn, true);

    await tester.tap(find.text('Crear'));
    await tester.pumpAndSettle();
    expect(camera.isOn, false);
  });

  testWidgets('without permission it explains what to do, and tries again on return', (tester) async {
    camera.isAllowed = false;
    await start(tester);
    expect(find.text('Sin permiso para usar la cámara'), findsOneWidget);
    await shot(tester, 'sin_permiso');
    camera.isAllowed = true;
    for (final state in ['inactive', 'hidden', 'paused', 'hidden', 'inactive', 'resumed']) {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.values.byName(state));
    }
    await tester.pumpAndSettle();
    expect(camera.isOn, true);
    expect(find.text('Sin permiso para usar la cámara'), findsNothing);
  });

  testWidgets('a good link opens straight away', (tester) async {
    await start(tester);
    await check(tester, 'ayto-valencia.es/turismo');
    await tester.tap(find.textContaining('comprobaciones superadas'));
    await shot(tester, 'seguro');
    await tester.tap(find.text('Abrir enlace'));
    expect(opened, ['https://ayto-valencia.es/turismo']);
  });

  testWidgets('without the list it says so', (tester) async {
    await start(tester, hasList: false);
    await check(tester, 'http://bit.ly/oferta');
    expect(find.text('Algo esconde'), findsOneWidget);
    expect(find.textContaining('No se ha podido mirar la lista'), findsOneWidget);
    await shot(tester, 'cuidado');
  });

  testWidgets('history filters, deletes and undoes', (tester) async {
    final date = DateTime(2026, 12, 24, 12, 30);
    await start(tester, scans: [
      Scan('https://ayto-valencia.es/turismo', date),
      Scan('https://correos-paquete.shop/login', date, listed: true),
      Scan('WIFI:T:WPA;S:Bar La Plaza;P:cafeconleche;;', date),
      Scan('http://bit.ly/oferta', date),
      Scan('Mesa 12', date),
      Scan('tel:+34600000000', date),
    ]);
    await tester.tap(find.text('Colección'));
    await tester.pumpAndSettle();
    await shot(tester, 'historial');
    await tester.ensureVisible(find.text('Mesa 12'));
    await tester.tap(find.text('Mesa 12'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Borrar'));
    await tester.pumpAndSettle();
    expect(find.text('Mesa 12'), findsNothing);
    await tester.tap(find.text('Deshacer'));
    await tester.pumpAndSettle();
    expect(find.text('Mesa 12'), findsOneWidget);
    expect(History(prefs).scans[4].content, 'Mesa 12');

    await tester.tap(find.text('Muerden 1'));
    await tester.pumpAndSettle();
    expect(find.text('correos-paquete.shop'), findsOneWidget);
    expect(find.text('Mesa 12'), findsNothing);
    await tester.tap(find.text('Muerden 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bar La Plaza'));
    await tester.pumpAndSettle();
    expect(find.text('cafeconleche'), findsOneWidget);
    await shot(tester, 'wifi');
  });

  testWidgets('creates codes, in the dark and in English', (tester) async {
    await start(tester);
    await tester.tap(find.byTooltip('Ajustes'));
    await tester.pumpAndSettle();
    await shot(tester, 'ajustes');
    await tester.tap(find.text('Oscuro'));
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    await shot(tester, 'ajustes_oscuro');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await shot(tester, 'escanear_oscuro');
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
    await shot(tester, 'crear_vacio');
    final share = find.widgetWithText(FilledButton, 'Share');
    expect(tester.widget<FilledButton>(share).enabled, false);
    await tester.enterText(find.byType(TextField), 'https://pcliment.is-a.dev');
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(share).enabled, true);
    await shot(tester, 'crear');
    await tester.enterText(find.byType(TextField), 'a' * 3000);
    await tester.pumpAndSettle();
    expect(find.text('It is too long for a QR code'), findsOneWidget);
  });

  Future<void> arrive(WidgetTester tester) async {
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      'qriatura/phone',
      const StandardMethodCodec().encodeMethodCall(const MethodCall('arrived')),
      (_) {},
    );
    await tester.pumpAndSettle();
  }

  testWidgets('opened by sharing a message, it goes straight to the worst link', (tester) async {
    phone['takeShared'] = {'text': 'Mira https://ayto-valencia.es y correos-paquete.shop/pago', 'image': null};
    await start(tester);
    expect(find.text('¡Muerde!'), findsOneWidget);
    expect(find.text('https://correos-paquete.shop/pago'), findsOneWidget);
    expect(camera.isOn, false);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(camera.isOn, true);
    expect(History(prefs).scans.length, 1);
  });

  testWidgets('shared while open, whatever was on screen makes way', (tester) async {
    await start(tester);
    await check(tester, 'ayto-valencia.es');
    phone['takeShared'] = {'text': null, 'image': 'photo'};
    await arrive(tester);
    expect(find.text('https://192.0.2.1/x'), findsOneWidget);
    expect(camera.isOn, false);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Dame un QR'), findsOneWidget);

    await tester.tap(find.text('Crear'));
    await tester.pumpAndSettle();
    phone['takeShared'] = {'text': null, 'image': 'empty'};
    await arrive(tester);
    expect(find.text('No hay ningún QR en esa foto'), findsOneWidget);
    expect(camera.isOn, true);

    // The button in the quick settings, from another tab
    await tester.tap(find.text('Jugar'));
    await tester.pumpAndSettle();
    await arrive(tester);
    expect(find.text('Dame un QR'), findsOneWidget);
    expect(camera.isOn, true);
  });

  testWidgets('connects to a network, or helps to do it by hand', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
      return null;
    });
    await start(tester);
    await check(tester, r'WIFI:T:WPA;S:Bar La Plaza;P:caf\;con;;');
    phone['connect'] = 'saved';
    await tester.tap(find.text('Conectarse'));
    await tester.pumpAndSettle();
    expect(asked.last.arguments, {'name': 'Bar La Plaza', 'password': 'caf;con', 'type': 'WPA', 'isHidden': false});
    expect(find.textContaining('Red guardada'), findsOneWidget);
    expect(copied, null);
    phone['connect'] = 'settings';
    await tester.tap(find.text('Conectarse'));
    await tester.pumpAndSettle();
    expect(copied, 'caf;con');
    expect(find.textContaining('Contraseña copiada'), findsOneWidget);
  });

  testWidgets('a shortened link can be followed, and says so when it cannot', (tester) async {
    await start(tester);
    await check(tester, 'https://bit.ly/oferta');
    await shot(tester, 'corto');
    // In the tests every website answers with an error
    await tester.tap(find.text('Ver a dónde lleva de verdad'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pumpAndSettle();
    expect(find.textContaining('bit.ly no dice a dónde lleva'), findsOneWidget);
  });

  testWidgets('plays a whole game and keeps the record', (tester) async {
    await start(tester);
    await tester.tap(find.text('Jugar'));
    await tester.pumpAndSettle();
    await shot(tester, 'juego');
    await tester.tap(find.text('Empezar'));
    await tester.pumpAndSettle();
    await shot(tester, 'juego_pregunta');
    var bitten = 0, isTameSeen = false;
    for (var i = 1; i <= 10; i++) {
      expect(find.text('$i de 10'), findsOneWidget);
      final link = tester.widget<Text>(find.textContaining('://')).data!;
      await tester.tap(find.text('Es mansa'));
      await tester.pumpAndSettle();
      expect(find.text(link), findsOneWidget); // the answer is about the same link
      if (find.text('¡Te ha mordido!').evaluate().isNotEmpty) {
        if (bitten++ == 0) await shot(tester, 'juego_mal');
      } else {
        expect(find.text('¡Bien visto!'), findsOneWidget);
        if (!isTameSeen) await shot(tester, 'juego_bien');
        isTameSeen = true;
      }
      await tester.tap(find.text(i == 10 ? 'Ver resultado' : 'Siguiente'));
      await tester.pumpAndSettle();
    }
    expect(bitten, inInclusiveRange(4, 6));
    expect(find.text('${10 - bitten} de 10'), findsOneWidget);
    expect(prefs.getInt('record'), 10 - bitten);
    await shot(tester, 'juego_fin');
    await tester.tap(find.text('Salir'));
    await tester.pumpAndSettle();
    expect(find.text('Tu récord: ${10 - bitten} de 10'), findsOneWidget);
  });

  testWidgets('creates a contact', (tester) async {
    await start(tester);
    await tester.tap(find.text('Crear'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Contacto'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Ana López');
    await tester.enterText(find.byType(TextField).at(1), '600 00 00 00');
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Compartir')).enabled, true);
    await shot(tester, 'crear_contacto');
    // Nothing is lost when changing the type
    await tester.tap(find.text('Correo'));
    await tester.pumpAndSettle();
    expect(find.text('Ana López'), findsNothing);
    await tester.tap(find.text('Contacto'));
    await tester.pumpAndSettle();
    expect(find.text('Ana López'), findsOneWidget);
  });

  for (final (name, size, scale) in [('small', const Size(640, 1136), 2.0), ('wide', const Size(1688, 780), 1.0)]) {
    testWidgets('fits in a $name screen', (tester) async {
      await start(tester);
      tester.view.physicalSize = size;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      await tester.pumpAndSettle();
      await shot(tester, 'cabe_$name');
      await check(tester, 'correos-paquete.shop/login');
      await shot(tester, 'cabe_${name}_2');
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      for (final icon in [Icons.grid_view_sharp, Icons.add_box_sharp, Icons.sports_esports_sharp, Icons.settings_sharp]) {
        await tester.tap(find.byIcon(icon).last);
        await tester.pumpAndSettle();
      }
    });
  }
}
