import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "http://192.168.1.65:8090/auth";

  // Méthode pour l'inscription
  static Future<http.Response> register({
    required String nom,
    required String prenom,
    required String cni,
    required String dateNaissance,
    required String email,
    required String motDePasse,
    required String numero,
    required String adresse,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, String>{
        "nom": nom,
        "prenom": prenom,
        "cni": cni,
        "dateNaissance": dateNaissance,
        "email": email,
        "motDePasse": motDePasse,
        "numero": numero,
        "adresse": adresse,
        'role': 'CITOYEN'
      }),
    );
    return response;
  }

  // Méthode pour la connexion
  static Future<http.Response> login(String email, String motDePasse) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, String>{
        'email': email,
        'motDePasse': motDePasse,
      }),
    );
    return response;
  }
}
