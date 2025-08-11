import 'dart:convert';
import 'rarity.dart';

class Character {
  final String id;
  final String name;
  final Rarity rarity;
  final int maxHp;
  int currentHp;
  final int attack;
  final int defense;
  final String color;
  final String type;
  final String element;
  final String barcode;
  final int requiredLevel;
  final int maxActionPoints;
  int currentActionPoints;

  Character({
    required this.id,
    required this.name,
    required this.rarity,
    required this.maxHp,
    required this.currentHp,
    required this.attack,
    required this.defense,
    required this.color,
    required this.type,
    required this.element,
    required this.barcode,
    required this.requiredLevel,
    int? maxActionPoints,
    int? currentActionPoints,
  }) : maxActionPoints = maxActionPoints ?? 3,
       currentActionPoints = currentActionPoints ?? (maxActionPoints ?? 3);

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'rarity': rarity.toString(),
      'maxHp': maxHp,
      'currentHp': currentHp,
      'attack': attack,
      'defense': defense,
      'color': color,
      'type': type,
      'element': element,
      'barcode': barcode,
      'requiredLevel': requiredLevel,
      'maxActionPoints': maxActionPoints,
      'currentActionPoints': currentActionPoints,
    };
  }

  factory Character.fromJson(Map<String, dynamic> json) {
    return Character(
      id: json['id'],
      name: json['name'],
      rarity: Rarity.values.firstWhere((e) => e.toString() == json['rarity']),
      maxHp: json['maxHp'],
      currentHp: json['currentHp'],
      attack: json['attack'],
      defense: json['defense'],
      color: json['color'],
      type: json['type'],
      element: json['element'],
      barcode: json['barcode'],
      requiredLevel: json['requiredLevel'],
      maxActionPoints: json['maxActionPoints'] ?? 3,
      currentActionPoints: json['currentActionPoints'] ?? 3,
    );
  }

  void resetActionPoints() {
    currentActionPoints = maxActionPoints;
  }

  bool canPerformAction(String actionType) {
    final cost = getActionCost(actionType);
    return currentActionPoints >= cost;
  }

  int getActionCost(String actionType) {
    switch (actionType) {
      case 'heal':
        return 1;
      case 'attack':
        return 1;
      case 'strong_attack':
        return 2;
      case 'pass':
        return 0;
      default:
        return 1;
    }
  }

  void consumeActionPoints(String actionType) {
    final cost = getActionCost(actionType);
    currentActionPoints = (currentActionPoints - cost).clamp(
      0,
      maxActionPoints,
    );
  }
}
