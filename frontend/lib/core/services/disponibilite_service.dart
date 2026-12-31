
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constants.dart';

class DisponibiliteService {




  Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
   
    if (token == null) {
      throw Exception('Session expirée. Veuillez vous reconnecter.');
    }

    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<Map<String, dynamic>?> getDisponibilite({
    required int platId,
    required String date,
  }) async {
    final url = Uri.parse(
      '${ApiConstants.baseUrl}/ms-availability/api/availabilities/plat/$platId/date/$date',
    );

    final response = await http.get(
      url,
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    if (response.statusCode == 404) return null;

    throw Exception('Erreur lors du chargement de la disponibilité.');
  }

  Future<void> creerDisponibilite({
    required int platId,
    required String date,
    required int quantitePrevue,
  }) async {
    final url = Uri.parse(
      '${ApiConstants.baseUrl}/ms-availability/api/availabilities',
    );

    final response = await http.post(
      url,
      headers: await _getHeaders(),
      body: jsonEncode({
        'platId': platId,
        'date': date,
        'quantitePrevue': quantitePrevue,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception('Erreur lors de la création de la disponibilité.');
    }
  }

  Future<void> modifierQuantitePrevue({
    required int id,
    required int quantitePrevue,
  }) async {
    final url = Uri.parse(
      '${ApiConstants.baseUrl}/ms-availability/api/availabilities/$id/quantite-prevue',
    ).replace(
      queryParameters: {'quantitePrevue': quantitePrevue.toString()},
    );

    final response = await http.put(
      url,
      headers: await _getHeaders(),
    );

    if (response.statusCode != 200) {
      throw Exception('Erreur lors de la modification de la quantité.');
    }
  }
}
