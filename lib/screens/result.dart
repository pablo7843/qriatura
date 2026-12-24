import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/analysis.dart';
import '../core/blocklist.dart';
import '../core/history.dart';
import '../core/phone.dart';
import '../core/qr_content.dart';
import '../core/unshorten.dart';
import '../ui/common.dart';
import '../ui/creature.dart';
import '../ui/reveal.dart';
import '../ui/theme.dart';

/// Everything is flooded with the colour of the verdict, and the creature says where it leads.
class ResultScreen extends StatelessWidget {
  const ResultScreen(this.scan, {super.key, this.isNew = false});

  final Scan scan;

  /// Just scanned: the code turns into the creature.
  final bool isNew;

  void _delete(BuildContext context) {
    final l10n = context.l10n;
    final history = context.read<History>();
    final index = history.scans.indexOf(scan);
    history.remove(scan);
    context.notify(
      l10n.historyDeleted,
      action: SnackBarAction(label: l10n.undo, onPressed: () => history.restore(index, scan)),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final blocklist = context.watch<Blocklist>();
    final analysis = scan.check(blocklist);
    final content = analysis.content;
    final uri = analysis.uri;
    final risk = analysis.verdict;
    final color = riskColor(risk);
    final bad = analysis.findings.where((f) => f.level != RiskLevel.safe);
    final ok = analysis.findings.where((f) => f.level == RiskLevel.safe);
    final size = (MediaQuery.sizeOf(context).shortestSide * .5 / 24).floor() * 24.0;
    final creature = CreatureView(scan.content, risk, size: size, isAlive: true);

    return Theme(
      // The colours of the verdict do not change with the dark theme
      data: appTheme(Brightness.light),
      child: Builder(
        builder: (context) => Scaffold(
          backgroundColor: color,
          appBar: AppBar(
            backgroundColor: color,
            title: Text(l10n.typeName(content.type.name)),
            actions: [
              IconButton(
                tooltip: l10n.historyDelete,
                icon: const Icon(Icons.delete_sharp),
                onPressed: () => _delete(context),
              ),
              const SizedBox(width: 4),
            ],
          ),
          bottomNavigationBar: _Actions(analysis),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 11, 24),
            children: [
              Center(child: isNew ? Reveal(scan.content, color: color, size: size, child: creature) : creature),
              const SizedBox(height: 14),
              if (risk != null)
                FittedBox(fit: BoxFit.scaleDown, child: Text(l10n.verdict(risk.name), style: context.text.displaySmall)),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 17, 16),
                child: Text(
                  risk == null ? l10n.noWebsite : l10n.verdictBody(risk.name),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, height: 1.3),
                ),
              ),
              if (uri != null && blocklist.size == 0 && !scan.listed) _Notice(l10n.noBlocklist),
              if (content.type == QrType.wifi) ...[
                _Field(l10n.wifiName, content.wifiName),
                if (content.wifiPassword.isNotEmpty) _Field(l10n.wifiPassword, content.wifiPassword),
              ] else
                _Field(uri == null ? l10n.content : l10n.leadsTo, content.raw, website: uri?.host),
              if (uri != null && canUnshorten(uri)) _Unshorten(uri),
              for (final finding in bad) ProblemCard(finding),
              if (ok.isNotEmpty) _Passed(ok.toList()),
            ],
          ),
        ),
      ),
    );
  }
}

/// Asks where a shortened link leads, and shows the creature of what is there.
class _Unshorten extends StatefulWidget {
  const _Unshorten(this.uri);

  final Uri uri;

  @override
  State<_Unshorten> createState() => _UnshortenState();
}

class _UnshortenState extends State<_Unshorten> {
  bool _isBusy = false;

  Future<void> _ask() async {
    final failed = context.l10n.unshortenFailed(widget.uri.host);
    setState(() => _isBusy = true);
    final end = await unshorten(widget.uri);
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (end == null) return context.notify(failed);
    final scan = Scan.now('$end', context.read<Blocklist>());
    context.read<History>().add(scan);
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => ResultScreen(scan, isNew: true)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          StickerButton(
            Icons.visibility_sharp,
            _isBusy ? l10n.unshortenBusy : l10n.unshorten,
            _isBusy ? () {} : _ask,
            color: riskColor(null),
          ),
          Text(l10n.unshortenAbout(widget.uri.host), textAlign: TextAlign.center, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12, right: 5),
        child: Material(
          color: ink,
          shape: const PixelBorder(step: 4),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Text(text, style: const TextStyle(color: Colors.white, height: 1.3)),
          ),
        ),
      );
}

class _Field extends StatelessWidget {
  const _Field(this.label, this.value, {this.website});

  final String label;
  final String value;

  /// In big letters, because it is what has to be checked.
  final String? website;

  static String _decode(String host) {
    try {
      return Uri.decodeComponent(host);
    } on ArgumentError {
      return host;
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Sticker(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 6, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(label, style: TextStyle(color: context.colors.onSurfaceVariant))),
                    IconButton(
                      tooltip: context.l10n.copy,
                      icon: const Icon(Icons.copy_sharp, size: 20),
                      onPressed: () => context.copy(value),
                    ),
                  ],
                ),
                if (website case final website?)
                  Padding(
                    padding: const EdgeInsets.only(right: 10, bottom: 4),
                    child: SelectableText(
                      _decode(website),
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, height: 1.15),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: SelectableText(value, style: const TextStyle(fontSize: 15, height: 1.35)),
                ),
              ],
            ),
          ),
        ),
      );
}

class ProblemCard extends StatelessWidget {
  const ProblemCard(this.finding, {super.key});

  final Finding finding;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Sticker(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Material(
                color: riskColor(finding.level),
                shape: const PixelBorder(side: BorderSide(color: ink, width: 2.5)),
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Icon(riskIcon(finding.level), size: 24, color: ink),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.findingBad(finding.check.name),
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, height: 1.2),
                    ),
                    if (finding.detail.isNotEmpty)
                      Text(
                        finding.detail,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 15, decoration: TextDecoration.underline),
                      ),
                    const SizedBox(height: 3),
                    Text(
                      l10n.findingWhy(finding.check.name),
                      style: TextStyle(color: context.colors.onSurfaceVariant, fontSize: 15, height: 1.3),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Passed extends StatelessWidget {
  const _Passed(this.findings);

  final List<Finding> findings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Sticker(
      child: ExpansionTile(
        shape: const Border(),
        iconColor: ink,
        collapsedIconColor: ink,
        leading: const Icon(Icons.check_sharp, color: ink),
        title: Text(
          l10n.checksOk(findings.length),
          style: const TextStyle(color: ink, fontSize: 16, fontWeight: FontWeight.w700),
        ),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        children: [
          for (final finding in findings)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(l10n.findingOk(finding.check.name), style: const TextStyle(fontSize: 15)),
            ),
        ],
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions(this.analysis);

  final Analysis analysis;

  Future<void> _open(BuildContext context, Uri target) async {
    final l10n = context.l10n;
    if (analysis.risk == RiskLevel.dangerous) {
      final host = analysis.uri?.host ?? '';
      if (!await context.confirm(l10n.openDangerTitle, l10n.openDangerBody(host), l10n.openAnyway)) return;
    }
    var isOpen = false;
    try {
      isOpen = await launchUrl(target, mode: LaunchMode.externalApplication);
    } on PlatformException catch (e) {
      debugPrint('Open: $e');
    }
    if (!isOpen && context.mounted) context.notify(l10n.openFailed);
  }

  Future<void> _connect(BuildContext context) async {
    final l10n = context.l10n;
    final wifi = analysis.content;
    final answer = await connectToWifi(wifi);
    if (!context.mounted || answer == 'cancelled') return;
    if (answer == 'saved') return context.notify(l10n.wifiSaved);
    if (wifi.wifiPassword.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: wifi.wifiPassword));
    if (context.mounted) context.notify(l10n.wifiPaste);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final content = analysis.content;
    final target = content.target;
    final open = target == null ? null : () => _open(context, target);

    final Widget button;
    if (content.type == QrType.wifi && defaultTargetPlatform == TargetPlatform.android) {
      button = FilledButton.icon(
        onPressed: () => _connect(context),
        icon: const Icon(Icons.wifi_sharp),
        label: Text(l10n.connect),
      );
    } else if (content.type == QrType.wifi && content.wifiPassword.isNotEmpty) {
      button = FilledButton(onPressed: () => context.copy(content.wifiPassword), child: Text(l10n.copyPassword));
    } else if (open == null) {
      button = FilledButton(onPressed: () => context.copy(content.raw), child: Text(l10n.copy));
    } else if (analysis.risk == RiskLevel.dangerous) {
      // Leaving is the easy way; opening it takes looking for it
      final buttons = [
        TextButton(
          style: TextButton.styleFrom(foregroundColor: ink),
          onPressed: open,
          child: Text(l10n.openAnyway, textAlign: TextAlign.center),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).backButtonTooltip),
        ),
      ];
      button = context.hasBigText
          ? Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: buttons)
          : Row(children: [for (final button in buttons) Expanded(child: button)]);
    } else {
      button = FilledButton(onPressed: open, child: Text(l10n.open(content.type.name)));
    }
    return SafeArea(minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16), child: button);
  }
}
