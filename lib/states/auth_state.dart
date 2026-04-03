import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../configs.dart';
import '../result.dart';
import '../models/user.dart';

class AuthState extends ChangeNotifier {
  User? _currentUser;
  String? _token;

  User? get currentUser => _currentUser;
  String? get token => _token;
  bool get isLoggedIn => _currentUser != null && _token != null;

  Future<Result<User, String>> login(String username, String password) async {
    final loginResponse = await http.post(
      Uri.parse('${Configs.baseUrl}/auth/login'),
      headers: {HttpHeaders.contentTypeHeader: 'application/json'},
      body: json.encode({
        'username': username,
        'password': password,
      }),
    );

    if (loginResponse.statusCode == HttpStatus.ok) {
      _token = json.decode(loginResponse.body)['token'];

      final userResponse = await http.get(
        Uri.parse('${Configs.baseUrl}/users/me'),
        headers: {
          HttpHeaders.authorizationHeader: 'Bearer $_token',
          HttpHeaders.contentTypeHeader: 'application/json',
        },
      );

      if (userResponse.statusCode == HttpStatus.ok) {
        _currentUser = User.fromJson(json.decode(userResponse.body));
        notifyListeners();
        return Result.success(_currentUser!);
      }

      logout();
      return Result.failure('Une erreur est survenue');
    } else {
      final error = loginResponse.statusCode == HttpStatus.badRequest ||
              loginResponse.statusCode == HttpStatus.unauthorized
          ? 'Identifiant ou mot de passe incorrect'
          : 'Une erreur est survenue';

      logout();
      return Result.failure(error);
    }
  }

  Future<Result<Unit, String>> signup(String username, String password) async {
    final response = await http.post(
      Uri.parse('${Configs.baseUrl}/auth/signup'),
      headers: {HttpHeaders.contentTypeHeader: 'application/json'},
      body: json.encode({
        'username': username,
        'password': password,
      }),
    );

    if (response.statusCode == HttpStatus.ok) {
      return Result.success(unit);
    } else {
      final error = response.statusCode == HttpStatus.badRequest
          ? 'Cet utilisateur existe déjà'
          : 'Une erreur est survenue';
      return Result.failure(error);
    }
  }

  void logout() {
    _currentUser = null;
    _token = null;
    notifyListeners();
  }
}
