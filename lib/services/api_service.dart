import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class ApiService {
  // Base URL dynamique
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://127.0.0.1:8000';
    } else {
      return 'http://10.0.2.2:8000';
    }
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token');
  }

  static Future<Map<String, String>> getHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // --- 1. INSCRIPTION ---
  static Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/register/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );
    return jsonDecode(response.body);
  }

  // --- 2. CONNEXION ---
  static Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/login/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('access_token', data['access']);
      await prefs.setString('refresh_token', data['refresh']);
      return data;
    } else {
      throw Exception('Échec de la connexion');
    }
  }

  // --- 3. RÉCUPÉRER L'UTILISATEUR CONNECTÉ (NOUVEAU) ---
  static Future<Map<String, dynamic>> getCurrentUser() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/me/'),
      headers: await getHeaders(),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Impossible de récupérer le profil');
    }
  }

  // --- 4. RÉCUPÉRER LES DEMANDES ---
  static Future<List<dynamic>> getRequests() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/requests/'),
      headers: await getHeaders(),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Impossible de charger les demandes');
    }
  }

  // --- 5. CRÉER UNE DEMANDE (avec logs) ---
  static Future<Map<String, dynamic>> createRequest(Map<String, dynamic> data) async {
    final url = Uri.parse('$baseUrl/api/requests/');
    print('🔵 URL appelée : $url');
    print('🔵 Headers : ${await getHeaders()}');
    print('🔵 Body : $data');

    final response = await http.post(
      url,
      headers: await getHeaders(),
      body: jsonEncode(data),
    );

    print('🟢 Statut HTTP : ${response.statusCode}');
    print('🟢 Corps de la réponse : ${response.body}');

    if (response.statusCode == 201 || response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erreur ${response.statusCode} : ${response.body}');
    }
  }

  // --- 6. ACTION SUR UNE DEMANDE ---
  static Future<Map<String, dynamic>> actionOnRequest(int id, String action) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/api/requests/$id/'),
      headers: await getHeaders(),
      body: jsonEncode({'action': action}),
    );
    return jsonDecode(response.body);
  }

  // --- 7. NOTER ---
  static Future<Map<String, dynamic>> postReview(int id, int rating, String comment) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/requests/$id/review/'),
      headers: await getHeaders(),
      body: jsonEncode({'rating': rating, 'comment': comment}),
    );
    return jsonDecode(response.body);
  }

  // --- 8. DASHBOARD ADMIN ---
  static Future<Map<String, dynamic>> getDashboard() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/dashboard/'),
      headers: await getHeaders(),
    );
    return jsonDecode(response.body);
  }

  // --- 9. DÉCONNEXION ---
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('refresh_token');
  }
}