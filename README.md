<div align="center">

**English** · [Español](README.es.md)

<a href="https://pcliment.is-a.dev/"><img src=".github/banner.gif" width="100%" alt="QRiatura. Four QR codes dissolve into pixels and four creatures appear: two tame ones, one with fangs and one that winks"></a>

**See if it bites before you open it.**

A QR code reader that shows you the creature behind each code:<br>
tame if there are no signs of danger, with fangs if it is a trap.<br>
No account, no ads and no server: everything is checked on your phone.

<a href="https://github.com/pablo7843/qriatura/releases/latest/download/QRiatura.apk"><img src=".github/download.png" width="260" alt="Download the APK for Android"></a>

[![Flutter](https://img.shields.io/badge/Flutter-17122B?style=flat-square&labelColor=02569B&logo=flutter&logoColor=white)](https://flutter.dev/)
![Android 7 or later](https://img.shields.io/badge/Android-7+_·_64_bits-17122B?style=flat-square&labelColor=45A049&logo=android&logoColor=white)
![English and Spanish](https://img.shields.io/badge/English_·_Español-7A4DFF?style=flat-square)
[![tests](https://github.com/pablo7843/qriatura/actions/workflows/tests.yml/badge.svg)](https://github.com/pablo7843/qriatura/actions/workflows/tests.yml)

</div>

<p align="center">
<img src=".github/img/escanear.png" width="16%" alt="Scanner: the camera is the creature's mouth">
<img src=".github/img/peligro.png" width="16%" alt="Dangerous link: it bites!">
<img src=".github/img/seguro.png" width="16%" alt="Link with no signs of danger: it looks tame">
<img src=".github/img/historial.png" width="16%" alt="Collection of creatures">
<img src=".github/img/crear.png" width="16%" alt="Creating a QR code, in dark mode">
<img src=".github/img/juego.png" width="16%" alt="Game: a trap link and the clue that gives it away">
</p>

## What it does

- **Scans** with the camera, reads a QR from a photo or checks a link you type.
- **Receives** what you share from another app: a message with links or a photo of a QR. If there are several links, it looks at the most dangerous one.
- **Uncovers** short links: it asks the shortener where they lead, without opening the final website.
- **Connects** the phone to the Wi-Fi network of a QR (Android 11 or later).
- **Teaches** you to spot traps with a game: “Does it bite?”.
- **Understands** links, Wi-Fi networks, emails, phone numbers, messages, locations, contacts and text.
- **Explains** every warning in plain words, not just with a color.
- **Slows you down**: a dangerous link does not open until you confirm it.
- **Collects** the creatures of what you scan. They are stored only on the phone, and you can filter and delete them.
- **Creates** QR codes for links, texts, Wi-Fi networks, contacts, emails, phone numbers and locations, and shares them.
- In English and Spanish, with light and dark themes.

## The creatures

They are drawn by code, cell by cell, on a 24 × 24 grid ([`creature.dart`](lib/core/creature.dart)). The content of the QR decides the body, ears, legs, spots and color, so the same code always gives the same creature. The verdict decides its temper. The eyes are the corners of a QR.

## How it decides

| Sign | Level |
|---|---|
| It is on the list of dangerous websites | 🔴 |
| It pretends to be another website (`https://banco.com@otra.com`) | 🔴 |
| Letters that imitate others (`pаypal.com` with a Cyrillic “а”) | 🔴 |
| A number instead of a name (`https://192.168.1.10`) | 🔴 |
| It downloads a program (`.apk`, `.exe`…) | 🔴 |
| An ending often used to deceive (`.top`, `.zip`…) | 🔴 |
| Unencrypted connection | 🟠 |
| Shortened link | 🟠 |
| Words typical of a scam (`login`, `verify`…) | 🟠 |
| Too many subdomains or a very long address | 🟠 |
| Wi-Fi network without a password | 🟠 |

The list gathers about 17,000 phishing and malware websites. It is downloaded every 12 hours at most and checked on the phone itself: **what you scan never leaves it**, unless you ask it to uncover a short link. Without a connection it uses the last list it downloaded, and if there is none yet, the app says so.

No signs of danger does not guarantee that a website can be trusted: the newest ones take time to reach the lists.

## How it is made

```
lib/
├── core/      analysis, creatures, website list, history, game and settings (no interface)
├── screens/   scan, result, collection, create, game and settings
├── ui/        theme, stepped corners and drawing of the creatures
└── l10n/      texts in English and Spanish
```

Sharing, Wi-Fi and the quick settings button use a little Kotlin ([`MainActivity.kt`](android/app/src/main/kotlin/com/pablo7843/qriatura/MainActivity.kt)), with no added packages.

```bash
flutter pub get
flutter run
flutter test
```

Made for Android. The iOS project is set up, but untested on an iPhone.

## Credits

- [malware-filter](https://gitlab.com/malware-filter) lists: [phishing](https://gitlab.com/malware-filter/phishing-filter) (CC BY-SA 4.0, with data from OpenPhish, IPThreat and PhishTank) and [malware](https://gitlab.com/malware-filter/urlhaus-filter) (CC0, with data from URLhaus).
- Fonts: [Jersey 15](https://github.com/scfried/soft-type-jersey) and [Bricolage Grotesque](https://github.com/ateliertriay/bricolage) (SIL OFL 1.1).

## Author

**Pablo Climent**

[![Portfolio](https://img.shields.io/badge/Portfolio-0d1117?style=flat-square&logo=vercel&logoColor=00ff41)](https://pcliment.is-a.dev/)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-0077B5?style=flat-square&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/pabloclimentsanfelix)
[![GitHub](https://img.shields.io/badge/GitHub-181717?style=flat-square&logo=github&logoColor=white)](https://github.com/pablo7843)
