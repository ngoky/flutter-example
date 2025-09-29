import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';

class SocketService {
  WebSocketChannel? _channel;
  Timer? _reconnectTimer;
  bool _isConnected = false;
  String _url = '';
  
  // Callbacks
  Function()? onConnect;
  Function()? onDisconnect;
  Function(String)? onMessage;
  Function(dynamic)? onError;
  
  // Private constructor for singleton
  SocketService._();
  
  static SocketService? _instance;
  
  static SocketService get instance {
    _instance ??= SocketService._();
    return _instance!;
  }
  
  bool get isConnected => _isConnected;
  
  Future<void> connect(String url) async {
    if (_isConnected) {
      print('Socket already connected');
      return;
    }
    
    try {
      _url = url;
      _channel = WebSocketChannel.connect(Uri.parse(url));
      
      // Listen for messages
      _channel!.stream.listen(
        (data) {
          final message = data.toString();
          print('Received: $message');
          onMessage?.call(message);
        },
        onError: (error) {
          print('Socket error: $error');
          _isConnected = false;
          onError?.call(error);
          _scheduleReconnect();
        },
        onDone: () {
          print('Socket connection closed');
          _isConnected = false;
          onDisconnect?.call();
          _scheduleReconnect();
        },
      );
      
      _isConnected = true;
      onConnect?.call();
      print('Socket connected to $url');
      
    } catch (e) {
      print('Failed to connect: $e');
      onError?.call(e);
      _scheduleReconnect();
    }
  }
  
  void sendMessage(String message) {
    if (!_isConnected || _channel == null) {
      print('Socket not connected, cannot send message');
      return;
    }
    
    try {
      _channel!.sink.add(message);
      print('Sent: $message');
    } catch (e) {
      print('Failed to send message: $e');
      onError?.call(e);
    }
  }
  
  void sendJson(Map<String, dynamic> data) {
    final jsonString = jsonEncode(data);
    sendMessage(jsonString);
  }
  
  void disconnect() {
    _reconnectTimer?.cancel();
    _channel?.sink.close();
    _isConnected = false;
    _channel = null;
    print('Socket disconnected');
  }
  
  void _scheduleReconnect() {
    if (_reconnectTimer?.isActive == true) return;
    
    _reconnectTimer = Timer(const Duration(seconds: 5), () {
      if (!_isConnected && _url.isNotEmpty) {
        print('Attempting to reconnect...');
        connect(_url);
      }
    });
  }
}
