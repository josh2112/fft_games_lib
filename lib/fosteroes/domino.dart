class Domino {
  final int id, side1, side2;

  Domino(this.id, this.side1, this.side2);

  @override
  operator ==(Object other) => other is Domino && other.id == id;

  @override
  int get hashCode => id;

  @override
  String toString() => "$side1/$side2";
}
