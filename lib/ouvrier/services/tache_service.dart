import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../services/auth_service.dart';
import '../models/tache.dart';

class TacheService {
  static const String baseUrl = "http://192.168.1.87:8080/api";

  // Méthode pour obtenir le token JWT
  static Future<String?> _getJwtToken() async {
    return await AuthService.getToken();
  }

  // Récupérer toutes les tâches affectées à l'ouvrier
  static Future<List<Tache>> fetchTachesOuvrier(String ouvrierId) async {
    try {
      final token = await _getJwtToken();
      if (token == null) {
        throw Exception("Utilisateur non connecté");
      }

      final headers = {'Authorization': 'Bearer $token'};
      final uri = Uri.parse('$baseUrl/taches/all');

      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        List<dynamic> tachesData;
        
        if (responseData is Map<String, dynamic> && responseData['success'] != null) {
          tachesData = responseData['data'] ?? [];
        } else if (responseData is List) {
          tachesData = responseData;
        } else {
          return [];
        }

        // Filtrer les tâches assignées à l'ouvrier
        final filtered = tachesData.where((json) {
          // On suppose que le champ ouvrierId ou ouvrier['id'] existe dans la tâche
          if (json['ouvrierId'] != null) {
            return json['ouvrierId'].toString() == ouvrierId.toString();
          } else if (json['ouvrier'] != null && json['ouvrier']['trackingId'] != null) {
            return json['ouvrier']['trackingId'].toString() == ouvrierId.toString();
          }
          return false;
        }).toList();

        return filtered.map((json) => Tache.fromJson(json)).toList();
      } else {
        print('Erreur lors de la récupération des tâches: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Erreur: $e');
      return [];
    }
  }

  // Mettre à jour l'état d'une tâche
  static Future<bool> updateEtatTache(
    int tacheId,
    String nouvelEtat, {
    String? commentaire,
    List<File>? photos,
  }) async {
    try {
      final token = await _getJwtToken();
      if (token == null) {
        throw Exception("Utilisateur non connecté");
      }

      final uri = Uri.parse('$baseUrl/taches/update/$tacheId');
      var request = http.MultipartRequest('PUT', uri);
      request.headers['Authorization'] = 'Bearer $token';

      // Ajouter les données de mise à jour
      final updateData = {
        'isResolu': nouvelEtat == 'RESOLU',
        if (commentaire != null) 'commentaire': commentaire,
      };

      request.fields['request'] = jsonEncode(updateData);

      // Ajouter les photos s'il y en a
      if (photos != null && photos.isNotEmpty) {
        for (int i = 0; i < photos.length; i++) {
          final bytes = await photos[i].readAsBytes();
          request.files.add(
            http.MultipartFile.fromBytes(
              'photos',
              bytes,
              filename: 'photo_${DateTime.now().millisecondsSinceEpoch}_$i.jpg',
            ),
          );
        }
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      return response.statusCode == 200;
    } catch (e) {
      print('Erreur lors de la mise à jour de la tâche: $e');
      return false;
    }
  }

  // Récupérer une tâche par ID
  static Future<Tache?> getTacheById(int tacheId) async {
    try {
      final token = await _getJwtToken();
      if (token == null) {
        throw Exception("Utilisateur non connecté");
      }

      final headers = {'Authorization': 'Bearer $token'};
      final uri = Uri.parse('$baseUrl/taches/$tacheId');

      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData is Map<String, dynamic> && responseData['success'] != null) {
          return Tache.fromJson(responseData['data']);
        } else if (responseData is Map<String, dynamic>) {
          return Tache.fromJson(responseData);
        }
      }
      return null;
    } catch (e) {
      print('Erreur lors de la récupération de la tâche: $e');
      return null;
    }
  }
}
