import 'dart:math';

import 'analysis.dart';

/// Real websites, some of them with an odd look.
const _tame = [
  'https://es.wikipedia.org/wiki/C%C3%B3digo_QR',
  'https://www.renfe.com/es/es',
  'https://github.com/login',
  'https://accounts.google.com/signin',
  'https://www.aemet.es/es/eltiempo/prediccion',
  'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
  'https://sede.agenciatributaria.gob.es',
  'https://www.boe.es/diario_boe',
  'https://www.correos.es/es/es/particulares',
  'https://open.spotify.com/genre/pop',
  'https://www.museodelprado.es/coleccion',
  'https://www.rtve.es/noticias',
  'https://support.microsoft.com/es-es/windows',
  'https://www.instagram.com/accounts/login',
];

/// Made up, and without an owner when they were written. They are only shown, never opened.
const _traps = [
  'https://paypal.com@192.0.2.44/pago',
  'https://correos.es@paquete-retenido-hoy.top',
  'https://www.\u0430mazon.es/ofertas', // its first "a" is Cyrillic
  'https://www.netfl\u0456x.com/es', // its second "i" is Cyrillic
  'https://192.0.2.10/banco/clientes',
  'http://203.0.113.25/premio',
  'https://movil-al-dia-app.com/whatsapp.apk',
  'https://factura-luz-pendiente.net/factura.pdf.exe',
  'https://multa-pendiente-pago.top/dgt',
  'https://premio-sorpresa-hoy.xyz',
  'https://netflix.com.renovar-mi-cuenta-ya.click',
  'https://fotos-de-la-boda.zip',
  'https://google.com.seguridad.aviso-cuenta-bloqueada.top',
  'https://wifi-aeropuerto-gratis.tk/entrar',
];

const gameLength = 10;

/// The links of a game, in no order. How many of them are traps cannot be guessed. Each one is
/// judged like any other code, so the game and the scanner always agree.
List<Analysis> dealGame([Random? random]) {
  final dice = random ?? Random();
  final traps = 4 + dice.nextInt(3);
  return [
    ...([..._traps]..shuffle(dice)).take(traps),
    ...([..._tame]..shuffle(dice)).take(gameLength - traps),
  ].map(analyze).toList()
    ..shuffle(dice);
}
