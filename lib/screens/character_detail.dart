import 'package:defender/storages/models/character.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CharacterDetailScreen extends StatefulWidget {
  final Character? character;

  const CharacterDetailScreen({super.key, required this.character});

  @override
  State<CharacterDetailScreen> createState() => _CharacterDetailScreenState();
}

class _CharacterDetailScreenState extends State<CharacterDetailScreen> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    if (widget.character == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Character Not Found'),
        ),
        body: const Center(
          child: Text('Character not found'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Character: ${widget.character!.name}'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Character Info Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Character Information',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 16),
                    _buildInfoRow('Name', widget.character!.name),
                    _buildInfoRow('ID', widget.character!.id.toString()),
                    _buildInfoRow('Level', widget.character!.level.toString()),
                    _buildInfoRow('Class', widget.character!.characterClass),
                    _buildInfoRow('Experience', widget.character!.experience.toString()),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Character Stats Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Character Stats',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 16),
                    _buildInfoRow('Health', widget.character!.health.toString()),
                    _buildInfoRow('Mana', widget.character!.mana.toString()),
                    _buildInfoRow('Attack', widget.character!.attack.toString()),
                    _buildInfoRow('Defense', widget.character!.defense.toString()),
                    _buildInfoRow('Speed', widget.character!.speed.toString()),
                  ],
                ),
              ),
            ),
            
            const Spacer(),
            
            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _playCharacter,
                    child: _isLoading 
                      ? const CircularProgressIndicator() 
                      : const Text('Play Character'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.go('/selection'),
                    child: const Text('Back to Selection'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$label:',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(value),
        ],
      ),
    );
  }
  
  Future<void> _playCharacter() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      // Simulate loading
      await Future.delayed(const Duration(seconds: 1));
      
      // Navigate to demo screen
      context.go('/demo/${widget.character!.id}');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
}