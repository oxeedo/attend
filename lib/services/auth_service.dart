import 'package:flutter/foundation.dart';
import '../models/user.dart';
import 'api_service.dart';

// Login result class for typed responses
class LoginResult {
  final bool success;
  final User? user;
  final String? message;
  final String? token;

  LoginResult({
    required this.success,
    this.user,
    this.message,
    this.token,
  });

  @override
  String toString() => 
      'LoginResult(success: $success, user: $user, message: $message)';
}

class AuthService {
  // Login method
  static Future<LoginResult> login(String email, String password) async {
    try {
      debugPrint('🔁 Starting login for $email');
      
      final response = await ApiService.post('api/auth/login', body: {
        'email': email,
        'password': password,
      });
      
      debugPrint('🔬 ApiService.post /auth/login response: $response');
      debugPrint('🔬 ApiService.post /auth/login response.data: ${response.data}');
      
      if (response.success && response.data != null) {
        final responseData = response.data as Map<String, dynamic>;
        // Handle nested response structure: response.data.data contains user and token
        final data = responseData['data'] as Map<String, dynamic>? ?? responseData;
        final token = data['token'] as String?;
        final userData = data['user'] as Map<String, dynamic>?;
        
        if (token != null) {
          await ApiService.saveToken(token);
        }
        
        User? user;
        if (userData != null) {
          try {
            user = User.fromMap(userData);
          } catch (e) {
            debugPrint('Error parsing user data: $e');
          }
        }
        
        return LoginResult(
          success: true,
          user: user,
          message: responseData['message'] as String?,
          token: token,
        );
      } else {
        final message = response.data is Map 
            ? response.data['message'] as String? ?? 'Login failed'
            : 'Login failed';
        
        debugPrint('🔒 AuthService.login -> failure message: $message, data: ${response.data}');
        
        return LoginResult(
          success: false,
          message: message,
        );
      }
    } catch (e, st) {
      debugPrint('🔒 AuthService.login -> exception: $e\n$st');
      return LoginResult(
        success: false,
        message: 'Login failed: ${e.toString()}',
      );
    }
  }
  
  // Register method
  static Future<LoginResult> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    String? department,
    String? phoneNumber,
    String role = 'teacher',
  }) async {
    try {
      final response = await ApiService.post('api/auth/register', body: {
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'password': password,
        'department': department,
        'phoneNumber': phoneNumber,
        'role': role,
      });
      
      if (response.success && response.data != null) {
        final responseData = response.data as Map<String, dynamic>;
        // Handle nested response structure: response.data.data contains user and token
        final data = responseData['data'] as Map<String, dynamic>? ?? responseData;
        final token = data['token'] as String?;
        final userData = data['user'] as Map<String, dynamic>?;
        
        if (token != null) {
          await ApiService.saveToken(token);
        }
        
        User? user;
        if (userData != null) {
          try {
            user = User.fromMap(userData);
          } catch (e) {
            debugPrint('Error parsing user data: $e');
          }
        }
        
        return LoginResult(
          success: true,
          user: user,
          message: responseData['message'] as String?,
          token: token,
        );
      } else {
        final message = response.data is Map 
            ? response.data['message'] as String? ?? 'Registration failed'
            : 'Registration failed';
        
        return LoginResult(
          success: false,
          message: message,
        );
      }
    } catch (e) {
      return LoginResult(
        success: false,
        message: 'Registration failed: ${e.toString()}',
      );
    }
  }
  
  // Check if user is logged in
  static Future<bool> isLoggedIn() async {
    final token = await ApiService.getToken();
    return token != null && token.isNotEmpty;
  }
  
  // Get user profile
  static Future<User?> getProfile() async {
    try {
      final response = await ApiService.get('/auth/profile');
      
      if (response.success && response.data != null) {
        final userData = response.data['user'] as Map<String, dynamic>?;
        if (userData != null) {
          return User.fromMap(userData);
        }
      }
      return null;
    } catch (e) {
      debugPrint('Error getting profile: $e');
      return null;
    }
  }
  
  // Logout
  static Future<void> logout() async {
    await ApiService.removeToken();
  }
  
  // Update profile
  static Future<dynamic> updateProfile({
    String? firstName,
    String? lastName,
    String? department,
    String? phoneNumber,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (firstName != null) body['firstName'] = firstName;
      if (lastName != null) body['lastName'] = lastName;
      if (department != null) body['department'] = department;
      if (phoneNumber != null) body['phoneNumber'] = phoneNumber;
      
      final response = await ApiService.put('/auth/profile', body: body);
      
      return {
        'success': response.success,
        'user': response.data?['user'],
        'message': response.data?['message'],
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Update failed: ${e.toString()}',
      };
    }
  }
  
  // Change password
  static Future<dynamic> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final response = await ApiService.put('/auth/change-password', body: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      });
      
      return {
        'success': response.success,
        'message': response.data?['message'] ?? 
            (response.success ? 'Password changed successfully' : 'Password change failed'),
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Password change failed: ${e.toString()}',
      };
    }
  }
  
  // Forgot password
  static Future<dynamic> forgotPassword(String email) async {
    try {
      final response = await ApiService.post('/auth/forgot-password', body: {
        'email': email,
      });
      
      return {
        'success': response.success,
        'message': response.data?['message'] ?? 
            (response.success ? 'Password reset link sent' : 'Request failed'),
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Request failed: ${e.toString()}',
      };
    }
  }
  
  // Reset password
  static Future<dynamic> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    try {
      final response = await ApiService.post('/auth/reset-password', body: {
        'token': token,
        'newPassword': newPassword,
      });
      
      return {
        'success': response.success,
        'message': response.data?['message'] ?? 
            (response.success ? 'Password reset successfully' : 'Password reset failed'),
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Password reset failed: ${e.toString()}',
      };
    }
  }
}
