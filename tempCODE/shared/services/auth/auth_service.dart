import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../api/api_service.dart';
import '../api/api_endpoints.dart';
import 'models/user.dart';
import 'models/auth_state.dart';
import 'exceptions/auth_exception.dart';

class AuthService {
  // Dependencies
  final ApiService _apiService = ApiService();
  
  // Auth state stream controller
  final StreamController<AuthState> _authStateController = 
      StreamController<AuthState>.broadcast();
  
  // Current auth state
  AuthState _currentAuthState = AuthState.initial();
  
  // Private constructor for singleton
  AuthService._internal() {
    // Initialize by checking if user is already logged in
    _checkInitialAuthState();
  }
  
  // Singleton instance
  static final AuthService _instance = AuthService._internal();
  
  // Factory constructor
  factory AuthService() {
    return _instance;
  }
  
  // Public getters
  Stream<AuthState> get authStateChanges => _authStateController.stream;
  AuthState get currentAuthState => _currentAuthState;
  User? get currentUser => _currentAuthState.user;
  bool get isAuthenticated => _currentAuthState.isAuthenticated;
  String? get token => _currentAuthState.token;
  
  // Check if there's a saved auth session
  Future<void> _checkInitialAuthState() async {
    try {
      _updateAuthState(AuthState.loading());
      
      final prefs = await SharedPreferences.getInstance();
      final savedUserData = prefs.getString('user_data');
      final savedToken = prefs.getString('auth_token');
      
      if (savedUserData != null && savedToken != null) {
        final userData = jsonDecode(savedUserData);
        final user = User.fromMap(userData);
        
        _updateAuthState(AuthState.authenticated(user, savedToken));
      } else {
        _updateAuthState(AuthState.unauthenticated());
      }
    } catch (e) {
      _updateAuthState(AuthState.unauthenticated());
    }
  }
  
  // Login with email and password
  Future<User> login(String email, String password) async {
    try {
      _updateAuthState(AuthState.loading());
      
      final response = await _apiService.post(
        ApiEndpoints.login,
        body: {
          'email': email,
          'password': password,
        },
      );
      
      if (!response.success || response.data == null) {
        throw AuthException(response.error ?? 'Login failed');
      }
      
      final userData = response.data['user'];
      final token = response.data['token'];
      
      if (userData == null || token == null) {
        throw AuthException('Invalid response format');
      }
      
      final user = User.fromMap(userData);
      
      // Save auth data to local storage
      await _saveAuthData(user, token);
      
      _updateAuthState(AuthState.authenticated(user, token));
      return user;
    } catch (e) {
      final errorMessage = e is AuthException 
          ? e.message 
          : 'Login failed: ${e.toString()}';
      
      _updateAuthState(AuthState.error(errorMessage));
      throw AuthException(errorMessage);
    }
  }
  
  // Register a new user
  Future<User> register({
    required String email,
    required String password,
    String? displayName,
    bool isDriver = false,
  }) async {
    try {
      _updateAuthState(AuthState.loading());
      
      final response = await _apiService.post(
        ApiEndpoints.register,
        body: {
          'email': email,
          'password': password,
          'displayName': displayName,
          'isDriver': isDriver,
        },
      );
      
      if (!response.success || response.data == null) {
        throw AuthException(response.error ?? 'Registration failed');
      }
      
      final userData = response.data['user'];
      final token = response.data['token'];
      
      if (userData == null || token == null) {
        throw AuthException('Invalid response format');
      }
      
      final user = User.fromMap(userData);
      
      // Save auth data to local storage
      await _saveAuthData(user, token);
      
      _updateAuthState(AuthState.authenticated(user, token));
      return user;
    } catch (e) {
      final errorMessage = e is AuthException 
          ? e.message 
          : 'Registration failed: ${e.toString()}';
      
      _updateAuthState(AuthState.error(errorMessage));
      throw AuthException(errorMessage);
    }
  }
  
  // Logout the current user
  Future<void> logout() async {
    try {
      _updateAuthState(AuthState.loading());
      
      if (_currentAuthState.token != null) {
        // Call logout API endpoint if needed
        await _apiService.post(
          ApiEndpoints.logout,
          headers: {'Authorization': 'Bearer ${_currentAuthState.token}'},
        );
      }
      
      // Clear local storage
      await _clearAuthData();
      
      _updateAuthState(AuthState.unauthenticated());
    } catch (e) {
      // Even if API call fails, we should still clear local data
      await _clearAuthData();
      _updateAuthState(AuthState.unauthenticated());
    }
  }
  
  // Refresh user profile
  Future<User> refreshUserProfile() async {
    try {
      if (!isAuthenticated) {
        throw AuthException('User is not authenticated');
      }
      
      final response = await _apiService.get(
        '${ApiEndpoints.baseUrl}/user/profile',
        headers: {'Authorization': 'Bearer ${_currentAuthState.token}'},
      );
      
      if (!response.success || response.data == null) {
        throw AuthException(response.error ?? 'Failed to refresh profile');
      }
      
      final userData = response.data;
      final user = User.fromMap(userData);
      
      // Update user data in local storage
      await _updateUserData(user);
      
      _updateAuthState(_currentAuthState.copyWith(user: user));
      return user;
    } catch (e) {
      final errorMessage = e is AuthException 
          ? e.message 
          : 'Failed to refresh profile: ${e.toString()}';
      
      _updateAuthState(_currentAuthState.copyWith(
        error: errorMessage,
      ));
      throw AuthException(errorMessage);
    }
  }
  
  // Save auth data to local storage
  Future<void> _saveAuthData(User user, String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_data', jsonEncode(user.toMap()));
      await prefs.setString('auth_token', token);
    } catch (e) {
      debugPrint('Error saving auth data: ${e.toString()}');
    }
  }
  
  // Update user data in local storage
  Future<void> _updateUserData(User user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_data', jsonEncode(user.toMap()));
    } catch (e) {
      debugPrint('Error updating user data: ${e.toString()}');
    }
  }
  
  // Clear auth data from local storage
  Future<void> _clearAuthData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user_data');
      await prefs.remove('auth_token');
    } catch (e) {
      debugPrint('Error clearing auth data: ${e.toString()}');
    }
  }
  
  // Update auth state and notify listeners
  void _updateAuthState(AuthState newState) {
    _currentAuthState = newState;
    _authStateController.add(newState);
  }
  
  // Dispose resources
  void dispose() {
    _authStateController.close();
  }
}