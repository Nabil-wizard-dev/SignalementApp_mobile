import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class SignalementService {
  static const String baseUrl = "http://192.168.1.70:8080/api";

  // Méthode pour obtenir le token JWT
  static Future<String?> _getJwtToken() async {
    return await AuthService.getToken();
  }

  // Méthode générique pour faire des requêtes authentifiées
  static Future<http.Response> _authenticatedRequest({
    required String endpoint,
    required String method,
    Map<String, dynamic>? body,
    List<http.MultipartFile>? files,
  }) async {
    final token = await _getJwtToken();
    if (token == null) {
      throw Exception("Utilisateur non connecté");
    }

    final headers = {'Authorization': 'Bearer $token'};

    final uri = Uri.parse('$baseUrl$endpoint');

    switch (method.toUpperCase()) {
      case 'GET':
        return await http.get(uri, headers: headers);
      case 'POST':
        if (files != null) {
          // Requête multipart pour l'upload de fichiers
          var request = http.MultipartRequest('POST', uri);
          request.headers.addAll(headers);

          // Ajouter les champs de données
          if (body != null) {
            body.forEach((key, value) {
              request.fields[key] = value.toString();
            });
          }

          // Ajouter les fichiers
          request.files.addAll(files);

          return await request.send().then((response) async {
            return http.Response(
              await response.stream.bytesToString(),
              response.statusCode,
              headers: response.headers,
            );
          });
        } else {
          // Requête JSON normale
          headers['Content-Type'] = 'application/json; charset=UTF-8';
          return await http.post(
            uri,
            headers: headers,
            body: body != null ? jsonEncode(body) : null,
          );
        }
      case 'PUT':
        headers['Content-Type'] = 'application/json; charset=UTF-8';
        return await http.put(
          uri,
          headers: headers,
          body: body != null ? jsonEncode(body) : null,
        );
      case 'DELETE':
        return await http.delete(uri, headers: headers);
      default:
        throw Exception("Méthode HTTP non supportée: $method");
    }
  }

  // Récupérer tous les signalements
  static Future<Map<String, dynamic>> getSignalements() async {
    try {
      final response = await _authenticatedRequest(
        endpoint: '/signalements',
        method: 'GET',
      );

      if (response.statusCode == 200) {
        if (response.body.isEmpty) {
          return {'success': true, 'data': []};
        }
        try {
          return {'success': true, 'data': json.decode(response.body)};
        } catch (e) {
          return {
            'success': false,
            'message': 'Réponse du serveur non valide (JSON attendu)',
            'raw': response.body,
          };
        }
      } else {
        return {
          'success': false,
          'message': 'Erreur lors de la récupération des signalements',
          'raw': response.body,
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur: $e'};
    }
  }

  // Créer un nouveau signalement
  static Future<Map<String, dynamic>> createSignalement({
    required String titre,
    required String description,
    required String adresse,
    required String type,
    required double latitude,
    required double longitude,
    required int priorite,
    List<File>? images,
  }) async {
    try {
      // Préparer les données du signalement selon l'API backend
      final signalementData = {
        'titre': titre,
        'code': adresse, // Le code correspond à l'adresse
        'description': description,
        'typeService': type,
        'priorite': priorite,
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'serviceId': 1, // Service par défaut
      };

      // Créer d'abord le signalement sans image (endpoint JSON)
      final token = await _getJwtToken();
      if (token == null) {
        throw Exception("Utilisateur non connecté");
      }

      final headers = {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json; charset=UTF-8',
      };

      final uri = Uri.parse('$baseUrl/signalements');
      final response = await http.post(
        uri,
        headers: headers,
        body: jsonEncode(signalementData),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = json.decode(response.body);

        // Si des images sont fournies, les uploader séparément
        if (images != null && images.isNotEmpty) {
          final signalementId = responseData['id'];
          for (int i = 0; i < images.length; i++) {
            await _uploadImage(signalementId, images[i]);
          }
        }

        return {'success': true, 'data': responseData};
      } else {
        final errorResponse = json.decode(response.body);
        return {
          'success': false,
          'message':
              errorResponse['message'] ??
              'Erreur lors de la création du signalement',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur: $e'};
    }
  }

  // Méthode privée pour uploader une image
  static Future<void> _uploadImage(dynamic signalementId, File image) async {
    try {
      final token = await _getJwtToken();
      if (token == null) {
        throw Exception("Utilisateur non connecté");
      }

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/fichiers'),
      );

      request.headers['Authorization'] = 'Bearer $token';
      request.fields['signalementId'] = signalementId.toString();

      final bytes = await image.readAsBytes();
      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: 'image_${DateTime.now().millisecondsSinceEpoch}.jpg',
        ),
      );

      final streamedResponse = await request.send();
      if (streamedResponse.statusCode != 200 &&
          streamedResponse.statusCode != 201) {
        print(
          'Erreur lors de l\'upload de l\'image: ${streamedResponse.statusCode}',
        );
      }
    } catch (e) {
      print('Erreur lors de l\'upload de l\'image: $e');
    }
  }

  // Récupérer un signalement par ID
  static Future<Map<String, dynamic>> getSignalementById(String id) async {
    try {
      final response = await _authenticatedRequest(
        endpoint: '/signalements/$id',
        method: 'GET',
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': json.decode(response.body)};
      } else {
        return {'success': false, 'message': 'Signalement non trouvé'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur: $e'};
    }
  }

  // Mettre à jour un signalement
  static Future<Map<String, dynamic>> updateSignalement({
    required String id,
    String? titre,
    String? description,
    String? adresse,
    String? type,
    String? statut,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (titre != null) body['titre'] = titre;
      if (description != null) body['description'] = description;
      if (adresse != null) body['code'] = adresse;
      if (type != null) body['typeService'] = type;

      final response = await _authenticatedRequest(
        endpoint: '/signalements/$id',
        method: 'PUT',
        body: body,
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': json.decode(response.body)};
      } else {
        final errorResponse = json.decode(response.body);
        return {
          'success': false,
          'message':
              errorResponse['message'] ?? 'Erreur lors de la mise à jour',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur: $e'};
    }
  }

  // Supprimer un signalement
  static Future<Map<String, dynamic>> deleteSignalement(String id) async {
    try {
      final response = await _authenticatedRequest(
        endpoint: '/signalements/$id',
        method: 'DELETE',
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        return {'success': true, 'message': 'Signalement supprimé avec succès'};
      } else {
        return {'success': false, 'message': 'Erreur lors de la suppression'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur: $e'};
    }
  }

  // Récupérer les signalements par statut
  static Future<Map<String, dynamic>> getSignalementsByStatut(
    String statut,
  ) async {
    try {
      final response = await _authenticatedRequest(
        endpoint: '/signalements/statut/$statut',
        method: 'GET',
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': json.decode(response.body)};
      } else {
        return {
          'success': false,
          'message': 'Erreur lors de la récupération des signalements',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur: $e'};
    }
  }

  // Récupérer les signalements par type de service
  static Future<Map<String, dynamic>> getSignalementsByType(String type) async {
    try {
      final response = await _authenticatedRequest(
        endpoint: '/signalements/type/$type',
        method: 'GET',
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': json.decode(response.body)};
      } else {
        return {
          'success': false,
          'message': 'Erreur lors de la récupération des signalements',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur: $e'};
    }
  }

  // Mettre à jour le statut d'un signalement
  static Future<Map<String, dynamic>> updateStatut(
    String id,
    String statut,
  ) async {
    try {
      final token = await _getJwtToken();
      if (token == null) {
        throw Exception("Utilisateur non connecté");
      }

      final headers = {'Authorization': 'Bearer $token'};
      final uri = Uri.parse('$baseUrl/signalements/$id/statut?statut=$statut');

      final response = await http.patch(uri, headers: headers);

      if (response.statusCode == 200) {
        return {'success': true, 'data': json.decode(response.body)};
      } else {
        final errorResponse = json.decode(response.body);
        return {
          'success': false,
          'message':
              errorResponse['message'] ??
              'Erreur lors de la mise à jour du statut',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur: $e'};
    }
  }

  // Ajouter un commentaire à un signalement
  static Future<Map<String, dynamic>> addCommentaire(
    String id,
    String commentaire,
  ) async {
    try {
      final token = await _getJwtToken();
      if (token == null) {
        throw Exception("Utilisateur non connecté");
      }

      final headers = {'Authorization': 'Bearer $token'};
      final uri = Uri.parse(
        '$baseUrl/signalements/$id/commentaire?commentaire=$commentaire',
      );

      final response = await http.patch(uri, headers: headers);

      if (response.statusCode == 200) {
        return {'success': true, 'data': json.decode(response.body)};
      } else {
        final errorResponse = json.decode(response.body);
        return {
          'success': false,
          'message':
              errorResponse['message'] ??
              'Erreur lors de l\'ajout du commentaire',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur: $e'};
    }
  }
}
