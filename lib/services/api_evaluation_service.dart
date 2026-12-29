import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/evaluation.dart';
import 'evaluation_service.dart';

class ApiEvaluationService implements EvaluationService {
  static const _url =
      'https://6b32e8cbbd82a1468495da00.mockapi.io/evaluations';

  static const _headers = {'Content-Type': 'application/json'};

  String _encode(Evaluation e) {
    return jsonEncode({
      'type': e.type.name,
      'titre': e.titre,
      'matiere': e.matiere,
      'date': e.date.toUtc().toIso8601String(),
      'description': e.description,
      'salle': e.salle,
      'etapes': jsonEncode(
        e.etapes.map((x) => {'nom': x.nom, 'faite': x.faite}).toList(),
      ),
      'rendu': e.rendu,
      'supprime': e.supprime,
    });
  }

  Evaluation _decode(Map<String, dynamic> j) {
    final etapes = jsonDecode(j['etapes'] as String? ?? '[]') as List;
    return Evaluation(
      id: j['id'].toString(),
      type: TypeEvaluation.values.byName(j['type'] as String),
      titre: j['titre'] as String,
      matiere: j['matiere'] as String,
      date: DateTime.parse(j['date'] as String).toLocal(),
      description: j['description'] as String? ?? '',
      salle: j['salle'] as String? ?? '',
      etapes: [
        for (final x in etapes)
          Etape(nom: x['nom'] as String, faite: x['faite'] as bool),
      ],
      rendu: j['rendu'] == true,
      supprime: j['supprime'] == true,
    );
  }

  void _checkStatus(http.Response r) {
    if (r.statusCode < 200 || r.statusCode >= 300) {
      throw Exception('Erreur API : ${r.statusCode}');
    }
  }

  @override
  Future<List<Evaluation>> lister() async {
    final r = await http.get(Uri.parse(_url));
    _checkStatus(r);
    final body = jsonDecode(utf8.decode(r.bodyBytes)) as List;
    return [for (final j in body) _decode(j as Map<String, dynamic>)];
  }

  @override
  Future<void> ajouter(Evaluation e) async {
    final r = await http.post(
      Uri.parse(_url),
      headers: _headers,
      body: _encode(e),
    );
    _checkStatus(r);
  }

  @override
  Future<void> modifier(Evaluation e) async {
    final r = await http.put(
      Uri.parse('$_url/${e.id}'),
      headers: _headers,
      body: _encode(e),
    );
    _checkStatus(r);
  }

  @override
  Future<void> supprimer(String id) async {
    final r = await http.delete(Uri.parse('$_url/$id'));
    _checkStatus(r);
  }
}