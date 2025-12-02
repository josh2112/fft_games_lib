import 'domino.dart';
import 'region.dart';

enum PuzzleDifficulty { easy, medium, hard }

class PlacedDomino {
  final Domino domino;
  final Cell cell;
  final int rotation;

  PlacedDomino(this.domino, this.cell, this.rotation);
}

class Puzzle {
  final FieldRegion field;
  final List<PlacedDomino> solution;
  late final List<Domino> dominoes;
  final List<ConstraintRegion> constraints;

  Puzzle({required this.field, required this.solution, required this.constraints}) {
    dominoes = solution.map((pd) => pd.domino).toList();
  }
}
