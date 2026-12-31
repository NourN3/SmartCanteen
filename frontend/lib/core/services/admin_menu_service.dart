
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constants.dart';

class AdminMenuService {
  final String _basePath = '/ms-menu/api/menus';

  Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      throw Exception('Session expirée. Veuillez vous reconnecter.');
    }

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<List<dynamic>> getAllMenus() async {
    final response = await http.get(
      Uri.parse('${ApiConstants.baseUrl}$_basePath'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    _handleError(response);
  }

  Future<Map<String, dynamic>> creerMenu(
    String titre,
    String date,
  ) async {
    final response = await http.post(
      Uri.parse('${ApiConstants.baseUrl}$_basePath'),
      headers: await _getHeaders(),
      body: jsonEncode({'titre': titre, 'date': date}),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    }

    _handleError(response);
  }

  Future<Map<String, dynamic>> modifierMenu(
    int id,
    String titre,
    String date,
  ) async {
    final response = await http.put(
      Uri.parse('${ApiConstants.baseUrl}$_basePath/$id'),
      headers: await _getHeaders(),
      body: jsonEncode({'titre': titre, 'date': date}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    _handleError(response);
  }

  Future<Map<String, dynamic>> ajouterPlatAuMenu(
    int menuId,
    int platId,
  ) async {
    final response = await http.post(
      Uri.parse(
        '${ApiConstants.baseUrl}$_basePath/$menuId/plats/$platId',
      ),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    _handleError(response);
  }

  Future<void> retirerPlatDuMenu(int menuId, int platId) async {
    final response = await http.delete(
      Uri.parse(
        '${ApiConstants.baseUrl}$_basePath/$menuId/plats/$platId',
      ),
      headers: await _getHeaders(),
    );

    if (response.statusCode != 204) {
      _handleError(response);
    }
  }

  Future<Map<String, dynamic>> publierMenu(int id) async {
    final response = await http.patch(
      Uri.parse('${ApiConstants.baseUrl}$_basePath/$id/publier'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    _handleError(response);
  }

  Future<Map<String, dynamic>> annulerMenu(int id) async {
    final response = await http.patch(
      Uri.parse('${ApiConstants.baseUrl}$_basePath/$id/annuler'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    _handleError(response);
  }

  Future<void> supprimerMenu(int id) async {
    final response = await http.delete(
      Uri.parse('${ApiConstants.baseUrl}$_basePath/$id'),
      headers: await _getHeaders(),
    );

    if (response.statusCode != 204) {
      _handleError(response);
    }
  }

  Never _handleError(http.Response response) {
    if (response.statusCode == 401 || response.statusCode == 403) {
      throw Exception('Session expirée ou accès non autorisé.');
    }

    if (response.statusCode == 404) {
      throw Exception('Menu introuvable.');
    }

    String message = 'Erreur serveur (${response.statusCode}).';

    try {
      final body = jsonDecode(response.body);
      if (body is Map && body['message'] != null) {
        message = body['message'].toString();
      }
    } catch (_) {}

    throw Exception(message);
  }
}
