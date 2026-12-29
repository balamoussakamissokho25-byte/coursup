import 'api_evaluation_service.dart';
import '../models/evaluation.dart';
import 'evaluation_service.dart';

// Service provisoire, branché partout en attendant l'API.
final EvaluationService evaluationService = ApiEvaluationService(); //pour les donne passe par l'API
class FakeEvaluationService implements EvaluationService {
  final List<Evaluation> _liste = [
    Evaluation(
      id: '1',
      type: TypeEvaluation.devoir,
      titre: 'Devoir de réseaux',
      matiere: 'Réseaux',
      date: DateTime.now().add(const Duration(days: 1)),
    ),
    Evaluation(
      id: '2',
      type: TypeEvaluation.projet,
      titre: 'Application Flutter',
      matiere: 'Dev mobile',
      date: DateTime.now().add(const Duration(days: 10)),
    ),
  ];

  @override
  Future<List<Evaluation>> lister() async {
    return List.of(_liste);
  }

  @override
  Future<void> ajouter(Evaluation e) async {
    _liste.add(e);
  }

  @override
  Future<void> modifier(Evaluation e) async {
    final i = _liste.indexWhere((x) => x.id == e.id);
    if (i != -1) _liste[i] = e;
  }

  @override
  Future<void> supprimer(String id) async {
    _liste.removeWhere((x) => x.id == id);
  }
}