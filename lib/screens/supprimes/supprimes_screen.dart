import 'package:material_ui/material_ui.dart';
import '../../models/evaluation.dart';
import '../../services/fake_evaluation_service.dart';
import '../../widgets/menu_lateral.dart';

class SupprimesScreen extends StatefulWidget {
  const SupprimesScreen({super.key});

  @override
  State<SupprimesScreen> createState() => _SupprimesScreenState();
}

class _SupprimesScreenState extends State<SupprimesScreen> {
  List<Evaluation> _supprimes = [];
  bool _chargement = true;
  bool _erreur = false;
  bool _operation = false;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    try {
      final evaluations = await evaluationService.lister();
      if (!mounted) return;
      setState(() {
        _supprimes = evaluations.where((e) => e.supprime).toList()
          ..sort((a, b) => a.date.compareTo(b.date));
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

  bool _restaurable(Evaluation e) => !e.date.isBefore(DateTime.now());

  String _date(Evaluation e) {
    String deux(int n) => n.toString().padLeft(2, '0');
    return '${deux(e.date.day)}/${deux(e.date.month)}/${e.date.year}'
        ' à ${deux(e.date.hour)}h${deux(e.date.minute)}';
  }

  void _message(String texte) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texte)));
  }

  Future<void> _restaurer(Evaluation e) async {
    if (_operation) return;
    if (!_restaurable(e)) {
      _message('Restauration impossible : date limite dépassée.');
      return;
    }
    setState(() => _operation = true);
    try {
      // On conserve toutes les informations, y compris la validation.
      final restauree = Evaluation(
        id: e.id,
        type: e.type,
        titre: e.titre,
        matiere: e.matiere,
        date: e.date,
        description: e.description,
        salle: e.salle,
        etapes: e.etapes,
        rendu: e.rendu,
        supprime: false,
      );
      await evaluationService.modifier(restauree);
      await _charger();
      _message('Travail restauré.');
    } catch (_) {
      _message('Impossible de restaurer ce travail.');
    } finally {
      if (mounted) setState(() => _operation = false);
    }
  }

  Future<void> _supprimer(Evaluation e) async {
    if (_operation) return;
    final confirmation = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer définitivement ?'),
        content: Text('Voulez-vous vraiment supprimer ce travail ?\n\n'
            '${e.titre}\nCette action est irréversible.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (!mounted || confirmation != true || _operation) return;
    setState(() => _operation = true);
    try {
      await evaluationService.supprimer(e.id);
      await _charger();
      _message('Travail supprimé définitivement.');
    } catch (_) {
      _message('Impossible de supprimer ce travail.');
    } finally {
      if (mounted) setState(() => _operation = false);
    }
  }

  Future<void> _afficherInformations(Evaluation e) async {
    if (_operation) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(e.titre),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(e.type == TypeEvaluation.devoir ? 'Devoir' : 'Projet'),
            Text('Matière : ${e.matiere}'),
            Text('Date limite : ${_date(e)}'),
            const Text('Statut : Supprimé'),
            if (!_restaurable(e))
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: Text('La date limite est dépassée.'),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Widget _carte(Evaluation e) {
    final restaurable = _restaurable(e);
    return Card(
      color: const Color(0xFFEEEEEE),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFF9E9E9E)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            title: Text(e.titre),
            subtitle: Text('${_date(e)}\nSupprimé'),
            trailing: const Icon(Icons.info_outline),
            onTap: _operation ? null : () => _afficherInformations(e),
          ),
          if (!restaurable)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text('Date limite dépassée : restauration impossible.'),
            ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: Wrap(
              spacing: 4,
              children: [
                TextButton.icon(
                  onPressed: restaurable && !_operation ? () => _restaurer(e) : null,
                  icon: const Icon(Icons.restore),
                  label: const Text('Restaurer'),
                  style: TextButton.styleFrom(foregroundColor: const Color(0xFF2E7D32)),
                ),
                TextButton.icon(
                  onPressed: _operation ? null : () => _supprimer(e),
                  icon: const Icon(Icons.delete_forever_outlined),
                  label: const Text('Supprimer définitivement'),
                  style: TextButton.styleFrom(foregroundColor: const Color(0xFFD32F2F)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Supprimés récemment')),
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
                      if (_operation) const LinearProgressIndicator(),
                      if (_supprimes.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 72),
                          child: Column(
                            children: [
                              Icon(Icons.delete_outline, size: 56, color: Colors.grey),
                              SizedBox(height: 16),
                              Text('Aucun travail supprimé.'),
                            ],
                          ),
                        ),
                      for (final e in _supprimes) _carte(e),
                    ],
                  ),
                ),
    );
  }
}
