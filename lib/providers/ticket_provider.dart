import 'package:flutter/foundation.dart';
import 'dart:math';
import 'package:tambola_master_house/core/constants/player_sheet_prizes.dart';
import 'package:tambola_master_house/models/tambola_ticket.dart';
import 'package:tambola_master_house/services/tambola_ticket_generator.dart';

class CustomHostRule {
  const CustomHostRule({
    required this.id,
    required this.title,
    required this.body,
  });

  final String id;
  final String title;
  final String body;
}

class TicketProvider extends ChangeNotifier {
  List<TambolaTicket> _currentPair = [];
  int _generatedCount = 0;
  String _playerName = '';
  bool _includeRulesOnSheet = false;
  Set<int> _pdfPrizeIndices = {
    for (var i = 0; i < PlayerSheetPrizes.allPrizes.length; i++) i,
  };

  final List<CustomHostRule> _customRules = [];
  final Set<String> _includedCustomRuleIds = {};

  List<TambolaTicket> get currentPair => List.unmodifiable(_currentPair);
  int get generatedCount => _generatedCount;
  String get playerName => _playerName;
  bool get includeRulesOnSheet => _includeRulesOnSheet;
  Set<int> get pdfPrizeIndices => Set.unmodifiable(_pdfPrizeIndices);

  List<CustomHostRule> get customRules => List.unmodifiable(_customRules);
  bool isCustomRuleIncluded(String id) => _includedCustomRuleIds.contains(id);
  List<CustomHostRule> get includedCustomRules =>
      _customRules.where((r) => _includedCustomRuleIds.contains(r.id)).toList(growable: false);

  bool isPrizeIncludedInPdf(int index) =>
      index >= 0 &&
      index < PlayerSheetPrizes.allPrizes.length &&
      _pdfPrizeIndices.contains(index);

  void setPlayerName(String value) {
    if (_playerName == value) return;
    _playerName = value;
    notifyListeners();
  }

  void setIncludeRulesOnSheet(bool value) {
    if (_includeRulesOnSheet == value) return;
    _includeRulesOnSheet = value;
    notifyListeners();
  }

  void setPrizeIncludedInPdf(int index, bool included) {
    if (index < 0 || index >= PlayerSheetPrizes.allPrizes.length) return;
    if (included) {
      if (_pdfPrizeIndices.add(index)) notifyListeners();
    } else {
      if (_pdfPrizeIndices.remove(index)) notifyListeners();
    }
  }

  void includeAllPrizesInPdf() {
    final next = <int>{
      for (var i = 0; i < PlayerSheetPrizes.allPrizes.length; i++) i,
    };
    if (_pdfPrizeIndices == next) return;
    _pdfPrizeIndices = next;

    // Also select all custom rules.
    _includedCustomRuleIds
      ..clear()
      ..addAll(_customRules.map((r) => r.id));
    notifyListeners();
  }

  void clearPrizesFromPdf() {
    if (_pdfPrizeIndices.isEmpty) return;
    _pdfPrizeIndices = {};
    _includedCustomRuleIds.clear();
    notifyListeners();
  }

  void generatePair() {
    _currentPair = [
      TambolaTicketGenerator.generate(),
      TambolaTicketGenerator.generate(),
    ];
    _generatedCount++;
    notifyListeners();
  }

  void addCustomRule({
    required String title,
    required String body,
    bool includedInPdf = false,
  }) {
    final cleanTitle = title.trim();
    final cleanBody = body.trim();
    if (cleanTitle.isEmpty || cleanBody.isEmpty) return;

    final id = '${DateTime.now().microsecondsSinceEpoch}_${Random().nextInt(1 << 20)}';
    _customRules.add(CustomHostRule(id: id, title: cleanTitle, body: cleanBody));
    if (includedInPdf) _includedCustomRuleIds.add(id);
    notifyListeners();
  }

  void setCustomRuleIncluded(String id, bool included) {
    final exists = _customRules.any((r) => r.id == id);
    if (!exists) return;

    final changed = included
        ? _includedCustomRuleIds.add(id)
        : _includedCustomRuleIds.remove(id);
    if (!changed) {
      // `add/remove` already handled; still early-return to avoid notify spam.
    }
    notifyListeners();
  }
}
