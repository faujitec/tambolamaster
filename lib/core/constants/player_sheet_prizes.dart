/// Neutral prize copy for the two-ticket player sheet (UI + PDF).
abstract final class PlayerSheetPrizes {
  static const sheetTitle = 'Tambola Master';

  static const mainPrizes = <String>[
    'Early Five',
    'Top Line',
    'Middle Line',
    'Bottom Line',
    'Four Corners',
    'King\'s Corner',
    'Queen\'s Corner',
    'Center Number',
  ];

  static const mainPrizeBodies = <String>[
    'First player to mark any 5 called numbers on a single ticket wins.',
    'Complete the top row: all 5 numbers in row 1 must be marked.',
    'Complete the middle row: all 5 numbers in row 2 must be marked.',
    'Complete the bottom row: all 5 numbers in row 3 must be marked.',
    'Mark the 4 corner cells of the ticket: top-left, top-right, bottom-left, bottom-right.',
    'A host-defined corner pattern. The host must announce the exact cells/pattern before the game starts.',
    'A second host-defined corner pattern (different from King\'s Corner). Announce the exact pattern before start.',
    'Mark the middle cell of the ticket (the center position). Confirm the exact center cell with the host if needed.',
  ];

  static const fullHousePrizes = <String>[
    'Full House',
    'Full House 2',
    'Mega House',
  ];

  static const fullHousePrizeBodies = <String>[
    'First player to mark all 15 numbers on a single ticket wins Full House.',
    'Second player to mark all 15 numbers on a single ticket wins Full House 2.',
    'Jackpot round. The host announces the exact winning condition before the game starts.',
  ];

  static List<String> get allPrizes => [...mainPrizes, ...fullHousePrizes];

  static List<String> get allPrizeBodies =>
      [...mainPrizeBodies, ...fullHousePrizeBodies];
}
