import 'package:flutter_test/flutter_test.dart';
import 'package:qr_shield/features/shield/domain/risk_level.dart';
import 'package:qr_shield/service/url_analysis_service.dart';
import 'package:qr_shield/utils/qr_type_detector.dart';

void main() {
  const cases = {
    RiskLevel.safe: [
      'https://github.com/pablo7843',
      'https://accounts.google.com/login',
      'https://ejemplo.com',
    ],
    RiskLevel.warning: [
      'http://ejemplo.com',
      'https://bit.ly/abc',
      'https://ejemplo.com/verify',
      'https://a.b.c.ejemplo.com',
      // Termina en google.com, pero no es de Google
      'https://evilgoogle.com/login',
      'https://google.com.ejemplo.com/login',
    ],
    RiskLevel.dangerous: [
      'https://192.168.1.10/panel',
      'https://ejemplo.com/factura.apk',
      'https://ejemplo.com/factura.APK?x=1',
      'https://premio.xyz',
      'HTTPS://PREMIO.XYZ',
      'www.premio.xyz',
      // Las dos "o" son cirílicas
      'https://g\u043e\u043egle.com',
      'https://xn--ggle-55da.com',
    ],
  };

  cases.forEach((expected, urls) {
    for (final url in urls) {
      test('$url → ${expected.name}', () {
        expect(UrlAnalysisService.getRiskLevel(url), expected);
      });
    }
  });

  test('detecta el tipo de contenido sin importar las mayúsculas', () {
    expect(QRTypeDetector.detect('HTTPS://PREMIO.XYZ'), QRContentType.url);
    expect(QRTypeDetector.detect('www.ejemplo.com'), QRContentType.url);
    expect(QRTypeDetector.detect('WIFI:S:casa;T:WPA;P:x;;'), QRContentType.wifi);
    expect(QRTypeDetector.detect('hola'), QRContentType.text);
  });
}
