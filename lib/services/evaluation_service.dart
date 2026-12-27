import '../models/evaluation.dart';

abstract class EvaluationService {
  Future<List<Evaluation>> lister();
  Future<void> ajouter(Evaluation e);
  Future<void> modifier(Evaluation e);

  // suppression définitive, la corbeille passe par supprime = true puis modifier()
  Future<void> supprimer(String id);
}