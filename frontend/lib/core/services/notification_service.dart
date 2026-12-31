
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constants.dart';

class NotificationService {
  Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      throw Exception('Session expirée. Veuillez vous reconnecter.');
    }

    return {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<List<dynamic>> getNotifications() async {
    final url = Uri.parse(
      '${ApiConstants.baseUrl}/ms-cmd/api/notifications',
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

    throw Exception('Erreur lors du chargement des notifications.');
  }

  Future<void> marquerCommeLue(int notificationId) async {
    final url = Uri.parse(
      '${ApiConstants.baseUrl}/ms-cmd/api/notifications/$notificationId/lue',
    );

    final response = await http.patch(
      url,
      headers: await _getHeaders(),
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Impossible de marquer la notification comme lue.');
    }
  }
}
