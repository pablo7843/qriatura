import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/app_localizations.dart';
import '../../../styles/styles.dart';

class HashGeneratorScreen extends StatefulWidget {
  const HashGeneratorScreen({super.key});

  @override
  State<HashGeneratorScreen> createState() => _HashGeneratorScreenState();
}

class _HashGeneratorScreenState extends State<HashGeneratorScreen> {
  final _inputCtrl = TextEditingController();

  String _md5    = '';
  String _sha1   = '';
  String _sha256 = '';
  String _sha512 = '';

  @override
  void initState() {
    super.initState();
    _inputCtrl.addListener(_compute);
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    super.dispose();
  }

  void _compute() {
    final text = _inputCtrl.text;
    if (text.isEmpty) {
      setState(() => _md5 = _sha1 = _sha256 = _sha512 = '');
      return;
    }
    final bytes = utf8.encode(text);
    setState(() {
      _md5    = md5.convert(bytes).toString();
      _sha1   = sha1.convert(bytes).toString();
      _sha256 = sha256.convert(bytes).toString();
      _sha512 = sha512.convert(bytes).toString();
    });
  }

  void _copy(String value, String label, AppLocalizations l10n) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        const Icon(Icons.check_circle, color: Colors.white, size: 16),
        const SizedBox(width: 8),
        Text(l10n.hashCopied(label)),
      ]),
      backgroundColor: Styles.safeColor,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 2),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.hashTitle),
        actions: [
          if (_inputCtrl.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear_all_rounded),
              tooltip: l10n.hashClear,
              onPressed: () {
                _inputCtrl.clear();
                setState(() => _md5 = _sha1 = _sha256 = _sha512 = '');
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF7B1FA2).withOpacity(0.07),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: const Color(0xFF7B1FA2).withOpacity(0.2)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline_rounded,
                      color: Color(0xFF7B1FA2), size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(l10n.hashInfoText,
                        style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                            height: 1.4)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _inputCtrl,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: l10n.hashInputHint,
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
            const SizedBox(height: 24),
            if (_md5.isNotEmpty) ...[
              Text(
                l10n.hashResultsLabel.toUpperCase(),
                style: TextStyle(
                    fontSize: 10, fontWeight: FontWeight.w800,
                    color: Colors.grey.shade500, letterSpacing: 1.2),
              ),
              const SizedBox(height: 12),
              _HashRow(
                  algorithm: 'MD5', bits: '128 bits', hash: _md5,
                  color: Colors.orange.shade700,
                  note: l10n.hashMd5Note,
                  onCopy: () => _copy(_md5, 'MD5', l10n)),
              const SizedBox(height: 10),
              _HashRow(
                  algorithm: 'SHA-1', bits: '160 bits', hash: _sha1,
                  color: Colors.amber.shade700,
                  note: l10n.hashSha1Note,
                  onCopy: () => _copy(_sha1, 'SHA-1', l10n)),
              const SizedBox(height: 10),
              _HashRow(
                  algorithm: 'SHA-256', bits: '256 bits', hash: _sha256,
                  color: Styles.safeColor,
                  note: l10n.hashSha256Note,
                  onCopy: () => _copy(_sha256, 'SHA-256', l10n)),
              const SizedBox(height: 10),
              _HashRow(
                  algorithm: 'SHA-512', bits: '512 bits', hash: _sha512,
                  color: Styles.primaryColor,
                  note: l10n.hashSha512Note,
                  onCopy: () => _copy(_sha512, 'SHA-512', l10n)),
            ] else
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Column(
                    children: [
                      Icon(Icons.tag_rounded,
                          size: 56, color: Colors.grey.shade300),
                      const SizedBox(height: 12),
                      Text(l10n.hashEmptyLabel,
                          style: TextStyle(
                              color: Colors.grey.shade400, fontSize: 14)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _HashRow extends StatelessWidget {
  final String algorithm;
  final String bits;
  final String hash;
  final Color color;
  final String note;
  final VoidCallback onCopy;

  const _HashRow({
    required this.algorithm, required this.bits,
    required this.hash, required this.color,
    required this.note, required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Theme.of(context).dividerTheme.color ?? Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6)),
                child: Text(algorithm,
                    style: TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w800, color: color)),
              ),
              const SizedBox(width: 6),
              Text(bits,
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
              const Spacer(),
              Text(note,
                  style: TextStyle(fontSize: 10, color: Colors.grey.shade400)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(hash,
                    style: const TextStyle(
                        fontSize: 11, fontFamily: 'monospace',
                        letterSpacing: 0.3, height: 1.4)),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: Icon(Icons.copy_rounded, size: 18, color: color),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: onCopy,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
