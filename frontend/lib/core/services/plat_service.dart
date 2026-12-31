
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constants.dart';

class PlatService {
  final String _basePath = '/ms-menu/api/plats';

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

  // Récupérer tous les plats
  Future<List<dynamic>> getAllPlats() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}$_basePath'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      _handleError(response);
    } catch (e) {
      if (e is http.ClientException) {
        throw Exception('Impossible de contacter le serveur.');
      }
      rethrow;
    }
  }

  // Récupérer uniquement les plats actifs
  Future<List<dynamic>> getPlatsActifs() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}$_basePath/actifs'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      _handleError(response);
    } catch (e) {
      if (e is http.ClientException) {
        throw Exception('Impossible de contacter le serveur.');
      }
      rethrow;
    }
  }

  // Récupérer un plat par son ID
  Future<Map<String, dynamic>> getPlatById(int id) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}$_basePath/$id'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      _handleError(response);
    } catch (e) {
      if (e is http.ClientException) {
        throw Exception('Impossible de contacter le serveur.');
      }
      rethrow;
    }
  }

  // Ajouter un plat
  Future<Map<String, dynamic>> ajouterPlat(
    Map<String, dynamic> plat,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}$_basePath'),
        headers: await _getHeaders(),
        body: jsonEncode(plat),
      );

      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      }

      _handleError(response);
    } catch (e) {
      if (e is http.ClientException) {
        throw Exception('Impossible de contacter le serveur.');
      }
      rethrow;
    }
  }

  // Modifier un plat
  Future<Map<String, dynamic>> modifierPlat(
    int id,
    Map<String, dynamic> plat,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiConstants.baseUrl}$_basePath/$id'),
        headers: await _getHeaders(),
        body: jsonEncode(plat),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      _handleError(response);
    } catch (e) {
      if (e is http.ClientException) {
        throw Exception('Impossible de contacter le serveur.');
      }
      rethrow;
    }
  }

  // Supprimer un plat (désactivation logique)
  Future<void> supprimerPlat(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiConstants.baseUrl}$_basePath/$id'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 204) {
        return;
      }

      _handleError(response);
    } catch (e) {
      if (e is http.ClientException) {
        throw Exception('Impossible de contacter le serveur.');
      }
      rethrow;
    }
  }

  // Gestion des erreurs HTTP
  Never _handleError(http.Response response) {
    if (response.statusCode == 401 || response.statusCode == 403) {
      throw Exception('Session expirée ou accès non autorisé.');
    }

    if (response.statusCode == 404) {
      throw Exception('Plat introuvable.');
    }

    throw Exception(
      'Erreur serveur (${response.statusCode}).',
    );
  }
}
