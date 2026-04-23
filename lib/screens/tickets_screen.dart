import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tambola_master_house/core/constants/player_sheet_prizes.dart';
import 'package:tambola_master_house/core/utils/responsive.dart';
import 'package:tambola_master_house/models/tambola_ticket.dart';
import 'package:tambola_master_house/providers/ticket_provider.dart';
import 'package:tambola_master_house/services/pdf_ticket_export_service.dart';
import 'package:tambola_master_house/services/interstitial_controller.dart';
import 'package:tambola_master_house/widgets/app_banner_ad.dart';
import 'package:tambola_master_house/widgets/neu_button.dart';
import 'package:tambola_master_house/widgets/neu_surface.dart';
import 'package:tambola_master_house/widgets/tambola_ticket_view.dart';

const _predefinedRuleBodies = <String, String>{
  'Early Five': 'First player to mark any 5 called numbers on a single ticket wins.',
  'Top Line': 'Complete the top row: all 5 numbers in row 1 must be marked.',
  'Middle Line': 'Complete the middle row: all 5 numbers in row 2 must be marked.',
  'Bottom Line': 'Complete the bottom row: all 5 numbers in row 3 must be marked.',
  'Four Corners': 'Mark the 4 corner cells of the ticket: top-left, top-right, bottom-left, bottom-right.',
  'King\'s Corner': 'A host-defined corner pattern. The host must announce the exact cells/pattern before the game starts.',
  'Queen\'s Corner': 'A second host-defined corner pattern (different from King\'s Corner). Announce the exact pattern before start.',
  'Center Number': 'Mark the middle cell of the ticket (the center position). Confirm the exact center cell with the host if needed.',
  'Full House': 'First player to mark all 15 numbers on a single ticket wins Full House.',
  'Full House 2': 'Second player to mark all 15 numbers on a single ticket wins Full House 2.',
  'Mega House': 'Jackpot round. The host announces the exact winning condition before the game starts.',
};

class TicketsScreen extends StatefulWidget {
  const TicketsScreen({super.key});

  @override
  State<TicketsScreen> createState() => _TicketsScreenState();
}

class _TicketsScreenState extends State<TicketsScreen> {
  final ScreenshotController _screenshot = ScreenshotController();

  Future<void> _saveImage() async {
    final w = math.min(MediaQuery.of(context).size.width, 720.0);
    final bytes = await _screenshot.captureFromLongWidget(
      _buildExportWidget(context),
      context: context,
      pixelRatio: 2.5,
      delay: const Duration(milliseconds: 400),
      constraints: BoxConstraints.tightFor(width: w),
    );
    await Gal.putImageBytes(bytes);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sheet saved to gallery')),
    );
  }

  Future<void> _shareImage() async {
    final w = math.min(MediaQuery.of(context).size.width, 720.0);
    final bytes = await _screenshot.captureFromLongWidget(
      _buildExportWidget(context),
      context: context,
      pixelRatio: 2.5,
      delay: const Duration(milliseconds: 400),
      constraints: BoxConstraints.tightFor(width: w),
    );
    final dir = await getTemporaryDirectory();
    final file = await File('${dir.path}/tambola_player_sheet.png').create();
    await file.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        text: 'Tambola player sheet',
      ),
    );
  }

  Widget _buildExportWidget(BuildContext context) {
    final ticketProvider = context.read<TicketProvider>();
    final pair = ticketProvider.currentPair;
    final includeRules = ticketProvider.includeRulesOnSheet;
    final sheetPrizeIndices = includeRules ? ticketProvider.pdfPrizeIndices : <int>{};
    final includedCustomRules = includeRules ? ticketProvider.includedCustomRules : <CustomHostRule>[];

    final w = math.min(MediaQuery.of(context).size.width, 720.0);
    const pad = 24.0;
    const ticketChrome = 16.0;
    final innerW = w - pad * 2;
    final maxGridW = innerW - ticketChrome;
    // Floor cell size so 9 * cell never exceeds inner grid width (avoids sub-pixel right overflow).
    final cell = (maxGridW / 9).floorToDouble().clamp(14.0, 44.0);
    final ticketW = cell * 9 + ticketChrome;
    final ticketH = cell * 3 + ticketChrome;

    return Theme(
      data: Theme.of(context),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Material(
          color: Theme.of(context).colorScheme.surface,
          child: Container(
            color: Theme.of(context).colorScheme.surface,
            padding: const EdgeInsets.all(pad),
            width: w,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: innerW,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _ticketLabel(context, 'Ticket 1'),
                      SizedBox(
                        width: ticketW,
                        height: ticketH,
                        child: TambolaTicketView(
                          ticket: pair[0],
                          squareCells: true,
                          cellExtent: cell,
                          flat: true,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _ticketLabel(context, 'Ticket 2'),
                      SizedBox(
                        width: ticketW,
                        height: ticketH,
                        child: TambolaTicketView(
                          ticket: pair[1],
                          squareCells: true,
                          cellExtent: cell,
                          flat: true,
                        ),
                      ),
                    ],
                  ),
                ),
                if (includeRules &&
                    (sheetPrizeIndices.isNotEmpty || includedCustomRules.isNotEmpty)) ...[
                  const SizedBox(height: 32),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Winning Rules',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: innerW,
                    child: _RulesListForCapture(
                      prizeIndices: sheetPrizeIndices,
                      customRules: includedCustomRules,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _ticketLabel(BuildContext context, String label) {
    return SizedBox(
      height: 20.0,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
              ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ticketProvider = context.watch<TicketProvider>();
    final pair = ticketProvider.currentPair;
    final hasPair = pair.length == 2;
    final sheetPrizeIndices = ticketProvider.includeRulesOnSheet
        ? ticketProvider.pdfPrizeIndices
        : <int>{};
    final includedCustomRuleTitles = ticketProvider.includeRulesOnSheet
        ? ticketProvider.includedCustomRules.map((r) => r.title).toList(growable: false)
        : <String>[];
    final includedCustomRuleBodies = ticketProvider.includeRulesOnSheet
        ? ticketProvider.includedCustomRules
            .map((r) => r.body)
            .toList(growable: false)
        : <String>[];

    return Padding(
      padding: pagePadding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!hasPair) ...[
                    const _EmptyTicketHint(),
                    const SizedBox(height: 12),
                    const Center(child: AppBannerAd()),
                  ] else ...[
                    _PlayerSheetCapture(
                      pair: pair,
                    ),
                    const SizedBox(height: 12),
                    const Center(child: AppBannerAd()),
                    const SizedBox(height: 12),
                    NeuSurface(
                      style: NeuStyle.raised,
                      borderRadius: BorderRadius.circular(16),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      child: SwitchListTile(
                        title: const Text('Include rules'),
                        subtitle: Text(
                          'Selected lines apply to PDF; tickets only in preview & gallery image',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.65),
                              ),
                        ),
                        value: ticketProvider.includeRulesOnSheet,
                        onChanged: (v) =>
                            ticketProvider.setIncludeRulesOnSheet(v),
                      ),
                    ),
                    if (ticketProvider.includeRulesOnSheet) ...[
                      const SizedBox(height: 12),
                      const _PrizePdfPickerCard(),
                    ],
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Tooltip(
                  message: 'Generate',
                  child: NeuButton(
                    label: 'Generate',
                    icon: Icons.auto_awesome,
                    iconOnly: true,
                    expanded: true,
                    onPressed: () {
                      context.read<TicketProvider>().generatePair();
                      context
                          .read<InterstitialController>()
                          .registerEvent('tickets_generate');
                    },
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Tooltip(
                  message: 'Save to gallery',
                  child: NeuButton(
                    label: 'Download',
                    icon: Icons.download_rounded,
                    iconOnly: true,
                    expanded: true,
                    onPressed: !hasPair
                        ? null
                        : () async {
                            final interstitial =
                                context.read<InterstitialController>();
                            await _saveImage();
                            if (!mounted) return;
                            interstitial.registerEvent('tickets_save');
                          },
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Tooltip(
                  message: 'Share',
                  child: NeuButton(
                    label: 'Share',
                    icon: Icons.ios_share,
                    iconOnly: true,
                    expanded: true,
                    onPressed: !hasPair
                        ? null
                        : () async {
                            final interstitial =
                                context.read<InterstitialController>();
                            await _shareImage();
                            if (!mounted) return;
                            interstitial.registerEvent('tickets_share');
                          },
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Tooltip(
                  message: 'PDF',
                  child: NeuButton(
                    label: 'PDF',
                    icon: Icons.picture_as_pdf,
                    iconOnly: true,
                    expanded: true,
                    onPressed: !hasPair
                        ? null
                        : () async {
                            final interstitial =
                                context.read<InterstitialController>();
                            await PdfTicketExportService.sharePlayerSheetPdf(
                              tickets: pair,
                              playerName: ticketProvider.playerName,
                              prizeIndices: sheetPrizeIndices,
                              customRuleTitles: includedCustomRuleTitles,
                              customRuleBodies: includedCustomRuleBodies,
                            );
                            if (!mounted) return;
                            interstitial.registerEvent('tickets_pdf');
                          },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyTicketHint extends StatelessWidget {
  const _EmptyTicketHint();

  @override
  Widget build(BuildContext context) {
    return NeuSurface(
      style: NeuStyle.pressed,
      borderRadius: BorderRadius.circular(18),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Text(
        'Tap Generate for a new pair of tickets. Turn on Include rules to choose which lines are included when you export PDF.',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          height: 1.35,
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
        ),
      ),
    );
  }
}

class _PrizePdfPickerCard extends StatelessWidget {
  const _PrizePdfPickerCard();

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TicketProvider>();
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final mainLen = PlayerSheetPrizes.mainPrizes.length;

    return NeuSurface(
      style: NeuStyle.raised,
      borderRadius: BorderRadius.circular(16),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Prize lines (PDF)',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'Uncheck any line you do not want on the PDF.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: onSurface.withValues(alpha: 0.72),
                  height: 1.3,
                ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 0,
            children: [
              TextButton(
                onPressed: p.includeAllPrizesInPdf,
                child: const Text('Select all'),
              ),
              TextButton(
                onPressed: p.clearPrizesFromPdf,
                child: const Text('Clear all'),
              ),
            ],
          ),
          const SizedBox(height: 4),
          for (var i = 0; i < PlayerSheetPrizes.mainPrizes.length; i++)
            _predefinedRuleCheckboxTile(
              context: context,
              p: p,
              index: i,
              displayNumber: i + 1,
              title: PlayerSheetPrizes.allPrizes[i],
              body: _predefinedRuleBodies[PlayerSheetPrizes.allPrizes[i]] ?? '',
              onSurface: onSurface,
            ),
          const SizedBox(height: 6),
          Text(
            'Full houses & Mega house',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 4),
          for (var k = 0; k < PlayerSheetPrizes.fullHousePrizes.length; k++)
            _predefinedRuleCheckboxTile(
              context: context,
              p: p,
              index: mainLen + k,
              displayNumber: mainLen + k + 1,
              title: PlayerSheetPrizes.allPrizes[mainLen + k],
              body: _predefinedRuleBodies[PlayerSheetPrizes.allPrizes[mainLen + k]] ?? '',
              onSurface: onSurface,
            ),
          if (p.customRules.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'Custom rules',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 4),
            for (var j = 0; j < p.customRules.length; j++)
              _customRuleCheckboxTile(
                context: context,
                p: p,
                rule: p.customRules[j],
                displayNumber: PlayerSheetPrizes.allPrizes.length + j + 1,
                onSurface: onSurface,
              ),
          ],
        ],
      ),
    );
  }
}

Widget _predefinedRuleCheckboxTile({
  required BuildContext context,
  required TicketProvider p,
  required int index,
  required int displayNumber,
  required String title,
  required String body,
  required Color onSurface,
}) {
  return CheckboxTheme(
    data: CheckboxThemeData(
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    child: CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      dense: true,
      value: p.isPrizeIncludedInPdf(index),
      onChanged: (v) => p.setPrizeIncludedInPdf(index, v ?? false),
      title: Text(
        '$displayNumber. $title',
        style: TextStyle(
          fontSize: 13,
          height: 1.35,
          color: onSurface.withValues(alpha: 0.92),
        ),
      ),
      subtitle: body.trim().isEmpty
          ? null
          : Text(
              body,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.0,
                height: 1.25,
                color: onSurface.withValues(alpha: 0.66),
              ),
            ),
    ),
  );
}

Widget _customRuleCheckboxTile({
  required BuildContext context,
  required TicketProvider p,
  required CustomHostRule rule,
  required int displayNumber,
  required Color onSurface,
}) {
  return CheckboxTheme(
    data: CheckboxThemeData(
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    child: CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      dense: true,
      value: p.isCustomRuleIncluded(rule.id),
      onChanged: (v) => p.setCustomRuleIncluded(rule.id, v ?? false),
      title: Text(
        '$displayNumber. ${rule.title}',
        style: TextStyle(
          fontSize: 13,
          height: 1.35,
          color: onSurface.withValues(alpha: 0.92),
        ),
      ),
      subtitle: Text(
        rule.body,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 12.0,
          height: 1.25,
          color: onSurface.withValues(alpha: 0.66),
        ),
      ),
    ),
  );
}

/// Stacked tickets only (rules are edited in the checklist below).
class _PlayerSheetCapture extends StatelessWidget {
  const _PlayerSheetCapture({
    required this.pair,
  });

  final List<TambolaTicket> pair;

  static const _pad = 14.0;
  static const _gap = 10.0;
  static const _ticketCaptionH = 20.0;
  static const _ticketChrome = 16.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = math.min(c.maxWidth, 720.0);
        final innerW = w - _pad * 2;
        final maxGridW = innerW - _ticketChrome;
        final cell = (maxGridW / 9).floorToDouble().clamp(14.0, 44.0);
        final ticketW = cell * 9 + _ticketChrome;
        final ticketH = cell * 3 + _ticketChrome;

        return Align(
          alignment: Alignment.topCenter,
          child: NeuSurface(
            style: NeuStyle.raised,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(_pad),
              child: SizedBox(
                width: innerW,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: innerW,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          _ticketLabel(context, 'Ticket 1'),
                          SizedBox(
                            width: ticketW,
                            height: ticketH,
                            child: TambolaTicketView(
                              ticket: pair[0],
                              squareCells: true,
                              cellExtent: cell,
                            ),
                          ),
                          SizedBox(height: _gap),
                          _ticketLabel(context, 'Ticket 2'),
                          SizedBox(
                            width: ticketW,
                            height: ticketH,
                            child: TambolaTicketView(
                              ticket: pair[1],
                              squareCells: true,
                              cellExtent: cell,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _ticketLabel(BuildContext context, String label) {
    return SizedBox(
      height: _ticketCaptionH,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
              ),
        ),
      ),
    );
  }
}

class _RulesListForCapture extends StatelessWidget {
  const _RulesListForCapture({
    required this.prizeIndices,
    required this.customRules,
  });

  final Set<int> prizeIndices;
  final List<CustomHostRule> customRules;

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    
    final rules = <Widget>[];
    
    for (var i = 0; i < PlayerSheetPrizes.allPrizes.length; i++) {
      if (prizeIndices.contains(i)) {
        final title = PlayerSheetPrizes.allPrizes[i];
        final body = _predefinedRuleBodies[title] ?? '';
        rules.add(_ruleItem(context, title, body, onSurface));
      }
    }
    
    for (final rule in customRules) {
      rules.add(_ruleItem(context, rule.title, rule.body, onSurface));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: rules,
    );
  }

  Widget _ruleItem(BuildContext context, String title, String body, Color onSurface) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '• ',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: onSurface,
            ),
          ),
          Expanded(
            child: RichText(
              softWrap: true,
              text: TextSpan(
                style: TextStyle(
                  fontSize: 11,
                  height: 1.3,
                  color: onSurface.withValues(alpha: 0.8),
                ),
                children: [
                  TextSpan(
                    text: '$title: ',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: onSurface,
                    ),
                  ),
                  TextSpan(text: body),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
