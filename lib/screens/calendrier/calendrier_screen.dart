import 'package:material_ui/material_ui.dart';
import '../../models/evaluation.dart';
import '../../services/fake_evaluation_service.dart';
import '../../widgets/menu_lateral.dart';

class CalendrierScreen extends StatefulWidget {
  const CalendrierScreen({super.key});

  @override
  State<CalendrierScreen> createState() => _CalendrierScreenState();
}

class _CalendrierScreenState extends State<CalendrierScreen> {
  static const _bleu = Color(0xFF1E66D0);
  static const _mois = [
    'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
    'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre',
  ];
  static const _jours = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];

  late DateTime _moisAffiche;
  late DateTime _jour;
  List<Evaluation> _evaluations = [];
  bool _chargement = true;
  bool _erreur = false;

  @override
  void initState() {
    super.initState();
    final maintenant = DateTime.now();
    _jour = DateTime(maintenant.year, maintenant.month, maintenant.day);
    _moisAffiche = DateTime(_jour.year, _jour.month);
    _charger();
  }

  Future<void> _charger() async {
    try {
      final evaluations = await evaluationService.lister();
      if (!mounted) return;
      setState(() {
        _evaluations = evaluations.where((e) => !e.supprime).toList();
        _chargement = false;
        _erreur = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _chargement = false;
        _erreur = true;
      });
    }
  }

  void _changerMois(int delta) {
    setState(() {
      _moisAffiche = DateTime(_moisAffiche.year, _moisAffiche.month + delta);
      _jour = _moisAffiche;
    });
  }

  List<Evaluation> _travauxDuJour(DateTime jour) {
    return _evaluations
        .where((e) => DateUtils.isSameDay(e.date, jour))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  String _heure(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}h'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  // Le cahier des fonctionnalités impose que seule la validation
  // rende une évaluation verte. Le champ rendu est la validation.
  (Color, Color, String) _statut(Evaluation e) {
    if (e.rendu) {
      return (const Color(0xFFDFF3E3), const Color(0xFF2E7D32), 'Terminé');
    }
    final temps = e.date.difference(DateTime.now());
    if (temps.isNegative) {
      return (const Color(0xFFFFE0E0), const Color(0xFFD32F2F),
          'Date limite dépassée');
    }
    if (temps < const Duration(hours: 48)) {
      return (const Color(0xFFFFE8CC), const Color(0xFFEF6C00), 'En cours');
    }
    return (Colors.white, Colors.grey, 'En cours');
  }

  Widget _marqueur(TypeEvaluation type, {Color? couleur}) {
    return Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(
        color: couleur ??
            (type == TypeEvaluation.devoir ? const Color(0xFFEF6C00) : _bleu),
        shape: type == TypeEvaluation.devoir
            ? BoxShape.circle
            : BoxShape.rectangle,
      ),
    );
  }

  Widget _caseJour(DateTime date) {
    final travaux = _travauxDuJour(date);
    final selectionne = DateUtils.isSameDay(date, _jour);
    final aDevoir = travaux.any((e) => e.type == TypeEvaluation.devoir);
    final aProjet = travaux.any((e) => e.type == TypeEvaluation.projet);

    return Semantics(
      button: true,
      selected: selectionne,
      label: '${date.day} ${_mois[date.month - 1]}, ${travaux.length} travaux',
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => setState(() => _jour = date),
        child: Container(
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: selectionne ? _bleu : null,
            border: !selectionne && DateUtils.isSameDay(date, DateTime.now())
                ? Border.all(color: _bleu)
                : null,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('${date.day}',
                  style: TextStyle(
                    fontWeight: selectionne ? FontWeight.bold : FontWeight.normal,
                    color: selectionne ? Colors.white : Colors.black87,
                  )),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (aDevoir)
                    _marqueur(TypeEvaluation.devoir,
                        couleur: selectionne ? Colors.white : null),
                  if (aDevoir && aProjet) const SizedBox(width: 4),
                  if (aProjet)
                    _marqueur(TypeEvaluation.projet,
                        couleur: selectionne ? Colors.white : null),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _carte(Evaluation e) {
    final (fond, bordure, statut) = _statut(e);
    return Card(
      color: fond,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: bordure),
      ),
      child: ListTile(
        leading: Icon(e.type == TypeEvaluation.devoir
            ? Icons.assignment_outlined : Icons.folder_outlined),
        title: Text(e.titre),
        subtitle: Text(
          '${e.type == TypeEvaluation.devoir ? 'Devoir' : 'Projet'}'
          ' • ${_heure(e.date)}\n$statut',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () async {
          // Le membre responsable du détail doit lire cet argument.
          await Navigator.pushNamed(context, '/detail', arguments: e);
          if (mounted) await _charger();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final debut = _moisAffiche.weekday - 1;
    final nbJours = DateUtils.getDaysInMonth(_moisAffiche.year, _moisAffiche.month);
    final nbCases = ((debut + nbJours + 6) ~/ 7) * 7;
    final travaux = _travauxDuJour(_jour);

    return Scaffold(
      appBar: AppBar(title: const Text('Calendrier')),
      drawer: const MenuLateral(),
      body: _chargement
          ? const Center(child: CircularProgressIndicator())
          : _erreur
              ? Center(child: TextButton(
                  onPressed: _charger, child: const Text('Réessayer le chargement')))
              : RefreshIndicator(
                  onRefresh: _charger,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            tooltip: 'Mois précédent',
                            onPressed: () => _changerMois(-1),
                            icon: const Icon(Icons.chevron_left),
                          ),
                          Text('${_mois[_moisAffiche.month - 1]} ${_moisAffiche.year}',
                              style: Theme.of(context).textTheme.titleLarge),
                          IconButton(
                            tooltip: 'Mois suivant',
                            onPressed: () => _changerMois(1),
                            icon: const Icon(Icons.chevron_right),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(children: [
                        for (final jour in _jours)
                          Expanded(child: Center(child: Text(jour))),
                      ]),
                      const SizedBox(height: 8),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          mainAxisExtent: 49,
                        ),
                        itemCount: nbCases,
                        itemBuilder: (context, index) {
                          final numero = index - debut + 1;
                          if (numero < 1 || numero > nbJours) {
                            return const SizedBox.shrink();
                          }
                          return _caseJour(DateTime(_moisAffiche.year,
                              _moisAffiche.month, numero));
                        },
                      ),
                      const SizedBox(height: 14),
                      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        _marqueur(TypeEvaluation.devoir),
                        const SizedBox(width: 6),
                        const Text('Devoir'),
                        const SizedBox(width: 24),
                        _marqueur(TypeEvaluation.projet),
                        const SizedBox(width: 6),
                        const Text('Projet'),
                      ]),
                      const Divider(height: 32),
                      Text('${_jour.day} ${_mois[_jour.month - 1].toLowerCase()} ${_jour.year}',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      if (travaux.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Center(child: Text('Aucun travail pour ce jour.')),
                        ),
                      for (final e in travaux) _carte(e),
                    ],
                  ),
                ),
    );
  }
}
