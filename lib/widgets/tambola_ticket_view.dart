import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:tambola_master_house/models/tambola_ticket.dart';
import 'package:tambola_master_house/widgets/neu_surface.dart';

class TambolaTicketView extends StatelessWidget {
  const TambolaTicketView({
    super.key,
    required this.ticket,
    this.squareCells = false,
    this.cellExtent,
  });

  final TambolaTicket ticket;
  /// When true, grid cells are square (max size that fits the bounds).
  final bool squareCells;
  /// When set with [squareCells], fixes cell size (e.g. two tickets share one size).
  final double? cellExtent;

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return NeuSurface(
      style: NeuStyle.raised,
      borderRadius: BorderRadius.circular(16),
      padding: const EdgeInsets.all(8),
      child: LayoutBuilder(
        builder: (context, c) {
          if (!squareCells) {
            return Column(
              children: List.generate(3, (r) {
                return Expanded(
                  child: Row(
                    children: List.generate(9, (col) {
                      final v = ticket.grid[r][col];
                      return Expanded(
                        child: _cell(v, onSurface),
                      );
                    }),
                  ),
                );
              }),
            );
          }

          final innerW = c.maxWidth;
          final innerH = c.maxHeight;
          final cellFromW = innerW / 9;
          final cellFromH = innerH / 3;
          final cell = cellExtent ?? math.min(cellFromW, cellFromH);
          final gridW = cell * 9;
          final gridH = cell * 3;

          return Center(
            child: SizedBox(
              width: gridW,
              height: gridH,
              child: Column(
                children: List.generate(3, (r) {
                  return SizedBox(
                    height: cell,
                    child: Row(
                      children: List.generate(9, (col) {
                        final v = ticket.grid[r][col];
                        return SizedBox(
                          width: cell,
                          height: cell,
                          child: _cell(v, onSurface),
                        );
                      }),
                    ),
                  );
                }),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _cell(int? v, Color onSurface) {
    return Container(
      margin: const EdgeInsets.all(1),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border.all(color: onSurface.withValues(alpha: 0.15)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          v?.toString() ?? '',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: onSurface,
          ),
        ),
      ),
    );
  }
}
