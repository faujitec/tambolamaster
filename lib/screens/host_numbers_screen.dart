import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tambola_master_house/core/utils/responsive.dart';
import 'package:tambola_master_house/providers/game_provider.dart';
import 'package:tambola_master_house/widgets/neu_surface.dart';

enum HostNumbersView { previous, remaining }

class HostNumbersScreen extends StatelessWidget {
  const HostNumbersScreen({super.key, required this.view});

  final HostNumbersView view;

  List<int> _computeNumbers(GameProvider game) {
    if (view == HostNumbersView.previous) {
      return game.callHistory.reversed.toList();
    }
    final remaining = List<int>.from(game.remainingNumbers);
    remaining.sort();
    return remaining;
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final numbers = _computeNumbers(game);

    final title = view == HostNumbersView.previous
        ? 'Previous Numbers'
        : 'Remaining Numbers';

    final onSurface = Theme.of(context).colorScheme.onSurface;
    final surface = Theme.of(context).colorScheme.surface;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: Padding(
        padding: pagePadding(context),
        child: NeuSurface(
          style: NeuStyle.pressed,
          borderRadius: BorderRadius.circular(18),
          padding: const EdgeInsets.all(12),
          child: LayoutBuilder(
            builder: (context, c) {
              final maxW = c.maxWidth;
              final crossAxisCount = maxW < 420
                  ? max(4, (maxW ~/ 56))
                  : min(8, (maxW ~/ 64));

              final cellW = maxW / crossAxisCount;
              final fontSize = (cellW * 0.42).clamp(18.0, 40.0);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$title (${numbers.length})',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      letterSpacing: 1.1,
                      color: onSurface.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: GridView.builder(
                      physics: const BouncingScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount.toInt(),
                        mainAxisSpacing: 6,
                        crossAxisSpacing: 6,
                        childAspectRatio: 1.05,
                      ),
                      itemCount: numbers.length,
                      itemBuilder: (context, i) {
                        final n = numbers[i];
                        final isPrevious = view == HostNumbersView.previous;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: isPrevious ? Colors.transparent : surface,
                          ),
                          child: Center(
                            child: Text(
                              '$n',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: fontSize,
                                color: onSurface.withValues(
                                  alpha: isPrevious ? 1.0 : 0.85,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

