import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/api_constants.dart';

class AuthService {
  // Connexion
  Future<Map<String, dynamic>> login({
    required String email,
    required String motDePasse,
  }) async {
    final url = Uri.parse(
      '${ApiConstants.baseUrl}/ms-auth/api/auth/login',
    );

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'motDePasse': motDePasse,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final prefs = await SharedPreferences.getInstance();

        await prefs.setString('token', data['token']);
        await prefs.setString('refreshToken', data['refreshToken']);
        await prefs.setString('role', data['role']);
        await prefs.setString('nom', data['nom']);
        await prefs.setString('email', data['email']);
        await prefs.setInt('userId', data['userId']);

        return data;
      }

      throw Exception(
        data['message'] ?? data['error'] ?? 'Échec de connexion',
      );
    } catch (e) {
      if (e is http.ClientException) {
        throw Exception('Impossible de contacter le serveur.');
      }
      rethrow;
    }
  }
// Déconnexion
Future<void> logout() async {
  final prefs = await SharedPreferences.getInstance();
  final refreshToken = prefs.getString('refreshToken');

  try {
    if (refreshToken != null) {
      final url = Uri.parse(
        '${ApiConstants.baseUrl}/ms-auth/api/auth/logout',
      );

      await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'refreshToken': refreshToken,
        }),
      );
    }
  } catch (_) {
    // Même si le serveur est indisponible, on supprime la session locale.
  } finally {
    await prefs.remove('token');
    await prefs.remove('refreshToken');
    await prefs.remove('role');
    await prefs.remove('nom');
    await prefs.remove('email');
    await prefs.remove('userId');
  }
}
}
