import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/app_localizations.dart';
import '../../../styles/styles.dart';

enum _EncodingType { base64, urlEncode, hex }

class TextEncoderScreen extends StatefulWidget {
  const TextEncoderScreen({super.key});

  @override
  State<TextEncoderScreen> createState() => _TextEncoderScreenState();
}

class _TextEncoderScreenState extends State<TextEncoderScreen> {
  final _inputCtrl  = TextEditingController();
  final _outputCtrl = TextEditingController();
  _EncodingType _type = _EncodingType.base64;
  String? _error;

  @override
  void dispose() {
    _inputCtrl.dispose();
    _outputCtrl.dispose();
    super.dispose();
  }

  void _encode(AppLocalizations l10n) {
    final input = _inputCtrl.text;
    if (input.isEmpty) return;
    setState(() => _error = null);
    try {
      String result;
      switch (_type) {
        case _EncodingType.base64:
          result = base64.encode(utf8.encode(input));
          break;
        case _EncodingType.urlEncode:
          result = Uri.encodeComponent(input);
          break;
        case _EncodingType.hex:
          result = input.codeUnits
              .map((c) => c.toRadixString(16).padLeft(2, '0'))
              .join();
          break;
      }
      _outputCtrl.text = result;
    } catch (e) {
      setState(() => _error = l10n.errorWithMessage(e.toString()));
    }
  }

  void _decode(AppLocalizations l10n) {
    final input = _inputCtrl.text;
    if (input.isEmpty) return;
    setState(() => _error = null);
    try {
      String result;
      switch (_type) {
        case _EncodingType.base64:
          result = utf8.decode(base64.decode(input));
          break;
        case _EncodingType.urlEncode:
          result = Uri.decodeComponent(input);
          break;
        case _EncodingType.hex:
          if (input.length % 2 != 0) {
            throw FormatException(l10n.encoderFormatError('invalid length'));
          }
          result = String.fromCharCodes(List.generate(
            input.length ~/ 2,
            (i) => int.parse(input.substring(i * 2, i * 2 + 2), radix: 16),
          ));
          break;
      }
      _outputCtrl.text = result;
    } on FormatException catch (e) {
      setState(() => _error = l10n.encoderFormatError(e.message));
    } catch (_) {
      setState(() => _error = AppLocalizations.of(context)!.encoderDecodeError);
    }
  }

  void _copyOutput(AppLocalizations l10n) {
    if (_outputCtrl.text.isEmpty) return;
    Clipboard.setData(ClipboardData(text: _outputCtrl.text));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        const Icon(Icons.check_circle, color: Colors.white, size: 16),
        const SizedBox(width: 8),
        Text(l10n.encoderResultCopied),
      ]),
      backgroundColor: Styles.safeColor,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 2),
    ));
  }

  void _swapFields() {
    final tmp = _inputCtrl.text;
    _inputCtrl.text = _outputCtrl.text;
    _outputCtrl.text = tmp;
  }

  String _typeNote(_EncodingType type, AppLocalizations l10n) {
    switch (type) {
      case _EncodingType.base64:    return l10n.encoderBase64Note;
      case _EncodingType.urlEncode: return l10n.encoderUrlNote;
      case _EncodingType.hex:       return l10n.encoderHexNote;
    }
  }

  String _typeName(_EncodingType type) {
    switch (type) {
      case _EncodingType.base64:    return 'Base64';
      case _EncodingType.urlEncode: return 'URL';
      case _EncodingType.hex:       return 'Hex';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n  = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.encoderTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tab selector
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Styles.primaryColor.withOpacity(0.06),
                borderRadius: BorderRadius.circular(14),
                border:
                    Border.all(color: Styles.primaryColor.withOpacity(0.15)),
              ),
              child: Row(
                children: _EncodingType.values.map((t) {
                  final selected = _type == t;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() {
                        _type = t;
                        _outputCtrl.clear();
                        _error = null;
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: selected
                              ? Styles.primaryColor
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _typeName(t),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: selected
                                ? Colors.white
                                : Colors.grey.shade500,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 10),

            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.teal.withOpacity(0.07),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.school_rounded,
                      size: 14, color: Colors.teal.shade600),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(_typeNote(_type, l10n),
                        style: TextStyle(
                            fontSize: 11,
                            color: Colors.teal.shade700,
                            height: 1.4)),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            _fieldLabel(l10n.encoderInputLabel),
            const SizedBox(height: 6),
            TextField(
              controller: _inputCtrl,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: l10n.encoderInputHint,
                filled: true,
                fillColor: Styles.primaryColor.withOpacity(0.04),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                        BorderSide(color: Colors.grey.withOpacity(0.25))),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                        const BorderSide(color: Styles.primaryColor, width: 2)),
                contentPadding: const EdgeInsets.all(16),
              ),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _encode(l10n),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                    label: Text('${l10n.encoderEncodePrefix}${_typeName(_type)}'),
                    style: Styles.elevatedButton(Styles.primaryColor).copyWith(
                      padding: WidgetStateProperty.all(
                          const EdgeInsets.symmetric(
                              vertical: 12, horizontal: 10)),
                      textStyle: WidgetStateProperty.all(
                          const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  icon: const Icon(Icons.swap_vert_rounded),
                  tooltip: l10n.encoderSwapTooltip,
                  style: IconButton.styleFrom(
                    backgroundColor: Styles.primaryColor.withOpacity(0.1),
                    foregroundColor: Styles.primaryColor,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _swapFields,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _decode(l10n),
                    icon: const Icon(Icons.arrow_back_rounded, size: 16),
                    label: Text('${l10n.encoderDecodePrefix}${_typeName(_type)}'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Styles.primaryColor,
                      side: const BorderSide(color: Styles.primaryColor),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(
                          vertical: 12, horizontal: 10),
                      textStyle: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),

            if (_error != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Styles.dangerColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: Styles.dangerColor.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline_rounded,
                        color: Styles.dangerColor, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(_error!,
                          style: TextStyle(
                              color: Styles.dangerColor, fontSize: 12)),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _fieldLabel(l10n.encoderOutputLabel),
                if (_outputCtrl.text.isNotEmpty)
                  TextButton.icon(
                    onPressed: () => _copyOutput(l10n),
                    icon: const Icon(Icons.copy_rounded, size: 14),
                    label: Text(l10n.copy),
                    style: TextButton.styleFrom(
                      foregroundColor: Styles.primaryColor,
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      textStyle: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _outputCtrl,
              maxLines: 5,
              readOnly: true,
              decoration: InputDecoration(
                hintText: l10n.encoderOutputHint,
                filled: true,
                fillColor: isDark
                    ? Colors.white.withOpacity(0.05)
                    : Colors.grey.shade50,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                        BorderSide(color: Colors.grey.withOpacity(0.2))),
                contentPadding: const EdgeInsets.all(16),
              ),
              style: const TextStyle(
                  fontFamily: 'monospace', fontSize: 13, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fieldLabel(String label) => Text(
    label.toUpperCase(),
    style: TextStyle(
        fontSize: 10, fontWeight: FontWeight.w800,
        color: Colors.grey.shade500, letterSpacing: 1.2),
  );
}
