import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:rumour/data/model/user_identity_model.dart';

class GetRandomUser {
  Future<UserIdentityModel?> getRandomUser() async {
    try {
      final response = await http.get(Uri.parse('https://randomuser.me/api/'));
      if (response.statusCode != 200) {
        throw Exception('Failed to fetch random user');
      }
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return UserIdentityModel.fromJson(json["results"][0]);
    } catch (e) {
      rethrow;
    }
  }
}
