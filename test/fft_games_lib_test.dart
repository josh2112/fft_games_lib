import 'package:fft_games_lib/fosteroes/puzzle.dart';
import 'package:fft_games_lib/fosteroes/region.dart';
import 'package:fft_games_lib/fosteroes/solve.dart';
import 'package:test/test.dart';

import '../util/fosteroes.dart';

void main() {
  Puzzle p = puzzleFromSeed(1234);

  test('autogen constructs a playable puzzle', () {
    // Seed 1234 should generate a puzzle with 12 tiles (6 dominoes) and 3 constraints
    expect(p.field.cells.length, 12);
    expect(p.dominoes.length, 6);
    expect(p.constraints.length, 3);
  });

  test('solver solves the puzzle', () {
    final solution = solve(p);
    expect(solution?.length, 12);
    expect(solution![Cell(0, 1)], 4);
    expect(solution[Cell(3, 3)], 5);
  });
}
