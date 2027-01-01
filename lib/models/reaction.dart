/// The pictures used both as post awards and as group chat stickers. Stored by [name].
enum Reaction {
  sunflower('Sunflower'),
  hand('High five'),
  plane('Taking off'),
  completed('On target'),
  task('Knockout');

  const Reaction(this.label);

  final String label;

  String get asset => 'assets/icons/$name.png';

  static Reaction? byName(Object? name) => values.asNameMap()[name];
}
