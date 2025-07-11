import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String baseUrl = "http://192.168.1.70:8080/api/auth";
  static const String _tokenKey = 'jwt_token';
  static const String _userKey = 'user_data';

  // Connexion
  static Future<Map<String, dynamic>> login(
    String email,
    String motDePasse,
  ) async {
    try {
      print('🔐 Tentative de connexion pour: $email');
      print('🌐 URL: $baseUrl/login');

      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({'email': email, 'motDePasse': motDePasse}),
      );

      print('📡 Status Code: ${response.statusCode}');
      print('📄 Response Body: ${response.body}');
      print('📋 Response Headers: ${response.headers}');

      if (response.statusCode == 200) {
        // Vérifier si la réponse est vide
        if (response.body.isEmpty) {
          print('❌ Réponse vide du serveur');
          return {
            'success': false,
            'message':
                'Réponse vide du serveur. Vérifiez la configuration de l\'API.',
          };
        }

        try {
          final jsonResponse = json.decode(response.body);
          print('✅ JSON décodé avec succès: $jsonResponse');

          // Gérer la structure ApiResponse si elle existe
          Map<String, dynamic> responseData;
          if (jsonResponse['success'] != null) {
            // Structure ApiResponse
            responseData = jsonResponse['data'] ?? jsonResponse;
            print('📊 Structure ApiResponse détectée');
          } else {
            // Structure directe
            responseData = jsonResponse;
            print('📊 Structure directe détectée');
          }

          final token = responseData['token'];
          final expiresIn = responseData['expiresIn'];
          final role = responseData['role'];

          if (token != null) {
            print('🔑 Token trouvé: ${token.substring(0, 20)}...');
            print('👤 Rôle détecté: $role');

            // Sauvegarder le token
            await saveToken(token);

            // Créer un objet utilisateur avec les informations disponibles
            Map<String, dynamic> userData = {
              'token': token,
              'expiresIn': expiresIn,
              'role': role,
              'email': email, // Email utilisé pour la connexion
            };

            // Sauvegarder les données utilisateur
            await saveUserData(userData);
            print('👤 Données utilisateur sauvegardées');

            return {
              'success': true,
              'token': token,
              'expiresIn': expiresIn,
              'role': role,
              'data': userData,
            };
          } else {
            print('❌ Token non trouvé dans la réponse');
            return {
              'success': false,
              'message': 'Token non trouvé dans la réponse du serveur',
            };
          }
        } catch (jsonError) {
          print('❌ Erreur de décodage JSON: $jsonError');
          print('📄 Contenu de la réponse: ${response.body}');
          return {
            'success': false,
            'message': 'Réponse du serveur malformée: $jsonError',
          };
        }
      } else {
        print('❌ Erreur HTTP: ${response.statusCode}');

        // Essayer de décoder le message d'erreur
        try {
          if (response.body.isNotEmpty) {
            final errorResponse = json.decode(response.body);
            return {
              'success': false,
              'message':
                  errorResponse['message'] ??
                  'Erreur de connexion (${response.statusCode})',
            };
          } else {
            return {
              'success': false,
              'message':
                  'Erreur de connexion (${response.statusCode}) - Réponse vide',
            };
          }
        } catch (e) {
          return {
            'success': false,
            'message':
                'Erreur de connexion (${response.statusCode}) - ${response.body}',
          };
        }
      }
    } catch (e) {
      print('❌ Exception lors de la connexion: $e');
      return {'success': false, 'message': 'Erreur de connexion: $e'};
    }
  }

  // Inscription
  static Future<Map<String, dynamic>> register({
    required String nom,
    required String prenom,
    required String cni,
    required String dateNaissance,
    required String email,
    required String motDePasse,
    required int numero,
    required String adresse,
    required String role,
  }) async {
    try {
      print('📝 Tentative d\'inscription pour: $email');
      print('🌐 URL: $baseUrl/register');

      final requestBody = {
        'nom': nom,
        'prenom': prenom,
        'cni': cni,
        'dateNaissance': dateNaissance,
        'email': email,
        'motDePasse': motDePasse,
        'numero': numero,
        'adresse': adresse,
        'role': role,
      };

      print('📤 Corps de la requête: $requestBody');

      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode(requestBody),
      );

      print('📡 Status Code: ${response.statusCode}');
      print('📄 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        // Vérifier si la réponse est vide
        if (response.body.isEmpty) {
          print('❌ Réponse vide du serveur');
          return {
            'success': false,
            'message':
                'Réponse vide du serveur. Vérifiez la configuration de l\'API.',
          };
        }

        try {
          final jsonResponse = json.decode(response.body);
          print('✅ JSON décodé avec succès: $jsonResponse');

          // Gérer la structure ApiResponse si elle existe
          Map<String, dynamic> responseData;
          if (jsonResponse['success'] != null) {
            // Structure ApiResponse
            responseData = jsonResponse['data'] ?? jsonResponse;
            print('📊 Structure ApiResponse détectée');
          } else {
            // Structure directe
            responseData = jsonResponse;
            print('📊 Structure directe détectée');
          }

          return {'success': true, 'data': responseData};
        } catch (jsonError) {
          print('❌ Erreur de décodage JSON: $jsonError');
          print('📄 Contenu de la réponse: ${response.body}');
          return {
            'success': false,
            'message': 'Réponse du serveur malformée: $jsonError',
          };
        }
      } else {
        print('❌ Erreur HTTP: ${response.statusCode}');

        // Essayer de décoder le message d'erreur
        try {
          if (response.body.isNotEmpty) {
            final errorResponse = json.decode(response.body);
            return {
              'success': false,
              'message':
                  errorResponse['message'] ??
                  'Erreur lors de l\'inscription (${response.statusCode})',
            };
          } else {
            return {
              'success': false,
              'message':
                  'Erreur lors de l\'inscription (${response.statusCode}) - Réponse vide',
            };
          }
        } catch (e) {
          return {
            'success': false,
            'message':
                'Erreur lors de l\'inscription (${response.statusCode}) - ${response.body}',
          };
        }
      }
    } catch (e) {
      print('❌ Exception lors de l\'inscription: $e');
      return {'success': false, 'message': 'Erreur lors de l\'inscription: $e'};
    }
  }

  // Sauvegarder le token JWT
  static Future<void> saveToken(String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
      print('💾 Token sauvegardé avec succès');
    } catch (e) {
      print('❌ Erreur lors de la sauvegarde du token: $e');
    }
  }

  // Récupérer le token JWT
  static Future<String?> getToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_tokenKey);
      if (token != null) {
        print('🔑 Token récupéré: ${token.substring(0, 20)}...');
      } else {
        print('🔑 Aucun token trouvé');
      }
      return token;
    } catch (e) {
      print('❌ Erreur lors de la récupération du token: $e');
      return null;
    }
  }

  // Vérifier si l'utilisateur est connecté
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null;
  }

  // Déconnexion
  static Future<void> signOut() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
      await prefs.remove(_userKey);
      print('🚪 Déconnexion effectuée');
    } catch (e) {
      print('❌ Erreur lors de la déconnexion: $e');
    }
  }

  // Supprimer le token
  static Future<void> clearToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
      print('🗑️ Token supprimé');
    } catch (e) {
      print('❌ Erreur lors de la suppression du token: $e');
    }
  }

  // Sauvegarder les données utilisateur
  static Future<void> saveUserData(Map<String, dynamic> userData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userKey, jsonEncode(userData));
      print('💾 Données utilisateur sauvegardées');
    } catch (e) {
      print('❌ Erreur lors de la sauvegarde des données utilisateur: $e');
    }
  }

  // Récupérer les données utilisateur
  static Future<Map<String, dynamic>?> getUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userDataString = prefs.getString(_userKey);
      if (userDataString != null) {
        final userData = jsonDecode(userDataString);
        print('👤 Données utilisateur récupérées');
        return userData;
      }
      print('👤 Aucune donnée utilisateur trouvée');
      return null;
    } catch (e) {
      print('❌ Erreur lors de la récupération des données utilisateur: $e');
      return null;
    }
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
  }

  // Récupérer les informations complètes de l'utilisateur connecté
  static Future<Map<String, dynamic>?> getCurrentUserInfo() async {
    try {
      final token = await getToken();
      if (token == null) {
        print('❌ Aucun token trouvé');
        return null;
      }

      final response = await http.get(
        Uri.parse('http://192.168.1.70:8080/api/auth/me'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final userData = json.decode(response.body);
        print('👤 Informations utilisateur récupérées: $userData');
        return userData;
      } else {
        print(
          '❌ Erreur lors de la récupération des informations utilisateur: ${response.statusCode}',
        );
        return null;
      }
    } catch (e) {
      print(
        '❌ Exception lors de la récupération des informations utilisateur: $e',
      );
      return null;
    }
  }

  // Récupérer les infos complètes de l'ouvrier connecté
  static Future<Map<String, dynamic>?> getCurrentOuvrierInfo() async {
    try {
      final token = await getToken();
      if (token == null) {
        print('❌ Aucun token trouvé');
        return null;
      }

      final response = await http.get(
        Uri.parse('http://192.168.1.70:8080/api/auth/me/ouvrier'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final userData = json.decode(response.body);
        print('👷 Infos ouvrier récupérées: $userData');
        return userData;
      } else {
        print(
          '❌ Erreur lors de la récupération des infos ouvrier: \\${response.statusCode}',
        );
        return null;
      }
    } catch (e) {
      print('❌ Exception lors de la récupération des infos ouvrier: $e');
      return null;
    }
  }
}
