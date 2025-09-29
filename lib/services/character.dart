import 'package:defender/storages/models/character.dart';

class CharacterService {
  // Demo data for testing
  static final List<Character> _demoCharacters = [
    Character(
      id: 1,
      name: 'Demo Warrior',
      level: 15,
      characterClass: 'Warrior',
      health: 150,
      mana: 50,
      attack: 25,
      defense: 20,
      speed: 10,
      experience: 1500,
    ),
    Character(
      id: 2,
      name: 'Demo Mage',
      level: 12,
      characterClass: 'Mage',
      health: 80,
      mana: 200,
      attack: 30,
      defense: 8,
      speed: 15,
      experience: 1200,
    ),
    Character(
      id: 3,
      name: 'Demo Archer',
      level: 18,
      characterClass: 'Archer',
      health: 120,
      mana: 80,
      attack: 35,
      defense: 12,
      speed: 25,
      experience: 2000,
    ),
  ];

  Future<List<Character>> getCharacters() async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Return demo characters
    return List.from(_demoCharacters);
  }

  Future<Character?> getCharacter(int id) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 300));
    
    try {
      return _demoCharacters.firstWhere((char) => char.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<Character> createCharacter({
    required String name,
    required String characterClass,
  }) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 800));
    
    final newCharacter = Character(
      id: DateTime.now().millisecondsSinceEpoch,
      name: name,
      level: 1,
      characterClass: characterClass,
      health: 100,
      mana: 50,
      attack: 10,
      defense: 5,
      speed: 8,
      experience: 0,
    );
    
    _demoCharacters.add(newCharacter);
    return newCharacter;
  }

  Future<bool> deleteCharacter(int id) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 400));
    
    try {
      _demoCharacters.removeWhere((char) => char.id == id);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<Character> updateCharacter(Character character) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 600));
    
    final index = _demoCharacters.indexWhere((char) => char.id == character.id);
    if (index != -1) {
      _demoCharacters[index] = character;
    }
    
    return character;
  }
}