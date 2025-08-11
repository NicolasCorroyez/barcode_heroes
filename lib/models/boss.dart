class Boss {
  final String id;
  final String name;
  final int maxHp;
  int currentHp;
  final int attack;
  final int defense;
  final int level;

  Boss({
    required this.id,
    required this.name,
    required this.maxHp,
    required this.currentHp,
    required this.attack,
    required this.defense,
    required this.level,
  });
}
