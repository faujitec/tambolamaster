class TambolaTicket {
  TambolaTicket(this.grid);

  final List<List<int?>> grid; // 3 x 9

  int get filledCount => grid.expand((r) => r).whereType<int>().length;
}

