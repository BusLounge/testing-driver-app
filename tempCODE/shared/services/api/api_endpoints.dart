class ApiEndpoints {
  // Base URL
  static const String baseUrl = 'http://65.1.92.174:8080/api';
  
  // Auth endpoints
  static const String login = '$baseUrl/auth/login';
  static const String register = '$baseUrl/auth/register';
  static const String logout = '$baseUrl/auth/logout';
  
  // Driver endpoints
  static const String driverStatus = '$baseUrl/driver/status';
  static const String tripHistory = '$baseUrl/driver/trips';
  
  // Passenger endpoints
  static const String bookTrip = '$baseUrl/passenger/book';
  static const String cancelTrip = '$baseUrl/passenger/cancel';
  
  // Map endpoints
  static const String nearbyDrivers = '$baseUrl/map/nearby-drivers';
}