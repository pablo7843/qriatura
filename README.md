<div align="center">
<a href="https://pcliment.is-a.dev/"><img src=".github/banner.svg" alt="QR Shield: un movil escanea un QR y el veredicto alterna seguro, sospechoso, peligroso" width="100%"></a>
</div>

<div align="center">

# 🛡️ QR Shield

### `> THREAT_DETECTION_MODULE_ACTIVE`

[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev/)
[![Supabase](https://img.shields.io/badge/Supabase-3ECF8E?style=for-the-badge&logo=supabase&logoColor=white)](https://supabase.com/)
[![Android](https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)](https://developer.android.com/)
[![iOS](https://img.shields.io/badge/iOS-000000?style=for-the-badge&logo=apple&logoColor=white)](https://developer.apple.com/)

**Escáner de códigos QR centrado en seguridad. Analiza las URLs de los QR y clasifica cada código como seguro, sospechoso o peligroso, combinando heurísticas locales con una verificación en la nube.**

[🐛 Reportar Bug](https://github.com/pablo7843/qr_shield/issues) · [💡 Solicitar Feature](https://github.com/pablo7843/qr_shield/issues)

</div>

---

## 📋 Tabla de Contenidos

- [Descripción](#-descripción)
- [Características](#-características)
- [Sistema de Análisis](#-sistema-de-análisis-de-seguridad)
- [Stack Tecnológico](#-stack-tecnológico)
- [Instalación](#-instalación)
- [Estructura del Proyecto](#-estructura-del-proyecto)
- [Roadmap](#-roadmap)
- [Autor](#-autor)

---

## 📖 Descripción

QR Shield es una aplicación móvil (Android e iOS) hecha con Flutter que protege frente a códigos QR maliciosos. Escanea el código con la cámara, detecta el tipo de contenido (URL, Wi-Fi, email, teléfono, vCard…) y, cuando es una URL, la analiza para detectar indicios de **phishing** y **URLs fraudulentas**.

El análisis es **local primero** (heurísticas en el dispositivo) y, para las URLs que no se descartan en local, se consulta una **Edge Function de Supabase** que verifica el dominio contra el feed de amenazas de URLhaus. Los usuarios registrados tienen además un **historial de escaneos** persistente en Supabase.

---

## ✨ Características

- **Escáner en tiempo real** con `mobile_scanner`.
- **Detección de tipo de QR** — URL, Wi-Fi, email, teléfono, SMS, geolocalización, vCard y texto.
- **Análisis de URL en dos capas** — heurística local + verificación en la nube (Supabase Edge Function → URLhaus).
- **Clasificación de riesgo** 🟢 Seguro · 🟡 Sospechoso · 🔴 Peligroso.
- **Historial de escaneos** persistente por usuario (Supabase), con pantalla de detalle.
- **Autenticación** con Supabase (registro e inicio de sesión).
- **Herramientas extra** — generador de hash, generador de QR, codificador de texto e inspector de URL.
- **Bilingüe ES / EN** mediante `flutter_localizations` (`app_es.arb` / `app_en.arb`).
- **Perfil y ajustes** del usuario.
- **Apertura segura de contenido** — abre URLs, email, teléfono, etc. solo tras la clasificación.

---

## 🔍 Sistema de Análisis de Seguridad

El análisis vive en `lib/service/url_analysis_service.dart` (`UrlAnalysisService`). Para cada URL calcula señales y deriva el nivel de riesgo:

| Señal | Qué detecta |
|-------|-------------|
| **Extensión peligrosa** | `.exe`, `.msi`, `.apk`, `.bat`, `.scr`, `.cmd`, `.vbs`, `.ps1` → 🔴 |
| **IP en vez de dominio** | Host numérico → 🔴 |
| **Homóglifos** | Caracteres no ASCII en el host (dominios falsos) → 🔴 |
| **TLD de riesgo** | `.xyz`, `.top`, `.tk`, `.zip`… → 🔴 |
| **Acortadores** | `bit.ly`, `t.co`, `tinyurl`, `grabify.link`… → 🟡 |
| **Sin HTTPS** | Conexión sin cifrar → 🟡 |
| **Palabras de phishing** | `login`, `verify`, `account`, `password`, `wallet`… → 🟡 |
| **Subdominios excesivos / URL larga** | Patrones típicos de ofuscación → 🟡 |
| **Dominios de confianza** | Lista blanca (Google, Microsoft, PayPal…) que relaja el veredicto |

Si en local no sale 🔴, la app llama a la Edge Function `check-qr`, que bloquea ejecutables sospechosos, cachea resultados en la tabla `url_scans` y consulta **URLhaus** (por URL exacta y por dominio). Si la nube no responde, se conserva el veredicto local (modo offline).

---

## 🛠️ Stack Tecnológico

| Capa | Tecnología |
|------|-----------|
| **Framework** | Flutter · Dart SDK `^3.10` |
| **Escáner** | `mobile_scanner` |
| **Navegación** | `go_router` |
| **Estado** | `provider` |
| **Backend** | Supabase (`supabase_flutter`) — Auth, base de datos y Edge Functions |
| **Verificación de amenazas** | Edge Function (Deno) → [URLhaus](https://urlhaus.abuse.ch/) |
| **Persistencia local** | `shared_preferences` |
| **Otros** | `qr_flutter`, `image_picker`, `url_launcher`, `crypto`, `intl`, `google_fonts`, `country_flags` |
| **i18n** | `flutter_localizations` + archivos `.arb` (ES / EN) |

---

## 🚀 Instalación

### Prerrequisitos
- Flutter SDK (3.10 o superior)
- Un proyecto de Supabase (URL + clave `anon`)

### Pasos

```bash
# 1. Clonar el repositorio
git clone https://github.com/pablo7843/qr_shield.git
cd qr_shield

# 2. Instalar dependencias
flutter pub get

# 3. Configurar Supabase
#    La URL y la clave anon se inicializan en lib/main.dart.
#    Crea las tablas scan_history y url_scans, y despliega la Edge Function check-qr.
#    URLhaus exige una clave gratuita: https://auth.abuse.ch
supabase secrets set URLHAUS_AUTH_KEY=tu_clave
supabase functions deploy check-qr

# 4. Ejecutar
flutter run

# Tests
flutter test
```

> La clave `anon` de Supabase es pública por diseño; la seguridad de los datos depende de las políticas **RLS** del proyecto. Revisa que RLS esté activo en las tablas antes de publicar.

---

## 📂 Estructura del Proyecto

```
qr_shield/
├── android/ · ios/            # Configuración nativa
├── assets/                    # Recursos gráficos
├── l10n.yaml                  # Configuración de i18n
├── lib/
│   ├── main.dart              # Punto de entrada + init de Supabase
│   ├── app/                   # App + GoRouter (app_router.dart)
│   ├── features/
│   │   ├── auth/              # login / registro
│   │   ├── scanner/           # scan_screen.dart
│   │   ├── shield/            # result_screen.dart + lógica de riesgo
│   │   ├── history/           # historial + detalle
│   │   ├── home/ · profile/ · settings/
│   │   └── tools/             # hash, QR, codificador, inspector de URL
│   ├── l10n/                  # app_es.arb / app_en.arb
│   ├── models/ · providers/
│   ├── service/
│   │   ├── url_analysis_service.dart   # motor de análisis de URL
│   │   └── history_service.dart        # historial (tabla scan_history)
│   ├── styles/ · utils/
│       ├── qr_type_detector.dart
│       └── risk_calculator.dart
├── supabase/
│   └── functions/check-qr/    # Edge Function (Deno) → URLhaus
└── pubspec.yaml
```

---

## 📡 Roadmap

- [x] Escaneo QR con cámara
- [x] Detección de tipo de contenido
- [x] Análisis heurístico local + verificación en la nube
- [x] Clasificación de riesgo 🟢🟡🔴
- [x] Historial con Supabase
- [x] Herramientas (hash, QR, codificador, inspector de URL)
- [ ] Expansión de URLs acortadas
- [ ] Listas negras offline
- [ ] Exportar informes de escaneo
- [ ] Versión web (Flutter Web)

---

## 👤 Autor

**Pablo Climent**

[![Portfolio](https://img.shields.io/badge/Portfolio-0d1117?style=flat-square&logo=vercel&logoColor=00ff41)](https://pcliment.is-a.dev/)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-0077B5?style=flat-square&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/pabloclimentsanfelix)
[![GitHub](https://img.shields.io/badge/GitHub-181717?style=flat-square&logo=github&logoColor=white)](https://github.com/pablo7843)

---

<div align="center">

`QR_SHIELD_SYSTEM: ACTIVE` · `THREAT_DETECTION: ENABLED` · `PHISHING_PROTECTION: ON`

</div>
