class ApiConfig {
  // Change this to your production URL when deploying
  static const String baseUrl = 'http://localhost:8080/api';
  
  // API endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String locations = '/v1/locations';
  static const String incidents = '/v1/incidents';
  static const String alerts = '/v1/alerts';
  static const String nearbyLocations = '/v1/locations/nearby';
}