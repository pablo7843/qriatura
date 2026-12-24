import 'dart:io';

import 'package:flutter/foundation.dart';

import 'analysis.dart';

/// Whether it is worth asking where [uri] leads. Grabify is not asked: it exists to tell whoever
/// made the link who has opened it.
bool canUnshorten(Uri uri) => shorteners.contains(uri.host) && uri.host != 'grabify.link';

/// Asks the shortener where [link] leads, or null if it does not say. Only shorteners are asked:
/// the website at the end is never visited.
Future<Uri?> unshorten(Uri link, {Future<String?> Function(Uri) ask = _ask}) async {
  var uri = link;
  try {
    // A shortened link may lead to another one
    for (var i = 0; i < 5 && canUnshorten(uri); i++) {
      final location = await ask(uri.replace(scheme: 'https'));
      if (location == null) return null;
      uri = uri.resolve(location);
      // Its warning for dangerous links, which carries the real address
      if (uri.host == 'bitly.com') uri = Uri.parse(uri.queryParameters['url'] ?? '');
    }
  } on Exception catch (e) {
    debugPrint('Unshorten: $e');
    return null;
  }
  // Still in the shortener: a page of its own, or a loop
  final isOut = uri.hasScheme && !shorteners.any((s) => uri.host == s || uri.host.endsWith('.$s'));
  return isOut || uri.host == 'grabify.link' ? uri : null;
}

Future<String?> _ask(Uri uri) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
  try {
    final request = await client.getUrl(uri);
    request.followRedirects = false;
    final response = await request.close().timeout(const Duration(seconds: 10));
    return response.isRedirect || response.statusCode == 308
        ? response.headers.value(HttpHeaders.locationHeader)
        : null;
  } finally {
    client.close(force: true);
  }
}
