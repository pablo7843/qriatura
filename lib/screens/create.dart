import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../core/analysis.dart';
import '../core/qr_content.dart';
import '../ui/common.dart';
import '../ui/creature.dart';

class CreateTab extends StatefulWidget {
  const CreateTab({super.key});

  @override
  State<CreateTab> createState() => _CreateTabState();
}

class _CreateTabState extends State<CreateTab> {
  static const _types = [QrType.url, QrType.wifi, QrType.contact, QrType.email, QrType.phone, QrType.geo];

  QrType _type = QrType.url;

  /// What is written for each type, so that changing between them loses nothing.
  final _texts = {for (final type in _types) type: List.generate(3, (_) => TextEditingController())};

  @override
  void dispose() {
    _texts.values.expand((texts) => texts).forEach((text) => text.dispose());
    super.dispose();
  }

  String get _data {
    // The spaces of a network or a password count
    if (_type == QrType.wifi) {
      final [name, password, _] = _texts[_type]!;
      return name.text.isEmpty ? '' : wifiCode(name.text, password.text);
    }
    final [a, b, c] = [for (final text in _texts[_type]!) text.text.trim()];
    if (a.isEmpty) return '';
    return switch (_type) {
      QrType.contact => contactCode(a, b, c),
      QrType.email => emailCode(a, b, c),
      QrType.phone => phoneCode(a),
      QrType.geo => placeCode(a),
      _ => a,
    };
  }

  /// Null if it does not fit.
  static QrPainter? _draw(String data) {
    try {
      final code = QrCode.fromData(data: data, errorCorrectLevel: QrErrorCorrectLevel.M);
      return QrPainter.withQr(qr: code, gapless: true);
    } on InputTooLongException {
      return null;
    }
  }

  Future<void> _share(QrPainter code) async {
    final message = context.l10n.createShareFailed;
    try {
      // The white margin is part of the code: without it many cameras do not read it
      const side = 1024.0, margin = 96.0;
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)
        ..drawColor(Colors.white, BlendMode.src)
        ..translate(margin, margin);
      code.paint(canvas, const Size.square(side - 2 * margin));
      final image = await recorder.endRecording().toImage(side.toInt(), side.toInt());
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      await SharePlus.instance.share(ShareParams(
        files: [XFile.fromData(png!.buffer.asUint8List(), mimeType: 'image/png')],
        fileNameOverrides: ['qr.png'],
      ));
    } on Exception catch (e) {
      debugPrint('Share: $e');
      if (mounted) context.notify(message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final data = _data;
    final code = data.isEmpty ? null : _draw(data);

    final fields = switch (_type) {
      QrType.wifi => [(l10n.wifiName, TextInputType.text), (l10n.wifiPassword, TextInputType.visiblePassword)],
      QrType.contact => [
          (l10n.fieldName, TextInputType.name),
          (l10n.fieldOptional(l10n.fieldPhone), TextInputType.phone),
          (l10n.fieldOptional(l10n.fieldEmail), TextInputType.emailAddress),
        ],
      QrType.email => [
          (l10n.fieldEmail, TextInputType.emailAddress),
          (l10n.fieldSubject, TextInputType.text),
          (l10n.fieldMessage, TextInputType.multiline),
        ],
      QrType.phone => [(l10n.fieldPhone, TextInputType.phone)],
      QrType.geo => [(l10n.fieldPlace, TextInputType.streetAddress)],
      _ => [(l10n.createTextHint, TextInputType.multiline)],
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final type in _types)
              ChoiceChip(
                label: Text(type == QrType.url ? l10n.createText : l10n.typeName(type.name)),
                selected: type == _type,
                onSelected: (_) => setState(() => _type = type),
              ),
          ],
        ),
        const SizedBox(height: 10),
        for (final (i, (label, keyboard)) in fields.indexed)
          Padding(
            key: ValueKey((_type, i)),
            padding: const EdgeInsets.only(bottom: 10),
            child: TextField(
              controller: _texts[_type]![i],
              keyboardType: keyboard,
              minLines: keyboard == TextInputType.multiline ? 3 : 1,
              maxLines: keyboard == TextInputType.multiline ? 5 : 1,
              autocorrect: false,
              decoration: InputDecoration(hintText: label),
              onChanged: (_) => setState(() {}),
            ),
          ),
        const SizedBox(height: 8),
        if (code == null)
          EmptyState(data.isEmpty ? l10n.createEmpty : l10n.createTooLong)
        else
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 290),
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 72),
                    child: Sticker(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: AspectRatio(aspectRatio: 1, child: CustomPaint(painter: code)),
                      ),
                    ),
                  ),
                  // It looks over the edge
                  ClipRect(
                    child: Align(
                      alignment: Alignment.topCenter,
                      heightFactor: .62,
                      child: CreatureView(data, analyze(data).verdict, size: 120, isAlive: true),
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: code == null ? null : () => _share(code),
          icon: const Icon(Icons.share_sharp),
          label: Text(l10n.createShare),
        ),
      ],
    );
  }
}
