import 'dart:math';

import 'package:tambola_master_house/models/tambola_ticket.dart';

class TambolaTicketGenerator {
  static TambolaTicket generate() {
    final random = Random();
    final grid = List.generate(3, (_) => List<int?>.filled(9, null));

    final columns = List.generate(9, (c) {
      final start = c == 0 ? 1 : c * 10;
      final end = c == 8 ? 90 : c * 10 + 9;
      final nums = List.generate(end - start + 1, (i) => start + i)..shuffle();
      return nums;
    });

    final colCounts = List<int>.filled(9, 1);
    var left = 15 - 9;
    while (left > 0) {
      final c = random.nextInt(9);
      if (colCounts[c] < 3) {
        colCounts[c]++;
        left--;
      }
    }

    for (var c = 0; c < 9; c++) {
      final chosen = columns[c].take(colCounts[c]).toList()..sort();
      final rows = <int>[0, 1, 2]..shuffle();
      for (var i = 0; i < colCounts[c]; i++) {
        grid[rows[i]][c] = chosen[i];
      }
    }

    for (var r = 0; r < 3; r++) {
      while (grid[r].whereType<int>().length > 5) {
        final filledCols = List<int>.generate(9, (i) => i)
            .where((c) => grid[r][c] != null && colCounts[c] > 1)
            .toList();
        if (filledCols.isEmpty) break;
        final c = filledCols[random.nextInt(filledCols.length)];
        grid[r][c] = null;
        colCounts[c]--;
      }
      while (grid[r].whereType<int>().length < 5) {
        final cols = List<int>.generate(9, (i) => i)
            .where((c) => grid[r][c] == null && colCounts[c] < 3)
            .toList();
        if (cols.isEmpty) break;
        final c = cols[random.nextInt(cols.length)];
        final start = c == 0 ? 1 : c * 10;
        final end = c == 8 ? 90 : c * 10 + 9;
        final used = grid.expand((e) => e).whereType<int>().toSet();
        final choices = List.generate(end - start + 1, (i) => start + i)
            .where((e) => !used.contains(e))
            .toList()
          ..shuffle();
        if (choices.isEmpty) break;
        grid[r][c] = choices.first;
        colCounts[c]++;
      }
    }

    for (var c = 0; c < 9; c++) {
      final vals = <int>[];
      for (var r = 0; r < 3; r++) {
        final v = grid[r][c];
        if (v != null) vals.add(v);
      }
      vals.sort();
      var idx = 0;
      for (var r = 0; r < 3; r++) {
        if (grid[r][c] != null) {
          grid[r][c] = vals[idx++];
        }
      }
    }

    return TambolaTicket(grid);
  }
}

