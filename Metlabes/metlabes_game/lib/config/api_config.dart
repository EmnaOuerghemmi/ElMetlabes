class ApiConfig {
  // Base URL du backend
  // Changez cette URL selon votre environnement
  static const String baseUrl = 'http://192.168.100.2:3000/api';
  
  // Pour Android Emulator, utilisez: http://10.0.2.2:3000/api
  // Pour un appareil physique sur le même réseau: http://VOTRE_IP_LOCAL:3000/api
  // Pour production: https://votredomaine.com/api
  
  // Endpoints
  static const String auth = '/auth';
  static const String users = '/users';
  static const String categories = '/categories';
  static const String wordpacks = '/wordpacks';
  static const String games = '/games';
  static const String players = '/players';
  static const String admin = '/admin';
  
  // Timeout pour les requêtes HTTP
  static const Duration timeout = Duration(seconds: 30);
  
  // Headers communs
  static Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
  
  static Map<String, String> headersWithAuth(String token) => {
    ...headers,
    'Authorization': 'Bearer $token',
  };
}
