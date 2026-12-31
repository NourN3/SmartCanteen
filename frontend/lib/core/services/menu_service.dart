import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constants.dart';

class MenuService {
  Future<List<dynamic>> getMenusPublies() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      throw Exception('Session expirée. Veuillez vous reconnecter.');
    }

    final url = Uri.parse(
      '${ApiConstants.baseUrl}/ms-menu/api/menus',
    );

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> menus = jsonDecode(response.body);

        return menus
            .where((menu) => menu['statut'] == 'PUBLIE')
            .toList();
      }

      if (response.statusCode == 401 || response.statusCode == 403) {
        throw Exception('Session expirée ou accès non autorisé.');
      }

      throw Exception('Erreur lors du chargement des menus.');
    } catch (e) {
      if (e is http.ClientException) {
        throw Exception('Impossible de contacter le serveur.');
      }
      rethrow;
    }
  }
}