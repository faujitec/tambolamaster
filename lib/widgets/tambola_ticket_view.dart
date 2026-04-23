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
    this.flat = false,
  });

  final TambolaTicket ticket;
  /// When true, grid cells are square (max size that fits the bounds).
  final bool squareCells;
  /// When set with [squareCells], fixes cell size (e.g. two tickets share one size).
  final double? cellExtent;
  /// When true, renders a flat container instead of a neumorphic surface.
  final bool flat;

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    
    final content = LayoutBuilder(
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
        // Never let a fixed [cellExtent] exceed what fits (avoids export / tight layouts overflowing).
        final cell = cellExtent == null
            ? math.min(cellFromW, cellFromH)
            : math.min(
                cellExtent!,
                math.min(cellFromW, cellFromH),
              );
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
    );

    if (flat) {
      return Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: onSurface.withValues(alpha: 0.2)),
        ),
        padding: const EdgeInsets.all(8),
        child: content,
      );
    }

    return NeuSurface(
      style: NeuStyle.raised,
      borderRadius: BorderRadius.circular(16),
      padding: const EdgeInsets.all(8),
      child: content,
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
