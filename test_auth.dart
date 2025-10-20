import 'dart:io';
import 'lib/services/auth_service.dart';

void main() async {
  print('🧪 Testing AuthService...');
  
  try {
    // Test login with sample credentials
    final result = await AuthService.login('gabrino4two@gmail.com', 'testpassword');
    
    print('📊 Login result:');
    print('  - Success: ${result.success}');
    print('  - Message: ${result.message}');
    print('  - User: ${result.user}');
    print('  - Token: ${result.token != null ? 'Present' : 'Null'}');
    
    if (!result.success) {
      print('⚠️ Login failed as expected - this is normal if server isn\'t running');
    }
  } catch (e, st) {
    print('❌ Test failed with exception: $e');
    print('Stack trace: $st');
  }
  
  print('✅ Test completed');
  exit(0);
}