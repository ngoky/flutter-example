import 'package:flutter/material.dart';
import 'package:defender/services/socket.dart';
import 'package:defender/storages/share_prefences.dart';

/// Simple demo screen showing basic app functionality
class DemoScreen extends StatefulWidget {
  final int characterId;
  
  const DemoScreen({
    super.key,
    required this.characterId,
  });
  
  @override
  State<DemoScreen> createState() => _DemoScreenState();
}

class _DemoScreenState extends State<DemoScreen> {
  final SocketService _socketService = SocketService.instance;
  
  String _connectionStatus = 'Disconnected';
  String _lastMessage = 'No messages yet';
  int _messageCount = 0;
  
  @override
  void initState() {
    super.initState();
    _initializeDemo();
  }
  
  Future<void> _initializeDemo() async {
    // Initialize shared preferences
    await SharedPreferencesService.init();
    
    // Set up socket connection
    _socketService.onConnect = () {
      setState(() {
        _connectionStatus = 'Connected';
      });
    };
    
    _socketService.onDisconnect = () {
      setState(() {
        _connectionStatus = 'Disconnected';
      });
    };
    
    _socketService.onMessage = (message) {
      setState(() {
        _lastMessage = message;
        _messageCount++;
      });
    };
    
    // Connect to demo server
    await _socketService.connect('ws://localhost:3000');
  }
  
  @override
  void dispose() {
    _socketService.disconnect();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Demo App - Character ${widget.characterId}'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Connection Status Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Socket Connection',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          _connectionStatus == 'Connected' 
                            ? Icons.check_circle 
                            : Icons.error,
                          color: _connectionStatus == 'Connected' 
                            ? Colors.green 
                            : Colors.red,
                        ),
                        const SizedBox(width: 8),
                        Text(_connectionStatus),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Message Statistics Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Message Statistics',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text('Messages received: $_messageCount'),
                    const SizedBox(height: 8),
                    Text('Last message: $_lastMessage'),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Demo Actions Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Demo Actions',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        ElevatedButton(
                          onPressed: _connectionStatus == 'Connected' 
                            ? _sendTestMessage 
                            : null,
                          child: const Text('Send Test Message'),
                        ),
                        const SizedBox(width: 16),
                        ElevatedButton(
                          onPressed: _saveDemoData,
                          child: const Text('Save Demo Data'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _loadDemoData,
                      child: const Text('Load Demo Data'),
                    ),
                  ],
                ),
              ),
            ),
            
            const Spacer(),
            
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
                    const SizedBox(height: 8),
                    Text('Character ID: ${widget.characterId}'),
                    Text('App Version: 1.0.0+1'),
                    Text('Demo Mode: Active'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  void _sendTestMessage() {
    _socketService.sendMessage('Hello from Flutter Demo App!');
  }
  
  Future<void> _saveDemoData() async {
    await SharedPreferencesService.setString('demo_key', 'Demo data saved at ${DateTime.now()}');
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Demo data saved!')),
    );
  }
  
  Future<void> _loadDemoData() async {
    final data = await SharedPreferencesService.getString('demo_key');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Loaded: ${data ?? 'No data found'}')),
    );
  }
}
