<div align="center">

[English](README.md) · **Español**

<a href="https://pcliment.is-a.dev/es/"><img src=".github/banner.gif" width="100%" alt="QRiatura. Cuatro códigos QR se deshacen en píxeles y aparecen cuatro criaturas: dos mansas, una con colmillos y otra que guiña un ojo"></a>

**Mira si muerde antes de abrirlo.**

Un lector de códigos QR que te enseña la criatura que hay detrás de cada uno:<br>
mansa si no hay señales de peligro, con colmillos si es una trampa.<br>
Sin cuenta, sin anuncios y sin servidor: todo se comprueba en el móvil.

<a href="https://github.com/pablo7843/qriatura/releases/latest/download/QRiatura.apk"><img src=".github/download.png" width="260" alt="Descargar el APK para Android"></a>

[![Flutter](https://img.shields.io/badge/Flutter-17122B?style=flat-square&labelColor=02569B&logo=flutter&logoColor=white)](https://flutter.dev/)
![Android 7 o superior](https://img.shields.io/badge/Android-7+_·_64_bits-17122B?style=flat-square&labelColor=45A049&logo=android&logoColor=white)
![Español e inglés](https://img.shields.io/badge/Español_·_English-7A4DFF?style=flat-square)
[![tests](https://github.com/pablo7843/qriatura/actions/workflows/tests.yml/badge.svg)](https://github.com/pablo7843/qriatura/actions/workflows/tests.yml)

</div>

<p align="center">
<img src=".github/img/escanear.png" width="16%" alt="Escáner: la cámara es la boca de la criatura">
<img src=".github/img/peligro.png" width="16%" alt="Enlace peligroso: ¡muerde!">
<img src=".github/img/seguro.png" width="16%" alt="Enlace sin señales de peligro: parece mansa">
<img src=".github/img/historial.png" width="16%" alt="Colección de criaturas">
<img src=".github/img/crear.png" width="16%" alt="Crear un código QR, en modo oscuro">
<img src=".github/img/juego.png" width="16%" alt="Juego: un enlace trampa y la pista que lo delata">
</p>

## Qué hace

- **Escanea** con la cámara, lee un QR de una foto o comprueba un enlace que escribas.
- **Recibe** lo que compartas desde otra app: un mensaje con enlaces o la foto de un QR. Si hay varios enlaces, mira el más peligroso.
- **Destapa** los enlaces cortos: pregunta al acortador a dónde llevan, sin abrir la web del final.
- **Conecta** el móvil a la wifi de un QR (Android 11 o superior).
- **Enseña** a detectar trampas con un juego: «¿Muerde o no?».
- **Entiende** enlaces, redes wifi, correos, teléfonos, mensajes, ubicaciones, contactos y texto.
- **Explica** cada aviso con palabras normales, no solo con un color.
- **Frena**: un enlace peligroso no se abre sin confirmarlo antes.
- **Colecciona** las criaturas de lo que escaneas. Solo se guardan en el móvil y se pueden filtrar y borrar.
- **Crea** códigos QR de enlaces, textos, redes wifi, contactos, correos, teléfonos y ubicaciones, y los comparte.
- En español y en inglés, con tema claro y oscuro.

## Las criaturas

Se dibujan con código, celda a celda, en una rejilla de 24 × 24 ([`creature.dart`](lib/core/creature.dart)). El contenido del QR decide el cuerpo, las orejas, las patas, las manchas y el color, así que el mismo código siempre da la misma. El veredicto decide el carácter. Los ojos son las esquinas de un QR.

## Cómo decide

| Señal | Nivel |
|---|---|
| Está en la lista de webs peligrosas | 🔴 |
| Aparenta ser otra web (`https://banco.com@otra.com`) | 🔴 |
| Letras que imitan a otras (`pаypal.com` con una «а» cirílica) | 🔴 |
| Un número en vez de un nombre (`https://192.168.1.10`) | 🔴 |
| Descarga un programa (`.apk`, `.exe`…) | 🔴 |
| Terminación muy usada para engañar (`.top`, `.zip`…) | 🔴 |
| Conexión sin cifrar | 🟠 |
| Enlace acortado | 🟠 |
| Palabras típicas de un engaño (`login`, `verify`…) | 🟠 |
| Demasiados subdominios o dirección muy larga | 🟠 |
| Red wifi sin contraseña | 🟠 |

La lista reúne unas 17.000 webs de phishing y malware. Se descarga cada 12 horas como mucho, y se consulta en el propio móvil: **lo que escaneas no sale de él**, salvo que pidas destapar un enlace corto. Sin conexión se usa la última descargada, y si aún no hay ninguna, la app lo dice.

Que no haya señales de peligro no garantiza que una web sea de fiar: las más nuevas tardan en llegar a las listas.

## Cómo está hecha

```
lib/
├── core/      análisis, criaturas, lista de webs, historial, juego y ajustes (sin interfaz)
├── screens/   escanear, resultado, colección, crear, juego y ajustes
├── ui/        tema, esquinas en escalera y dibujo de las criaturas
└── l10n/      textos en español e inglés
```

Compartir, la wifi y el botón del panel rápido usan un poco de Kotlin ([`MainActivity.kt`](android/app/src/main/kotlin/com/pablo7843/qriatura/MainActivity.kt)), sin paquetes añadidos.

```bash
flutter pub get
flutter run
flutter test
```

Hecha para Android. El proyecto de iOS está configurado, pero sin probar en un iPhone.

## Créditos

- Listas de [malware-filter](https://gitlab.com/malware-filter): [phishing](https://gitlab.com/malware-filter/phishing-filter) (CC BY-SA 4.0, con datos de OpenPhish, IPThreat y PhishTank) y [malware](https://gitlab.com/malware-filter/urlhaus-filter) (CC0, con datos de URLhaus).
- Fuentes [Jersey 15](https://github.com/scfried/soft-type-jersey) y [Bricolage Grotesque](https://github.com/ateliertriay/bricolage) (SIL OFL 1.1).

## Autor

**Pablo Climent**

[![Portfolio](https://img.shields.io/badge/Portfolio-0d1117?style=flat-square&logo=vercel&logoColor=00ff41)](https://pcliment.is-a.dev/es/)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-0077B5?style=flat-square&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/pabloclimentsanfelix)
[![GitHub](https://img.shields.io/badge/GitHub-181717?style=flat-square&logo=github&logoColor=white)](https://github.com/pablo7843)
