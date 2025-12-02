import 'dart:collection';

import 'constraint.dart';
import 'domino.dart';
import 'puzzle.dart';
import 'region.dart';

// TODO: Gets stuck on some hard puzzles

class _SolveState {
  // Filled cells
  final Map<Cell, int> filled;
  // Unfilled edges
  final List<(Cell, Cell)> edges;
  // Remaining dominoes
  final Set<Domino> dominoes;

  _SolveState(this.filled, this.edges, this.dominoes);
}

/// Returns whether or not the constraint is viable (i.e. satisfied or still possible to satisfy).
/// TODO: Take into account remaining dominoes too!
bool _isConstraintViable(
  List<Cell> cells,
  Constraint constraint,
  Map<Cell, int> cellContents,
  Set<Domino> remainingDominoes,
) {
  final values = cellContents.entries.where((e) => cells.contains(e.key)).map((e) => e.value).toList();
  return values.length != cells.length || constraint.check(values);
}

Map<Cell, int>? solve(Puzzle p) {
  // Treat the playing field as a graph and store the list of edges. This way we don't have to care about horizontal/
  // vertical. Only look right and down so we don't duplicate edges.
  final allEdges = <(Cell, Cell)>[];
  for (final c in p.field.cells) {
    for (final c2 in [c.right, c.down]) {
      if (p.field.cells.contains(c2)) {
        allEdges.add((c, c2));
      }
    }
  }

  // Constraints, keyed by list of cells
  final constraints = {for (final cr in p.constraints) cr.cells: cr.constraint};

  final states = Queue<_SolveState>.from([
    _SolveState({}, allEdges, {...p.dominoes}),
  ]);

  while (states.isNotEmpty) {
    final state = states.removeFirst();

    if (state.edges.isEmpty) {
      // Yay, we solved it
      return {for (final e in state.filled.entries) e.key: e.value};
    }

    // Ensure we don't cause an unfillable hole by always placing dominoes across the most isolated cells... or
    // "corneriest" corners... that is, the cells with fewest number of edges.
    final edgeCounts = <Cell, int>{};
    for (final (c1, c2) in state.edges) {
      edgeCounts[c1] = (edgeCounts[c1] ?? 0) + 1;
      edgeCounts[c2] = (edgeCounts[c2] ?? 0) + 1;
    }
    final corneriestCell = edgeCounts.entries.reduce((a, b) => a.value <= b.value ? a : b).key;

    // For each of this cell's edges, try each remaining domino, forward and reverse.
    for (final edge in state.edges.where((e) => e.$1 == corneriestCell || e.$2 == corneriestCell)) {
      // Remove all edges connecting to either of the cells in [edge]
      final edges = state.edges
          .where((e) => e.$1 != edge.$1 && e.$2 != edge.$1 && e.$1 != edge.$2 && e.$2 != edge.$2)
          .toList();
      for (final domino in state.dominoes) {
        final remainingDominoes = {...state.dominoes}..remove(domino);
        // Try this domino both ways
        for (final d in [domino, Domino(domino.id, domino.side2, domino.side1)]) {
          final pips = {...state.filled, edge.$1: d.side1, edge.$2: d.side2};
          // If we place [d] across [edge], are all constraints still viable?
          if (constraints.entries.every((e) => _isConstraintViable(e.key, e.value, pips, remainingDominoes))) {
            // Make & queue a new state with the placed domino
            states.add(_SolveState(pips, edges, remainingDominoes));
          }
        }
      }
    }
  }

  return null;
}
