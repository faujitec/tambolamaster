import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import 'package:tambola_master_house/core/constants/player_sheet_prizes.dart';
import 'package:tambola_master_house/models/tambola_ticket.dart';

class PdfTicketExportService {
  static Future<void> sharePlayerSheetPdf({
    required List<TambolaTicket> tickets,
    required String playerName,
    required Set<int> prizeIndices,
    List<String> customRuleTitles = const [],
    List<String> customRuleBodies = const [],
  }) async {
    if (tickets.length != 2) return;

    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(horizontal: 40, vertical: 36),
        build: (context) {
          final safePlayerName = _pdfSafeText(playerName.trim());
          final list = <pw.Widget>[
            pw.Text(
              _pdfSafeText(PlayerSheetPrizes.sheetTitle),
              style: pw.TextStyle(
                fontSize: 22,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 10),
            pw.Text(
              'Player: ${safePlayerName.isEmpty ? '________________' : safePlayerName}',
              style: const pw.TextStyle(fontSize: 12),
            ),
            pw.SizedBox(height: 18),
            _pdfTicketBlock(tickets[0], 'Ticket 1'),
            pw.SizedBox(height: 14),
            _pdfTicketBlock(tickets[1], 'Ticket 2'),
          ];

          final prizeBox = _pdfPrizesBox(
            prizeIndices,
            customRuleTitles,
            customRuleBodies,
          );
          if (prizeBox != null) {
            list.add(pw.SizedBox(height: 20));
            list.add(prizeBox);
          }

          return list;
        },
      ),
    );

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/tambola_player_sheet.pdf');
    await file.writeAsBytes(await doc.save());
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        text: 'Tambola player sheet',
      ),
    );
  }

  static pw.Widget? _pdfPrizesBox(
    Set<int> indices,
    List<String> customRuleTitles,
    List<String> customRuleBodies,
  ) {
    if (indices.isEmpty && customRuleTitles.isEmpty && customRuleBodies.isEmpty) {
      return null;
    }

    final main = <int>[];
    final full = <int>[];
    for (final i in indices) {
      if (i < 0 || i >= PlayerSheetPrizes.allPrizes.length) continue;
      if (i < PlayerSheetPrizes.mainPrizes.length) {
        main.add(i);
      } else {
        full.add(i);
      }
    }
    main.sort();
    full.sort();
    if (main.isEmpty && full.isEmpty) return null;

    final body = <pw.Widget>[];

    if (main.isNotEmpty || full.isNotEmpty) {
      body.add(
        pw.Text(
          'Prizes',
          style: pw.TextStyle(
            fontSize: 13,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      );
      body.add(pw.SizedBox(height: 8));

      for (final i in main) {
        body.add(
          _pdfPrizeRow(
            i + 1,
            PlayerSheetPrizes.allPrizes[i],
            PlayerSheetPrizes.allPrizeBodies[i],
          ),
        );
      }

      if (full.isNotEmpty) {
        body.add(pw.SizedBox(height: main.isNotEmpty ? 10 : 6));
        body.add(
          pw.Text(
            'Full houses',
            style: pw.TextStyle(
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        );
        body.add(pw.SizedBox(height: 6));
        for (final i in full) {
          body.add(
            _pdfPrizeRow(
              i + 1,
              PlayerSheetPrizes.allPrizes[i],
              PlayerSheetPrizes.allPrizeBodies[i],
            ),
          );
        }
      }
    }

    if (customRuleTitles.isNotEmpty) {
      body.add(pw.SizedBox(height: body.isEmpty ? 0 : 14));
      body.add(
        pw.Text(
          'Custom rules',
          style: pw.TextStyle(
            fontSize: 11,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      );
      body.add(pw.SizedBox(height: 6));

      final base = PlayerSheetPrizes.allPrizes.length;
      for (var i = 0; i < customRuleTitles.length; i++) {
        final title = customRuleTitles[i];
        final desc = i < customRuleBodies.length ? customRuleBodies[i] : '';
        body.add(_pdfPrizeRow(base + i + 1, title, desc));
      }
    }

    return pw.Container(
      width: double.infinity,
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey600, width: 1),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      padding: const pw.EdgeInsets.fromLTRB(12, 12, 12, 14),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: body,
      ),
    );
  }

  static pw.Widget _pdfPrizeRow(
    int displayNumber,
    String title,
    String description,
  ) {
    final safeTitle = _pdfSafeText(title);
    final safeDescription = _pdfSafeText(description.trim());
    final text = safeDescription.isEmpty
        ? safeTitle
        : '$safeTitle; $safeDescription';
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 5),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 22,
            child: pw.Text(
              '$displayNumber.',
              style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.Expanded(
            child: pw.Text(
              text,
              style: const pw.TextStyle(fontSize: 9.5, lineSpacing: 1.2),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _pdfTicketBlock(TambolaTicket t, String label) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          _pdfSafeText(label),
          style: pw.TextStyle(
            fontSize: 11,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.grey800,
          ),
        ),
        pw.SizedBox(height: 6),
        _pdfGrid(t),
      ],
    );
  }

  static pw.Widget _pdfGrid(TambolaTicket t) {
    // Original layout used flex columns; we additionally constrain the table
    // width so it doesn't stretch to fill the entire PDF page width.
    const cellH = 22.0;
    const gridW = cellH * 9;

    return pw.SizedBox(
      width: gridW,
      child: pw.Table(
        border: pw.TableBorder.all(color: PdfColors.grey700, width: 0.7),
        defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
        columnWidths: {
          for (var i = 0; i < 9; i++)
            i: const pw.FlexColumnWidth(),
        },
        children: [
          for (var r = 0; r < 3; r++)
            pw.TableRow(
              children: [
                for (var c = 0; c < 9; c++)
                  pw.Container(
                    height: cellH,
                    alignment: pw.Alignment.center,
                    padding: const pw.EdgeInsets.symmetric(horizontal: 2),
                    child: pw.Text(
                      t.grid[r][c]?.toString() ?? '',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  // Built-in Helvetica has limited Unicode coverage; normalize punctuation
  // and strip unsupported characters to avoid noisy runtime warnings.
  static String _pdfSafeText(String input) {
    if (input.isEmpty) return input;
    final normalized = input
        .replaceAll('—', '-')
        .replaceAll('–', '-')
        .replaceAll('’', "'")
        .replaceAll('‘', "'")
        .replaceAll('“', '"')
        .replaceAll('”', '"')
        .replaceAll('…', '...');
    return normalized.replaceAll(RegExp(r'[^\x20-\x7E\n\r\t]'), '');
  }
}
