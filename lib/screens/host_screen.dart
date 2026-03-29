import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tambola_master_house/core/utils/responsive.dart';
import 'package:tambola_master_house/providers/game_provider.dart';
import 'package:tambola_master_house/providers/settings_provider.dart';
import 'package:tambola_master_house/screens/host_numbers_screen.dart';
import 'package:tambola_master_house/widgets/neu_button.dart';
import 'package:tambola_master_house/widgets/neu_surface.dart';

enum _HostPanelView { previous, remaining }

/// One font size for both top bar buttons, sized from the **longer** label so they match.
double _hostTopBarLabelFontSize(
  BuildContext context,
  double buttonSegmentWidth,
  String labelA,
  String labelB,
) {
  const iconAndGap = 28.0;
  const horizontalPadding = 40.0;
  final maxTextW =
      (buttonSegmentWidth - horizontalPadding - iconAndGap).clamp(20.0, 560.0);
  final onSurface = Theme.of(context).colorScheme.onSurface;
  final text =
      labelA.length >= labelB.length ? labelA : labelB;

  TextStyle style(double fs) => TextStyle(
        fontSize: fs,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
        color: onSurface,
      );

  bool fits(double fs) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style(fs)),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxTextW);
    return !tp.didExceedMaxLines && tp.width <= maxTextW;
  }

  var lo = 8.0;
  var hi = 15.0;
  for (var i = 0; i < 22; i++) {
    final mid = (lo + hi) / 2;
    if (fits(mid)) {
      lo = mid;
    } else {
      hi = mid;
    }
  }
  return lo.clamp(8.0, 15.0);
}

class HostScreen extends StatefulWidget {
  const HostScreen({super.key});

  @override
  State<HostScreen> createState() => _HostScreenState();
}

class _HostScreenState extends State<HostScreen> {
  void _openNumbersWindow(_HostPanelView view) {
    final target = view == _HostPanelView.previous
        ? HostNumbersView.previous
        : HostNumbersView.remaining;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => HostNumbersScreen(view: target),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final isWide = MediaQuery.orientationOf(context) == Orientation.landscape &&
        MediaQuery.sizeOf(context).shortestSide >= 400;

    final pad = pagePadding(context);
    return Padding(
      padding: pad,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, c) {
              final segment = (c.maxWidth - 10) / 2;
              final prev = 'PREVIOUS (${game.callHistory.length})';
              final rem = 'REMAINING (${game.remainingCount})';
              final fs = _hostTopBarLabelFontSize(context, segment, prev, rem);
              return Row(
                children: [
                  Expanded(
                    child: NeuButton(
                      label: prev,
                      icon: Icons.history_rounded,
                      fontSize: fs,
                      expanded: true,
                      onPressed: () =>
                          _openNumbersWindow(_HostPanelView.previous),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: NeuButton(
                      label: rem,
                      icon: Icons.grid_view_rounded,
                      fontSize: fs,
                      expanded: true,
                      onPressed: () =>
                          _openNumbersWindow(_HostPanelView.remaining),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 10),
          Flexible(
            child: _CurrentDisplay(
              large: isWide,
              game: game,
            ),
          ),
          const SizedBox(height: 10),
          _HostControlsRow(game: game),
        ],
      ),
    );
  }
}

class _CurrentDisplay extends StatelessWidget {
  const _CurrentDisplay({required this.large, required this.game});

  final bool large;
  final GameProvider game;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxSide =
            min(constraints.maxWidth, constraints.maxHeight).clamp(200.0, 520.0);

        final n = game.currentNumber;
        final meaning = game.meaningForCurrent();
        final onSurface = Theme.of(context).colorScheme.onSurface;
        final isIdle = game.phase == GamePhase.idle;
        final isFinished = game.phase == GamePhase.finished;

        final totalDiameter =
            (large ? maxSide * 0.92 : maxSide * 0.86).clamp(220.0, 520.0);

        final outerPad = (totalDiameter * (large ? 0.075 : 0.07))
            .clamp(16.0, 42.0);
        final innerPad = (totalDiameter * (large ? 0.095 : 0.09))
            .clamp(18.0, 52.0);

        final insideDiameter =
            max(120.0, totalDiameter - outerPad * 2 - innerPad * 2);

        // More "hero" number typography for the circular display.
        final numberFontSize =
            (insideDiameter * (large ? 0.45 : 0.42)).clamp(92.0, 260.0);
        // Smaller meaning/description with tighter visual spacing.
        final meaningFontSize =
            (insideDiameter * (large ? 0.095 : 0.09)).clamp(12.0, 26.0);
        final countdownFontSize =
            (insideDiameter * (large ? 0.085 : 0.08)).clamp(12.0, 24.0);
        final promptFontSize =
            (insideDiameter * (large ? 0.115 : 0.11)).clamp(14.0, 30.0);

        return Center(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () async {
              if (game.autoRunning) {
                game.stopAuto();
                return;
              }
              if (isFinished) {
                game.startGame();
              }
              await game.nextNumber();
            },
            child: NeuSurface(
              style: NeuStyle.pressed,
              borderRadius: BorderRadius.circular(999),
              padding: EdgeInsets.all(outerPad),
              child: NeuSurface(
                style: NeuStyle.raised,
                borderRadius: BorderRadius.circular(999),
                padding: EdgeInsets.all(innerPad),
                child: SizedBox(
                  width: insideDiameter,
                  height: insideDiameter,
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      if (game.autoRunning)
                        Positioned(
                          top: insideDiameter * 0.065,
                          left: 4,
                          right: 4,
                          child: Text(
                            'Next in ${game.autoCountdownSeconds}s',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: countdownFontSize,
                              fontWeight: FontWeight.w600,
                              color: onSurface.withValues(alpha: 0.85),
                            ),
                          ),
                        ),
                      if (!isIdle && n != null)
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$n',
                              style: TextStyle(
                                fontSize: numberFontSize,
                                fontWeight: FontWeight.w800,
                                height: 1,
                                color: onSurface,
                              ),
                            ),
                            SizedBox(
                              height: (insideDiameter * 0.01)
                                  .clamp(4.0, 14.0),
                            ),
                            Text(
                              meaning.isEmpty ? ' ' : meaning,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: meaningFontSize,
                                fontWeight: FontWeight.w500,
                                color:
                                    onSurface.withValues(alpha: 0.85),
                              ),
                            ),
                          ],
                        )
                      else
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: (insideDiameter * 0.06).clamp(6.0, 20.0),
                          ),
                          child: SizedBox(
                            width: insideDiameter * 0.88,
                            height: insideDiameter * 0.38,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.center,
                              child: Text(
                                isIdle
                                    ? 'Tap to start / next'
                                    : isFinished
                                        ? 'Tap to restart'
                                        : 'Tap for next',
                                textAlign: TextAlign.center,
                                maxLines: 3,
                                style: TextStyle(
                                  fontSize: promptFontSize * 1.85,
                                  fontWeight: FontWeight.w600,
                                  height: 1.12,
                                  color: onSurface.withValues(alpha: 0.88),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HostControlsRow extends StatelessWidget {
  const _HostControlsRow({required this.game});

  final GameProvider game;

  @override
  Widget build(BuildContext context) {
    final interval = context.watch<SettingsProvider>().autoIntervalSeconds;

    return Row(
      children: [
        Expanded(
          child: NeuButton(
            label: game.autoRunning ? 'PAUSE' : 'AUTO ${interval}s',
            icon: game.autoRunning ? Icons.pause_circle : Icons.timer_outlined,
            fontSize: 13,
            expanded: true,
            onPressed: game.autoRunning
                ? () => game.stopAuto()
                : () {
                    if (game.phase == GamePhase.idle ||
                        game.phase == GamePhase.finished) {
                      game.startGame();
                    }
                    game.startAuto();
                  },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: NeuButton(
            label: 'RESET',
            icon: Icons.refresh,
            expanded: true,
            onPressed: () => game.resetGame(),
          ),
        ),
      ],
    );
  }
}
