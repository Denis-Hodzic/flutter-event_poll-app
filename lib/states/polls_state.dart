import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../configs.dart';
import '../result.dart';
import '../models/poll.dart';

class PollsState extends ChangeNotifier {
  String? _token;
  List<Poll> _polls = [];
  Poll? _currentPoll;

  List<Poll> get polls => _polls;
  Poll? get currentPoll => _currentPoll;

  void setAuthToken(String? token) {
    _token = token;
  }

  Future<Result<List<Poll>, String>> fetchPolls() async {
    if (_token == null) {
      return Result.failure('Non authentifié');
    }

    try {
      final response = await http.get(
        Uri.parse('${Configs.baseUrl}/polls'),
        headers: {
          HttpHeaders.authorizationHeader: 'Bearer $_token',
          HttpHeaders.contentTypeHeader: 'application/json',
        },
      );

      if (response.statusCode == HttpStatus.ok) {
        final jsonData = json.decode(response.body) as List<dynamic>;
        _polls = jsonData
            .map((e) => Poll.fromJson(e as Map<String, dynamic>))
            .toList();
        notifyListeners();
        return Result.success(_polls);
      } else {
        return Result.failure('Erreur lors de la récupération des sondages');
      }
    } catch (e) {
      return Result.failure('Erreur: $e');
    }
  }

  Future<Result<Poll, String>> createPoll(
    String title,
    String description,
    List<String> choices,
  ) async {
    if (_token == null) {
      return Result.failure('Non authentifié');
    }

    try {
      final response = await http.post(
        Uri.parse('${Configs.baseUrl}/polls'),
        headers: {
          HttpHeaders.authorizationHeader: 'Bearer $_token',
          HttpHeaders.contentTypeHeader: 'application/json',
        },
        body: json.encode({
          'title': title,
          'description': description,
          'choices': choices,
        }),
      );

      if (response.statusCode == HttpStatus.ok) {
        final poll = Poll.fromJson(json.decode(response.body));
        _polls.add(poll);
        notifyListeners();
        return Result.success(poll);
      } else {
        return Result.failure('Erreur lors de la création du sondage');
      }
    } catch (e) {
      return Result.failure('Erreur: $e');
    }
  }

  Future<Result<Poll, String>> updatePoll(
    int id,
    String title,
    String description,
  ) async {
    if (_token == null) {
      return Result.failure('Non authentifié');
    }

    try {
      final response = await http.put(
        Uri.parse('${Configs.baseUrl}/polls/$id'),
        headers: {
          HttpHeaders.authorizationHeader: 'Bearer $_token',
          HttpHeaders.contentTypeHeader: 'application/json',
        },
        body: json.encode({
          'title': title,
          'description': description,
        }),
      );

      if (response.statusCode == HttpStatus.ok) {
        final poll = Poll.fromJson(json.decode(response.body));
        final index = _polls.indexWhere((p) => p.id == id);
        if (index >= 0) {
          _polls[index] = poll;
        }
        notifyListeners();
        return Result.success(poll);
      } else {
        return Result.failure('Erreur lors de la modification du sondage');
      }
    } catch (e) {
      return Result.failure('Erreur: $e');
    }
  }

  Future<Result<Unit, String>> deletePoll(int id) async {
    if (_token == null) {
      return Result.failure('Non authentifié');
    }

    try {
      final response = await http.delete(
        Uri.parse('${Configs.baseUrl}/polls/$id'),
        headers: {
          HttpHeaders.authorizationHeader: 'Bearer $_token',
          HttpHeaders.contentTypeHeader: 'application/json',
        },
      );

      if (response.statusCode == HttpStatus.ok) {
        _polls.removeWhere((p) => p.id == id);
        notifyListeners();
        return Result.success(unit);
      } else {
        return Result.failure('Erreur lors de la suppression du sondage');
      }
    } catch (e) {
      return Result.failure('Erreur: $e');
    }
  }

  void setCurrentPoll(Poll? poll) {
    _currentPoll = poll;
    notifyListeners();
  }

  Future<Result<Unit, String>> vote(int pollId, int choiceId) async {
    if (_token == null) {
      return Result.failure('Non authentifié');
    }

    try {
      final response = await http.post(
        Uri.parse('${Configs.baseUrl}/polls/$pollId/vote'),
        headers: {
          HttpHeaders.authorizationHeader: 'Bearer $_token',
          HttpHeaders.contentTypeHeader: 'application/json',
        },
        body: json.encode({
          'choiceId': choiceId,
        }),
      );

      if (response.statusCode == HttpStatus.ok) {
        return Result.success(unit);
      } else {
        return Result.failure('Erreur lors du vote');
      }
    } catch (e) {
      return Result.failure('Erreur: $e');
    }
  }

  Future<Result<String, String>> updatePollImage(
    int id,
    File imageFile,
  ) async {
    if (_token == null) {
      return Result.failure('Non authentifié');
    }

    try {
      final fileContent = await imageFile.readAsBytes();

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${Configs.baseUrl}/polls/$id/image'),
      )
        ..headers.addAll({
          HttpHeaders.authorizationHeader: 'Bearer $_token',
        })
        ..files.add(http.MultipartFile.fromBytes(
          '',
          fileContent,
          filename: imageFile.path.split('/').last,
        ));

      final response = await http.Response.fromStream(await request.send());

      if (response.statusCode == HttpStatus.ok) {
        final imageName = Poll.fromJson(json.decode(response.body)).imageName!;
        notifyListeners();
        return Result.success(imageName);
      } else {
        return Result.failure('Erreur lors du téléchargement de l\'image');
      }
    } catch (e) {
      return Result.failure('Erreur: $e');
    }
  }
}
