enum TypeEvaluation { devoir, projet }

class Etape {
  String nom;
  bool faite;

  Etape({required this.nom, this.faite = false});
}

class Evaluation {
  final String id;
  TypeEvaluation type;
  String titre;
  String matiere;
  DateTime date;
  String description;
  String salle; // vide pour un projet
  List<Etape> etapes; // chapitres d'un devoir, ou étapes d'un projet
  bool rendu;
  bool supprime;

  Evaluation({
    required this.id,
    required this.type,
    required this.titre,
    required this.matiere,
    required this.date,
    this.description = '',
    this.salle = '',
    List<Etape>? etapes,
    this.rendu = false,
    this.supprime = false,
  }) : etapes = etapes ?? [];

  bool get estTermine {
    if (type == TypeEvaluation.projet) return rendu;
    return date.isBefore(DateTime.now());
  }

  bool get estUrgent =>
      !estTermine && date.difference(DateTime.now()) <= const Duration(days: 2);
}