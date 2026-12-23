import 'package:flutter/material.dart';

enum QRContentType { url, wifi, email, phone, sms, geo, vcard, text }

class QRTypeDetector {
  static QRContentType detect(String value) {
    final v = value.trim();
    // Muchos QR llevan la URL en mayúsculas porque ocupan menos
    final lower = v.toLowerCase();
    if (lower.startsWith('http://') || lower.startsWith('https://') || lower.startsWith('www.')) {
      return QRContentType.url;
    }
    if (v.toUpperCase().startsWith('WIFI:')) return QRContentType.wifi;
    if (v.startsWith('mailto:')) return QRContentType.email;
    if (v.startsWith('tel:')) return QRContentType.phone;
    if (v.startsWith('sms:') || v.startsWith('smsto:')) return QRContentType.sms;
    if (v.startsWith('geo:')) return QRContentType.geo;
    if (v.toUpperCase().startsWith('BEGIN:VCARD') || v.toUpperCase().startsWith('MECARD:')) {
      return QRContentType.vcard;
    }
    return QRContentType.text;
  }

  static IconData iconFor(QRContentType type) {
    switch (type) {
      case QRContentType.url:   return Icons.link_rounded;
      case QRContentType.wifi:  return Icons.wifi_rounded;
      case QRContentType.email: return Icons.email_rounded;
      case QRContentType.phone: return Icons.phone_rounded;
      case QRContentType.sms:   return Icons.sms_rounded;
      case QRContentType.geo:   return Icons.location_on_rounded;
      case QRContentType.vcard: return Icons.contact_page_rounded;
      case QRContentType.text:  return Icons.text_fields_rounded;
    }
  }

  static String labelFor(QRContentType type) {
    switch (type) {
      case QRContentType.url:   return 'URL';
      case QRContentType.wifi:  return 'Wi-Fi';
      case QRContentType.email: return 'Email';
      case QRContentType.phone: return 'Teléfono';
      case QRContentType.sms:   return 'SMS';
      case QRContentType.geo:   return 'Ubicación';
      case QRContentType.vcard: return 'Contacto';
      case QRContentType.text:  return 'Texto';
    }
  }

  static bool isOpenable(QRContentType type) {
    return type == QRContentType.url ||
        type == QRContentType.email ||
        type == QRContentType.phone ||
        type == QRContentType.sms ||
        type == QRContentType.geo;
  }
}
