import 'package:defender/storages/models/base_model.dart';

class Character extends BaseModel {
  final int id;
  final String name;
  final String characterClass;
  final int level;
  final int health;
  final int mana;
  final int attack;
  final int defense;
  final int speed;
  final int experience;
  final DateTime? lastPlayed;
  final bool created;

  Character({
    required this.id,
    required this.name,
    required this.characterClass,
    required this.level,
    required this.health,
    required this.mana,
    required this.attack,
    required this.defense,
    required this.speed,
    required this.experience,
    this.lastPlayed,
    this.created = false,
  });

  factory Character.fromJson(Map<String, dynamic> json) {
    return Character(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      characterClass: json['class'] ?? json['characterClass'] ?? 'Warrior',
      level: json['level'] ?? 1,
      health: json['health'] ?? 100,
      mana: json['mana'] ?? 50,
      attack: json['attack'] ?? 10,
      defense: json['defense'] ?? 5,
      speed: json['speed'] ?? 8,
      experience: json['experience'] ?? 0,
      lastPlayed: json['lastPlayed'] != null 
        ? DateTime.tryParse(json['lastPlayed']) 
        : null,
      created: json['created'] ?? false,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'class': characterClass,
      'level': level,
      'health': health,
      'mana': mana,
      'attack': attack,
      'defense': defense,
      'speed': speed,
      'experience': experience,
      'lastPlayed': lastPlayed?.toIso8601String(),
      'created': created,
    };
  }

  Character copyWith({
    int? id,
    String? name,
    String? characterClass,
    int? level,
    int? health,
    int? mana,
    int? attack,
    int? defense,
    int? speed,
    int? experience,
    DateTime? lastPlayed,
    bool? created,
  }) {
    return Character(
      id: id ?? this.id,
      name: name ?? this.name,
      characterClass: characterClass ?? this.characterClass,
      level: level ?? this.level,
      health: health ?? this.health,
      mana: mana ?? this.mana,
      attack: attack ?? this.attack,
      defense: defense ?? this.defense,
      speed: speed ?? this.speed,
      experience: experience ?? this.experience,
      lastPlayed: lastPlayed ?? this.lastPlayed,
      created: created ?? this.created,
    );
  }

  @override
  String toString() {
    return 'Character(id: $id, name: $name, class: $characterClass, level: $level)';
  }
}