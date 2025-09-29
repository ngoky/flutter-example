import 'dart:convert';

void main() {
  // Test JWT parsing with a sample token
  testJwtParsing();
}

void testJwtParsing() {
  // Sample JWT token (this is just for testing - in real app it comes from API)
  final sampleToken = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkpvaG4gRG9lIiwicm9sZSI6ImFkbWluIiwiaWF0IjoxNTE2MjM5MDIyfQ.SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c';
  
  print('🔍 Testing JWT parsing with sample token...');
  print('Token: ${sampleToken.substring(0, 50)}...');
  
  try {
    // JWT tokens have 3 parts separated by dots
    final parts = sampleToken.split('.');
    if (parts.length != 3) {
      print('❌ Invalid JWT format - expected 3 parts, got ${parts.length}');
      return;
    }

    // Decode the payload (second part)
    final payload = parts[1];
    
    // Add padding if needed for base64 decoding
    final paddedPayload = payload + '=' * (4 - payload.length % 4);
    
    // Decode base64
    final decodedBytes = base64Url.decode(paddedPayload);
    final decodedString = utf8.decode(decodedBytes);
    
    print('🔍 JWT Payload: $decodedString');
    
    // Parse JSON
    final payloadJson = jsonDecode(decodedString) as Map<String, dynamic>;
    print('🔍 JWT Payload JSON: $payloadJson');
    
    // Extract role from various possible fields
    final role = payloadJson['role'] ?? 
                 payloadJson['userRole'] ?? 
                 payloadJson['user_role'] ?? 
                 payloadJson['permissions']?['role'] ??
                 payloadJson['claims']?['role'];
    
    if (role != null) {
      print('✅ JWT Role extracted: $role');
    } else {
      print('⚠️ No role found in JWT token');
    }
  } catch (e) {
    print('❌ Error parsing JWT token: $e');
  }
}
