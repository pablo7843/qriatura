import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/analysis.dart';
import '../core/game.dart';
import '../core/settings.dart';
import '../ui/common.dart';
import '../ui/creature.dart';
import '../ui/reveal.dart';
import '../ui/theme.dart';
import 'result.dart';

class GameTab extends StatelessWidget {
  const GameTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final record = context.watch<Settings>().record;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // One that will bite and one that will not
            const Wrap(
              spacing: 12,
              children: [
                CreatureView('tame', RiskLevel.safe, size: 120, isAlive: true),
                CreatureView('trap', RiskLevel.dangerous, size: 120, isAlive: true),
              ],
            ),
            const SizedBox(height: 20),
            Text(l10n.gameAbout(gameLength), textAlign: TextAlign.center, style: const TextStyle(fontSize: 17, height: 1.35)),
            if (record != null)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Text(l10n.gameRecord(record, gameLength), style: context.text.titleMedium),
              ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () =>
                    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const GameScreen())),
                child: Text(l10n.gameStart),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  /// Dealt here and not by the route, which is built again when a setting changes.
  final _links = dealGame();

  /// Whether each link answered so far was guessed.
  final _guesses = <bool>[];

  /// Whether the answer to the last one is still on screen.
  bool _isShown = false;

  int get _score => _guesses.where((isRight) => isRight).length;

  void _guess(Analysis link, RiskLevel answer) {
    final isRight = link.risk == answer;
    isRight ? HapticFeedback.lightImpact() : HapticFeedback.heavyImpact();
    setState(() {
      _guesses.add(isRight);
      _isShown = true;
    });
    if (_guesses.length == _links.length) context.read<Settings>().record = _score;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final total = _links.length;
    final isOver = _guesses.length == total && !_isShown;
    final round = _isShown ? _guesses.length - 1 : _guesses.length;
    final link = isOver ? null : _links[round];

    return Theme(
      data: appTheme(Brightness.light),
      child: Builder(builder: (context) {
        final color = riskColor(_isShown ? link!.risk : null);
        return Scaffold(
          backgroundColor: color,
          appBar: AppBar(
            backgroundColor: color,
            title: Text(isOver ? l10n.gameTitle : l10n.gameRound(round + 1, total)),
          ),
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.fromLTRB(16, 8, 11, 16),
            child: link == null
                ? _pair(context, [
                    OutlinedButton(onPressed: () => Navigator.pop(context), child: Text(l10n.gameLeave)),
                    FilledButton(
                      onPressed: () => Navigator.pushReplacement(
                        context,
                        MaterialPageRoute<void>(builder: (_) => const GameScreen()),
                      ),
                      child: Text(l10n.gameAgain),
                    ),
                  ])
                : _isShown
                    ? FilledButton(
                        onPressed: () => setState(() => _isShown = false),
                        child: Text(_guesses.length == total ? l10n.gameFinish : l10n.gameNext),
                      )
                    : _pair(context, [
                        for (final (risk, label) in [
                          (RiskLevel.safe, l10n.gameTame),
                          (RiskLevel.dangerous, l10n.gameBites),
                        ])
                          StickerButton(riskIcon(risk)!, label, () => _guess(link, risk), color: riskColor(risk)),
                      ]),
          ),
          body: ListView(
            key: ValueKey(round), // each link starts from the top
            padding: const EdgeInsets.fromLTRB(16, 0, 11, 24),
            children: [
              _Progress(_guesses, total),
              const SizedBox(height: 18),
              if (link == null) ..._end(context) else ..._link(context, link, color),
            ],
          ),
        );
      }),
    );
  }

  static Widget _pair(BuildContext context, List<Widget> buttons) => context.hasBigText
      ? Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: buttons,
        )
      : Row(spacing: 10, children: [for (final button in buttons) Expanded(child: button)]);

  List<Widget> _link(BuildContext context, Analysis link, Color color) {
    final l10n = context.l10n;
    final size = (MediaQuery.sizeOf(context).shortestSide * .5 / 24).floor() * 24.0;
    final isTrap = link.risk == RiskLevel.dangerous;
    final title = !_isShown
        ? l10n.gameTitle
        : _guesses.last
            ? l10n.gameRight
            : isTrap
                ? l10n.gameBitten
                : l10n.gameWasTame;
    return [
      Center(
        child: Reveal(
          link.content.raw,
          color: color,
          size: size,
          isOpen: _isShown,
          child: CreatureView(link.content.raw, link.risk, size: size, isAlive: _isShown),
        ),
      ),
      const SizedBox(height: 14),
      Semantics(
        liveRegion: true,
        child: FittedBox(fit: BoxFit.scaleDown, child: Text(title, style: context.text.displaySmall)),
      ),
      const SizedBox(height: 12),
      Sticker(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            link.content.raw,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, height: 1.25),
          ),
        ),
      ),
      const SizedBox(height: 10),
      if (_isShown && isTrap)
        for (final finding in link.findings)
          if (finding.level != RiskLevel.safe) ProblemCard(finding),
      if (_isShown && !isTrap)
        Text(
          l10n.gameWhyTame(link.uri!.host),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, height: 1.3),
        ),
    ];
  }

  List<Widget> _end(BuildContext context) {
    final l10n = context.l10n;
    final level = switch (_score) { gameLength => 'top', >= 7 => 'good', _ => 'low' };
    return [
      Center(
        child: CreatureView(
          'score $_score',
          switch (level) { 'top' => RiskLevel.safe, 'good' => RiskLevel.warning, _ => RiskLevel.dangerous },
          size: 192,
          isAlive: true,
        ),
      ),
      const SizedBox(height: 14),
      Text(l10n.gameScore(_score, gameLength), textAlign: TextAlign.center, style: context.text.displaySmall),
      const SizedBox(height: 6),
      Text(l10n.gameEnd(level), textAlign: TextAlign.center, style: const TextStyle(fontSize: 17, height: 1.3)),
      const SizedBox(height: 14),
      Text(
        l10n.gameRecord(context.watch<Settings>().record ?? _score, gameLength),
        textAlign: TextAlign.center,
        style: context.text.titleMedium,
      ),
    ];
  }
}

/// A square for each link: guessed, failed or to come.
class _Progress extends StatelessWidget {
  const _Progress(this.guesses, this.total);

  final List<bool> guesses;
  final int total;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 5,
          children: [
            for (var i = 0; i < total; i++)
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: i < guesses.length ? ink : Colors.white,
                  border: Border.all(color: ink, width: 3),
                ),
                child: i < guesses.length
                    ? Icon(
                        guesses[i] ? Icons.check_sharp : Icons.close_sharp,
                        size: 18,
                        color: riskColor(guesses[i] ? RiskLevel.safe : RiskLevel.dangerous),
                      )
                    : null,
              ),
          ],
        ),
      );
}
