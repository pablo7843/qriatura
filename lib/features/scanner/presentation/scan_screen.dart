import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:go_router/go_router.dart';
import '../../../styles/styles.dart';
import '../../shield/domain/risk_level.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> with WidgetsBindingObserver {
  final MobileScannerController controller = MobileScannerController();
  bool scanned = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    scanned = false;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    controller.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      controller.start();
      scanned = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Manejo seguro del pop en el botón físico/gesto
        if (context.canPop()) {
          context.pop();
        } else {
          context.goNamed('home');
        }
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Escanear"),
          // ⬅️ FLECHA DE RETROCESO AÑADIDA
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              // Manejo seguro del pop en el botón de la AppBar
              if (context.canPop()) {
                context.pop();
              } else {
                context.goNamed('home');
              }
            },
          ),
        ),
        body: Stack(
          children: [
            MobileScanner(
              controller: controller,
              onDetect: (capture) {
                if (scanned) return;
                scanned = true;
                final value = capture.barcodes.first.rawValue ?? "";
                context.goNamed(
                  'result',
                  extra: {'result': value, 'risk': getRiskLevel(value)},
                );
              },
            ),
            Container(color: Colors.black.withOpacity(0.45)),
            Center(
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white, width: 3),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  RiskLevel getRiskLevel(String value) {
    final uri = Uri.tryParse(value);
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) return RiskLevel.dangerous;

    final url = value.toLowerCase();
    final host = uri.host.toLowerCase();

    if (uri.scheme != 'https') return RiskLevel.dangerous;

    const dangerousTlds = ['.zip', '.xyz', '.click', '.rest', '.top', '.info', '.gq', '.tk', '.ml'];
    if (dangerousTlds.any((tld) => host.endsWith(tld))) return RiskLevel.dangerous;

    if (RegExp(r'[0-9]{4,}').hasMatch(host)) return RiskLevel.dangerous;

    const criticalKeywords = ['verify-account', 'secure-login', 'reset-password', 'confirm-info', 'wallet', 'banking'];
    if (criticalKeywords.any((p) => url.contains(p))) return RiskLevel.dangerous;

    const warningKeywords = ['login', 'verify', 'update', 'secure', 'confirm', 'free', 'gift', 'bonus'];
    if (warningKeywords.any((p) => url.contains(p))) return RiskLevel.warning;

    if (host.split('.').length > 4) return RiskLevel.warning;
    if (host.length > 40) return RiskLevel.warning;

    return RiskLevel.safe;
  }
}