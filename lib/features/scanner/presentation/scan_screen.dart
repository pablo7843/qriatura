import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../shield/domain/risk_level.dart';
import '../../../service/history_service.dart';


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

  void _onDetect(BarcodeCapture capture) async {
    if (scanned) return;
    final value = capture.barcodes.first.rawValue ?? "";

    if (value.isEmpty) return;
    scanned = true;

    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      print('-----------------------------------------');
      print('ERROR: USUARIO SUPABASE ES NULO. NO SE GUARDA.');
      print('-----------------------------------------');
      scanned = false;
      return;
    }
    print('Usuario Autenticado: ${user.id}');
    print('Contenido Escaneado: $value');
    // -------------------------

    final domainRisk = getRiskLevel(value);
    final riskString = domainRisk.name.substring(0, 1).toUpperCase() + domainRisk.name.substring(1);
    final isUrl = Uri.tryParse(value)?.hasScheme ?? false;
    final contentType = isUrl ? 'URL' : 'TEXT';

    try {
      await HistoryService().saveScanResult(
        content: value,
        contentType: contentType,
        riskLevel: riskString,
      );
      print('ÉXITO: Escaneo guardado para el usuario ${user.id}');
    } catch (e) {
      print('FALLO FATAL AL GUARDAR: $e');
    }

    context.goNamed(
      'result',
      extra: {'result': value, 'risk': domainRisk},
    );
  }


  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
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
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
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
              onDetect: _onDetect,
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