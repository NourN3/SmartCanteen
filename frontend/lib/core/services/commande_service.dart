
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/api_constants.dart';

class CommandeService {

  // Headers avec les informations de l'utilisateur connecté
  Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString('token');
    final userId = prefs.getInt('userId');
    final role = prefs.getString('role');

    if (token == null || userId == null || role == null) {
      throw Exception('Session expirée. Veuillez vous reconnecter.');
    }

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
      'X-Auth-User-Id': userId.toString(),
      'X-Auth-Role': role,
    };
  }

  // Vérifier si le menu est encore commandable
  Future<bool> estCommandable(int menuId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      throw Exception('Session expirée. Veuillez vous reconnecter.');
    }

    final url = Uri.parse(
      '${ApiConstants.baseUrl}/ms-cmd/api/commandes/menu/$menuId/commandable',
    );

    final response = await http.get(
      url,
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as bool;
    }

    if (response.statusCode == 401 || response.statusCode == 403) {
      throw Exception('Accès non autorisé.');
    }

    throw Exception('Impossible de vérifier la période de commande.');
  }

  // Créer une commande
  Future<Map<String, dynamic>> creerCommande({
    required int menuId,
    required List<Map<String, int>> lignes,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString('token');
    final clientId = prefs.getInt('userId');

    if (token == null || clientId == null) {
      throw Exception('Session expirée. Veuillez vous reconnecter.');
    }

    if (lignes.isEmpty) {
      throw Exception('Veuillez sélectionner au moins un plat.');
    }

    final url = Uri.parse(
      '${ApiConstants.baseUrl}/ms-cmd/api/commandes',
    ).replace(
      queryParameters: {'clientId': clientId.toString()},
    );

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'menuId': menuId,
        'lignes': lignes,
      }),
    );

    final data = response.body.isNotEmpty
        ? jsonDecode(response.body)
        : null;

    if (response.statusCode == 200 || response.statusCode == 201) {
      return data is Map<String, dynamic> ? data : {};
    }

    if (response.statusCode == 401 || response.statusCode == 403) {
      throw Exception('Session expirée ou accès non autorisé.');
    }

    if (data is Map<String, dynamic>) {
      throw Exception(
        data['message'] ??
        data['error'] ??
        'Échec de la création de commande.',
      );
    }

    throw Exception('Échec de la création de commande.');
  }

  // Consulter les commandes du client connecté
  Future<List<dynamic>> getCommandesByClient() async {
    final prefs = await SharedPreferences.getInstance();
    final clientId = prefs.getInt('userId');

    if (clientId == null) {
      throw Exception('Identifiant client introuvable.');
    }

    final url = Uri.parse(
      '${ApiConstants.baseUrl}/ms-cmd/api/commandes/client/$clientId',
    );

    final response = await http.get(
      url,
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    }

    if (response.statusCode == 401 || response.statusCode == 403) {
      throw Exception('Accès non autorisé.');
    }

    throw Exception('Erreur lors du chargement des commandes.');
  }

  // Consulter une commande par son identifiant
Future<Map<String, dynamic>> getCommandeById(int commandeId) async {
  final prefs = await SharedPreferences.getInstance();

  final token = prefs.getString('token');
  final userId = prefs.getInt('userId');
  final role = prefs.getString('role');

  final response = await http.get(
    Uri.parse(
      '${ApiConstants.baseUrl}/ms-cmd/api/commandes/$commandeId',
    ),
    headers: {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
      'X-Auth-User-Id': userId.toString(),
      'X-Auth-Role': role!,
    },
  );

  if (response.statusCode == 200) {
    return jsonDecode(response.body);
  }

  throw Exception('Erreur lors du chargement des détails');
}

  // Annuler une commande
  Future<Map<String, dynamic>> annulerCommande(int commandeId) async {
    final url = Uri.parse(
      '${ApiConstants.baseUrl}/ms-cmd/api/commandes/$commandeId/annuler',
    );

    final response = await http.put(
      url,
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    if (response.statusCode == 401 || response.statusCode == 403) {
      throw Exception('Accès non autorisé.');
    }

    throw Exception('Impossible d\'annuler la commande.');
  }

  Future<List<dynamic>> getAllCommandes() async {
  final url = Uri.parse(
    '${ApiConstants.baseUrl}/ms-cmd/api/commandes',
  );

  final response = await http.get(
    url,
    headers: await _getHeaders(),
  );

  if (response.statusCode == 200) {
    return jsonDecode(response.body) as List<dynamic>;
  }

  if (response.statusCode == 401 || response.statusCode == 403) {
    throw Exception('Accès non autorisé.');
  }

  throw Exception('Erreur lors du chargement des commandes.');
}
}
