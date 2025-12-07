import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../shield/presentation/result_screen.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final MobileScannerController controller = MobileScannerController();
  bool scanned = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Escanear"),
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: controller,
            onDetect: (capture) {
              if (scanned) return;
              scanned = true;

              final value = capture.barcodes.first.rawValue ?? "";

              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => ResultScreen(
                    result: value,
                    isSafe: _isSafe(value),
                  ),
                ),
              );
            },
          ),

          // Overlay
          Container(
            color: Colors.black.withOpacity(0.45),
          ),

          // Marco del escáner
          Center(
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white,
                  width: 3,
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  // ============================
  //   LÓGICA REAL DE SEGURIDAD
  // ============================

  bool _isSafe(String value) {
    final uri = Uri.tryParse(value);

    // 1. No es URL válida → peligroso
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
      return false;
    }

    final host = uri.host.toLowerCase();

    // 2. Lista de dominios realmente seguros (solo aceptamos estos)
    const safeDomains = [
      "google.com",
      "flutter.dev",
      "example.com",
      "animeav1.com",
    ];

    final isTrusted = safeDomains.any((d) => host.endsWith(d));
    if (!isTrusted) return false; // cualquier otro dominio = peligroso

    // 3. Patrones típicos de phishing
    const badPatterns = [
      "login",
      "verify",
      "secure",
      "update",
      "confirm",
      "gift",
      "free",
      "bonus",
      "win",
    ];

    if (badPatterns.any((p) => value.toLowerCase().contains(p))) {
      return false;
    }

    // 4. Dominios que contienen números sospechosos (como tu caso)
    final suspiciousDomainPattern = RegExp(r"[0-9]{3,}");
    if (suspiciousDomainPattern.hasMatch(host)) {
      return false;
    }

    // 5. Extensiones poco confiables
    const badTLDs = [
      ".xyz",
      ".top",
      ".info",
      ".zip",
      ".click",
      ".rest",
      ".cm",
    ];

    if (badTLDs.any((tld) => host.endsWith(tld))) {
      return false;
    }

    // Si pasa todos los filtros → seguro
    return true;
  }
}
