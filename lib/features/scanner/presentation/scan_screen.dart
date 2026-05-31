import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../shield/domain/risk_level.dart';
import '../../../l10n/app_localizations.dart';
import '../../../service/history_service.dart';
import '../../../service/url_analysis_service.dart';
import '../../../styles/styles.dart';
import '../../../utils/qr_type_detector.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  final MobileScannerController _controller = MobileScannerController();
  bool _scanned = false;
  bool _torchOn = false;

  late final AnimationController _laserController;
  late final Animation<double> _laserAnim;

  static const double _frameSize = 260.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _laserController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _laserAnim = CurvedAnimation(parent: _laserController, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _laserController.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _controller.stop();
    } else if (state == AppLifecycleState.resumed) {
      _controller.start();
    }
  }

  void _onDetect(BarcodeCapture capture) async {
    if (_scanned) return;
    final value = capture.barcodes.first.rawValue ?? '';
    if (value.isEmpty) return;

    setState(() => _scanned = true);

    final qrType = QRTypeDetector.detect(value);

    if (qrType != QRContentType.url) {
      await _finalizarProceso(value, RiskLevel.safe, 'none', qrType);
      return;
    }

    final localRisk = UrlAnalysisService.getRiskLevel(value);

    if (localRisk == RiskLevel.dangerous) {
      await _finalizarProceso(value, localRisk, 'Local Security Filter', qrType);
      return;
    }

    _showLoadingDialog();

    try {
      final response = await Supabase.instance.client.functions.invoke(
        'check-qr',
        body: {'url': value},
      );
      if (mounted) Navigator.pop(context);

      final String status = response.data['status'] ?? 'safe';
      final String threat = response.data['threat_type'] ?? 'none';
      final RiskLevel finalRisk =
          (status == 'malicious') ? RiskLevel.dangerous : localRisk;

      await _finalizarProceso(value, finalRisk, threat, qrType);
    } catch (e) {
      if (mounted) Navigator.pop(context);
      debugPrint('Error nube: $e');
      await _finalizarProceso(value, localRisk, 'Offline Scan', qrType);
    }
  }

  Future<void> _finalizarProceso(
      String content, RiskLevel risk, String threat, QRContentType qrType) async {
    final riskString = risk.name[0].toUpperCase() + risk.name.substring(1);
    await HistoryService().saveScanResult(
      content: content,
      contentType: QRTypeDetector.labelFor(qrType),
      riskLevel: riskString,
    );
    if (mounted) {
      context.goNamed('result', extra: {
        'result': content,
        'risk': risk,
        'threat': threat,
        'qrType': qrType,
      });
    }
  }

  void _showLoadingDialog() {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (_) => Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 28),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1D35).withOpacity(0.95),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: Styles.primaryColor),
              const SizedBox(height: 16),
              Text(
                l10n.scanAnalyzing,
                style: const TextStyle(
                    color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.scanQueryingDb,
                style: TextStyle(color: Colors.white.withOpacity(0.55), fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(l10n.scanScreenTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => context.canPop() ? context.pop() : context.goNamed('home'),
        ),
      ),
      body: Stack(
        children: [
          MobileScanner(controller: _controller, onDetect: _onDetect),
          _buildOverlay(l10n),
        ],
      ),
    );
  }

  Widget _buildOverlay(AppLocalizations l10n) {
    return Stack(
      children: [
        CustomPaint(
          size: Size.infinite,
          painter: _ScanOverlayPainter(frameSize: _frameSize),
        ),
        Center(
          child: SizedBox(
            width: _frameSize,
            height: _frameSize,
            child: Stack(
              children: [
                CustomPaint(
                  size: const Size(_frameSize, _frameSize),
                  painter: _CornerBracketPainter(
                    color: Styles.primaryColor,
                    cornerSize: 32,
                    strokeWidth: 4,
                    cornerRadius: 6,
                  ),
                ),
                AnimatedBuilder(
                  animation: _laserAnim,
                  builder: (_, child) => Positioned(
                    top: (_frameSize - 4) * _laserAnim.value,
                    left: 10,
                    right: 10,
                    child: Container(
                      height: 2,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [
                          Colors.transparent,
                          Styles.primaryColor.withOpacity(0.9),
                          Styles.primaryLight.withOpacity(0.9),
                          Styles.primaryColor.withOpacity(0.9),
                          Colors.transparent,
                        ]),
                        boxShadow: [
                          BoxShadow(
                            color: Styles.primaryColor.withOpacity(0.6),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          bottom: 140,
          left: 0,
          right: 0,
          child: Column(
            children: [
              Text(
                l10n.scanInstruction,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.scanInstructionSub,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white.withOpacity(0.45), fontSize: 12),
              ),
            ],
          ),
        ),
        Positioned(
          bottom: 56,
          left: 0,
          right: 0,
          child: Center(
            child: GestureDetector(
              onTap: () {
                _controller.toggleTorch();
                setState(() => _torchOn = !_torchOn);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _torchOn
                      ? const Color(0xFFFFF176)
                      : Colors.white.withOpacity(0.12),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: _torchOn ? Colors.yellow.shade600 : Colors.white24,
                    width: 1.5,
                  ),
                  boxShadow: _torchOn
                      ? [BoxShadow(color: Colors.yellow.withOpacity(0.4), blurRadius: 16, spreadRadius: 2)]
                      : [],
                ),
                child: Icon(
                  _torchOn ? Icons.flashlight_on_rounded : Icons.flashlight_off_rounded,
                  color: _torchOn ? Colors.black87 : Colors.white,
                  size: 26,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ScanOverlayPainter extends CustomPainter {
  final double frameSize;
  const _ScanOverlayPainter({required this.frameSize});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black.withOpacity(0.58);
    final center = Offset(size.width / 2, size.height / 2);
    final scanRect =
        Rect.fromCenter(center: center, width: frameSize, height: frameSize);
    final overlay = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final hole = Path()
      ..addRRect(RRect.fromRectAndRadius(scanRect, const Radius.circular(16)));
    canvas.drawPath(Path.combine(PathOperation.difference, overlay, hole), paint);
  }

  @override
  bool shouldRepaint(_ScanOverlayPainter old) => old.frameSize != frameSize;
}

class _CornerBracketPainter extends CustomPainter {
  final Color color;
  final double cornerSize;
  final double strokeWidth;
  final double cornerRadius;

  const _CornerBracketPainter({
    required this.color,
    required this.cornerSize,
    required this.strokeWidth,
    this.cornerRadius = 0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final r = cornerRadius;
    final w = size.width;
    final h = size.height;
    final cs = cornerSize;

    canvas.drawLine(Offset(r, 0), Offset(cs, 0), paint);
    canvas.drawLine(Offset(0, r), Offset(0, cs), paint);
    if (r > 0) {
      canvas.drawArc(
          Rect.fromLTWH(0, 0, r * 2, r * 2), math.pi, math.pi / 2, false, paint);
    }
    canvas.drawLine(Offset(w - cs, 0), Offset(w - r, 0), paint);
    canvas.drawLine(Offset(w, r), Offset(w, cs), paint);
    if (r > 0) {
      canvas.drawArc(Rect.fromLTWH(w - r * 2, 0, r * 2, r * 2),
          -math.pi / 2, math.pi / 2, false, paint);
    }
    canvas.drawLine(Offset(0, h - cs), Offset(0, h - r), paint);
    canvas.drawLine(Offset(r, h), Offset(cs, h), paint);
    if (r > 0) {
      canvas.drawArc(Rect.fromLTWH(0, h - r * 2, r * 2, r * 2),
          math.pi / 2, math.pi / 2, false, paint);
    }
    canvas.drawLine(Offset(w, h - cs), Offset(w, h - r), paint);
    canvas.drawLine(Offset(w - cs, h), Offset(w - r, h), paint);
    if (r > 0) {
      canvas.drawArc(Rect.fromLTWH(w - r * 2, h - r * 2, r * 2, r * 2),
          0, math.pi / 2, false, paint);
    }
  }

  @override
  bool shouldRepaint(_CornerBracketPainter old) => false;
}
