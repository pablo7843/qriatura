import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import '../core/analysis.dart';
import '../core/blocklist.dart';
import '../core/history.dart';
import '../core/phone.dart';
import '../ui/common.dart';
import '../ui/mouth.dart';
import '../ui/theme.dart';
import 'result.dart';

class ScanTab extends StatefulWidget {
  const ScanTab({super.key});

  @override
  ScanTabState createState() => ScanTabState();
}

class ScanTabState extends State<ScanTab> {
  final _camera = MobileScannerController(formats: const [BarcodeFormat.qrCode], autoStart: false);
  late final AppLifecycleListener _lifecycle;

  /// True while something else has the attention: a result, the gallery or the keyboard.
  bool _isBusy = false;
  Future<void> _reading = Future.value();

  /// True while finding out whether another app has shared something.
  bool _isAsking = false;

  @override
  void initState() {
    super.initState();
    // The package does not start again after granting the permission in the phone settings
    _lifecycle = AppLifecycleListener(onHide: _camera.stop, onShow: _start);
    // The camera waits: if the app was opened to check something shared, it is not needed
    readShared();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _camera.dispose();
    super.dispose();
  }

  void _start() {
    context.read<Blocklist>().refresh();
    if (!_isBusy && !_isAsking && !_camera.value.isRunning && !_camera.value.isStarting) _camera.start();
  }

  /// Turns the camera off while [action] gets a code from somewhere, and shows the result.
  Future<void> _read(Future<String?> Function() action) async {
    if (_isBusy) return;
    _isBusy = true;
    await (_reading = _show(action));
  }

  Future<void> _show(Future<String?> Function() action) async {
    try {
      await _camera.stop();
      final content = await action();
      if (!mounted || content == null || content.trim().isEmpty) return;
      final scan = Scan.now(content.trim(), context.read<Blocklist>());
      context.read<History>().add(scan);
      await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => ResultScreen(scan, isNew: true)));
    } finally {
      _isBusy = false;
      if (mounted) _start();
    }
  }

  /// Checks what another app has shared, if anything, once what was on screen is over.
  Future<void> readShared() async {
    _isAsking = true;
    await _reading;
    _isAsking = false;
    if (mounted) await _read(_fromShared);
  }

  Future<String?> _fromShared() async {
    final shared = await takeShared();
    if (shared == null) return null;
    if (shared.image case final path?) {
      final code = await _codeIn(path);
      // It was only a copy for reading it
      File(path).delete().ignore();
      if (code != null) return code;
    }
    if (!mounted) return null;
    if (shared.text case final text? when text.trim().isNotEmpty) {
      return pickFrom(text, isListed: context.read<Blocklist>().contains);
    }
    context.notify(context.l10n.scanNoCode);
    return null;
  }

  Future<String?> _fromPhoto() async {
    final XFile? photo;
    try {
      photo = await ImagePicker().pickImage(source: ImageSource.gallery);
    } on PlatformException catch (e) {
      debugPrint('Gallery: $e');
      return null;
    }
    if (photo == null) return null;
    final code = await _codeIn(photo.path);
    if (code == null && mounted) context.notify(context.l10n.scanNoCode);
    return code;
  }

  Future<String?> _codeIn(String path) async {
    try {
      final codes = await _camera.analyzeImage(path, formats: const [BarcodeFormat.qrCode]);
      return codes?.barcodes.map((b) => b.rawValue).nonNulls.firstOrNull;
    } on Exception catch (e) {
      debugPrint('Photo: $e');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final camera = Face(
      child: MobileScanner(
        controller: _camera,
        useAppLifecycleState: false,
        onDetect: (capture) {
          final content = capture.barcodes.map((b) => b.rawValue).nonNulls.firstOrNull;
          if (content == null) return;
          if (!_isBusy) HapticFeedback.mediumImpact();
          _read(() async => content);
        },
        placeholderBuilder: (_) => const ColoredBox(color: ink, child: SizedBox.expand()),
        errorBuilder: (_, error) => _CameraError(error),
        overlayBuilder: (_, _) => _Torch(_camera),
      ),
    );
    final sources = [
      StickerButton(Icons.image_sharp, l10n.scanPhoto, () => _read(_fromPhoto)),
      StickerButton(
        Icons.edit_sharp,
        l10n.scanType,
        () => _read(() => showDialog<String>(context: context, builder: (_) => const _TypeDialog())),
      ),
    ];
    final panel = SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.scanHint,
            style: context.text.displaySmall?.copyWith(color: Colors.white),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            l10n.scanHintSub,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
          const SizedBox(height: 16),
          if (context.hasBigText)
            ...sources
          else
            Row(spacing: 12, children: [for (final source in sources) Expanded(child: source)]),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: LayoutBuilder(
        builder: (context, constraints) => constraints.maxWidth > constraints.maxHeight
            ? Row(spacing: 16, children: [Expanded(child: camera), Expanded(child: Center(child: panel))])
            : Column(
                spacing: 16,
                children: [
                  Expanded(child: camera),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: constraints.maxHeight / 2),
                    child: panel,
                  ),
                ],
              ),
      ),
    );
  }
}

class _Torch extends StatelessWidget {
  const _Torch(this.camera);

  final MobileScannerController camera;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.bottomRight,
        child: ValueListenableBuilder(
          valueListenable: camera,
          builder: (context, state, _) {
            if (state.torchState == TorchState.unavailable) return const SizedBox();
            final isOn = state.torchState == TorchState.on;
            return IconButton(
              tooltip: context.l10n.scanTorch,
              isSelected: isOn,
              style: IconButton.styleFrom(
                backgroundColor: isOn ? riskColor(RiskLevel.safe) : ink,
                foregroundColor: isOn ? ink : Colors.white,
                fixedSize: const Size.square(56),
                shape: const RoundedRectangleBorder(),
              ),
              icon: Icon(isOn ? Icons.flashlight_off_sharp : Icons.flashlight_on_sharp),
              onPressed: camera.toggleTorch,
            );
          },
        ),
      );
}

class _CameraError extends StatelessWidget {
  const _CameraError(this.error);

  final MobileScannerException error;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDenied = error.errorCode == MobileScannerErrorCode.permissionDenied;
    return ColoredBox(
      color: ink,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 56, 20, 32),
          child: Column(
            spacing: 10,
            children: [
              const Icon(Icons.no_photography_sharp, size: 48, color: Colors.white),
              Text(
                isDenied ? l10n.scanDenied : l10n.scanError,
                textAlign: TextAlign.center,
                style: context.text.titleMedium?.copyWith(color: Colors.white),
              ),
              Text(
                isDenied ? l10n.scanDeniedBody : l10n.scanErrorBody,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeDialog extends StatefulWidget {
  const _TypeDialog();

  @override
  State<_TypeDialog> createState() => _TypeDialogState();
}

class _TypeDialogState extends State<_TypeDialog> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _text.text.trim();
    // People type "example.com", without the https
    final isBare = !text.contains(':') && !text.contains(' ') && text.contains('.');
    Navigator.pop(context, isBare ? 'https://$text' : text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.typeTitle),
      content: TextField(
        controller: _text,
        autofocus: true,
        autocorrect: false,
        keyboardType: TextInputType.url,
        decoration: InputDecoration(hintText: l10n.typeHint),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(onPressed: _submit, child: Text(l10n.typeButton)),
      ],
    );
  }
}
