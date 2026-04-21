<div align="center">

# 🛡️ QR Shield

### `> THREAT_DETECTION_MODULE_ACTIVE`

[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev/)
[![Supabase](https://img.shields.io/badge/Supabase-3ECF8E?style=for-the-badge&logo=supabase&logoColor=white)](https://supabase.com/)
[![Android](https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)](https://developer.android.com/)
[![iOS](https://img.shields.io/badge/iOS-000000?style=for-the-badge&logo=apple&logoColor=white)](https://developer.apple.com/)
[![Status](https://img.shields.io/badge/Status-Live-00FF41?style=for-the-badge)]()

**Escáner de códigos QR seguro para prevenir phishing. Analiza URLs en tiempo real y determina si un código QR es seguro, sospechoso o peligroso.**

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

QR Shield es una aplicación móvil multiplataforma (Android e iOS) que protege a los usuarios frente a ataques basados en códigos QR. Escanea el código, extrae la URL embebida y la analiza mediante un sistema de heurísticas locales para detectar indicios de **phishing**, **ingeniería social** y **URLs fraudulentas**.

Los usuarios registrados pueden además activar un historial de escaneos persistente gestionado con Supabase.

---

## ✨ Características

- **Escaneo QR** — Lectura mediante cámara del dispositivo en tiempo real.
- **Análisis heurístico** — Detección local de indicadores de riesgo sin depender de APIs externas.
- **Puntuación de riesgo** — Sistema de scoring con resultado visual: 🟢 Seguro / 🟡 Sospechoso / 🔴 Peligroso.
- **Historial de escaneos** — Registro de scans para usuarios autenticados (Supabase).
- **Multiplataforma** — Funciona en Android e iOS desde una única base de código.
- **Dark / Light mode** — Interfaz adaptada a las preferencias del sistema.

---

## 🔍 Sistema de Análisis de Seguridad

El motor de análisis calcula una **puntuación de riesgo (0–100)** basada en los siguientes indicadores:

| Indicador de Riesgo | Nivel |
|---------------------|-------|
| URL > 120 caracteres | 🟡 Medio |
| Dominio con números sospechosos | 🟡 Medio |
| Uso de acortadores (bit.ly, tinyurl…) | 🟡 Medio |
| Palabras clave: "login", "secure", "verify"… | 🟡 / 🔴 Medio-Alto |
| Caracteres Unicode / homoglifs | 🔴 Alto |
| IP en lugar de dominio | 🔴 Alto |

**Resultado final según puntuación:**

```
0  ─────── 30 ──────── 60 ──────── 100
│  SEGURO  │ SOSPECHOSO │ PELIGROSO |
│    🟢    │     🟡    │     🔴    │
```

---

## 🛠️ Stack Tecnológico

| Módulo | Tecnología |
|--------|-----------|
| **Framework** | Flutter (Dart) |
| **Escaneo QR** | qr_code_scanner |
| **Backend / Auth** | Supabase |
| **Historial local** | SQLite |
| **UI** | Material 3 |
| **Plataformas** | Android · iOS |

---

## 🚀 Instalación

### Prerrequisitos

- Flutter SDK 3.x instalado ([instrucciones](https://docs.flutter.dev/get-started/install))
- Android Studio o Xcode configurado
- Cuenta en [Supabase](https://supabase.com) (para el historial)

### Pasos

```bash
# 1. Clonar el repositorio
git clone https://github.com/pablo7843/qr_shield.git
cd qr_shield

# 2. Instalar dependencias
flutter pub get

# 3. Configurar Supabase
# Edita lib/services/supabase_client.dart con tus credenciales:
# SUPABASE_URL y SUPABASE_ANON_KEY

# 4. Ejecutar la app
flutter run
```

---

## 📂 Estructura del Proyecto

```
qr_shield/
├── android/              # Configuración nativa Android
├── ios/                  # Configuración nativa iOS
├── assets/
│   └── images/           # Recursos gráficos
├── lib/
│   ├── main.dart         # Punto de entrada
│   ├── screens/          # Pantallas principales
│   │   ├── scanner_screen.dart
│   │   ├── result_screen.dart
│   │   └── history_screen.dart
│   ├── services/
│   │   ├── url_analyzer.dart   # Motor de análisis heurístico
│   │   └── supabase_client.dart
│   ├── models/           # Modelos de datos
│   └── widgets/          # Componentes reutilizables
├── test/                 # Tests unitarios
└── pubspec.yaml
```

---

## 📡 Roadmap

- [x] Escaneo QR con cámara
- [x] Análisis heurístico local
- [x] Sistema de puntuación de riesgo 🟢🟡🔴
- [x] Historial con Supabase
- [ ] Expansión de URLs acortadas
- [ ] Listas negras offline
- [ ] Exportar informes de escaneo
- [ ] Versión web (Flutter Web)

---

## 👤 Autor

**Pablo Climent**

[![Portfolio](https://img.shields.io/badge/Portfolio-0d1117?style=flat-square&logo=vercel&logoColor=00ff41)](https://portfolio-pablo-five.vercel.app/es/)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-0077B5?style=flat-square&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/pabloclimentsanfelix)
[![GitHub](https://img.shields.io/badge/GitHub-181717?style=flat-square&logo=github&logoColor=white)](https://github.com/pablo7843)

---

<div align="center">

`QR_SHIELD_SYSTEM: ACTIVE` · `THREAT_DETECTION: ENABLED` · `PHISHING_PROTECTION: ON`

</div>
