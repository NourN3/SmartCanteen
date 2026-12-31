
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/commande_service.dart';

class GestionCommandesScreen extends StatefulWidget {
  const GestionCommandesScreen({super.key});

  @override
  State<GestionCommandesScreen> createState() =>
      _GestionCommandesScreenState();
}

class _GestionCommandesScreenState
    extends State<GestionCommandesScreen> {
  final CommandeService _commandeService = CommandeService();

  List<dynamic> _commandes = [];
  bool _isLoading = true;
  String? _error;
  String _filtre = 'TOUTES';

  @override
  void initState() {
    super.initState();
    _chargerCommandes();
  }

  Future<void> _chargerCommandes() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final commandes = await _commandeService.getAllCommandes();

      commandes.sort((a, b) =>
          DateTime.parse(b['dateCommande'])
              .compareTo(DateTime.parse(a['dateCommande'])));

      if (!mounted) return;

      setState(() {
        _commandes = commandes;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  List<dynamic> get _commandesFiltrees {
    if (_filtre == 'TOUTES') return _commandes;

    return _commandes
        .where((c) => c['statut'] == _filtre)
        .toList();
  }

  Color _couleurStatut(String statut) {
    switch (statut) {
      case 'CONFIRMEE':
        return AppColors.freshGreen;
      case 'ANNULEE':
        return AppColors.error;
      case 'CLOTUREE':
        return AppColors.blue;
      default:
        return AppColors.orange;
    }
  }

  String _formaterDate(String? date) {
    if (date == null) return '-';

    final d = DateTime.parse(date);
    return '${d.day.toString().padLeft(2, '0')}/'
        '${d.month.toString().padLeft(2, '0')}/'
        '${d.year}';
  }

  String _formaterDateHeure(String? date) {
    if (date == null) return '-';

    final d = DateTime.parse(date);
    return '${_formaterDate(date)} à '
        '${d.hour.toString().padLeft(2, '0')}:'
        '${d.minute.toString().padLeft(2, '0')}';
  }

  void _ouvrirDetails(Map<String, dynamic> commande) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CommandeAdminDetailScreen(
          commande: commande,
        ),
      ),
    );
  }

  Widget _buildCommandeCard(Map<String, dynamic> commande) {
    final statut = commande['statut']?.toString() ?? '';
    final couleur = _couleurStatut(statut);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _ouvrirDetails(commande),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: AppColors.lightGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.receipt_long,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Commande #${commande['id']}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: couleur.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      statut,
                      style: TextStyle(
                        color: couleur,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'Client : #${commande['clientId']}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Commande : ${_formaterDateHeure(commande['dateCommande'])}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Retrait : ${_formaterDate(commande['dateRetrait'])}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              const Divider(height: 22),
              Row(
                children: [
                  Text(
                    '${(commande['lignes'] as List?)?.length ?? 0} article(s)',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${(commande['montantTotal'] as num).toStringAsFixed(3)} DT',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.arrow_forward_ios,
                    size: 14,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Gestion des commandes',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: _chargerCommandes,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_error!, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: _chargerCommandes,
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final filtre in [
                              'TOUTES',
                              'CONFIRMEE',
                              'CLOTUREE',
                              'ANNULEE',
                            ])
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text(filtre),
                                  selected: _filtre == filtre,
                                  onSelected: (_) {
                                    setState(() => _filtre = filtre);
                                  },
                                  selectedColor: AppColors.lightGreen,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: _commandesFiltrees.isEmpty
                          ? const Center(
                              child: Text(
                                'Aucune commande trouvée.',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              itemCount: _commandesFiltrees.length,
                              itemBuilder: (context, index) {
                                return _buildCommandeCard(
                                  Map<String, dynamic>.from(
                                    _commandesFiltrees[index],
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
    );
  }
}

class CommandeAdminDetailScreen extends StatelessWidget {
  final Map<String, dynamic> commande;

  const CommandeAdminDetailScreen({
    super.key,
    required this.commande,
  });

  @override
  Widget build(BuildContext context) {
    final lignes = commande['lignes'] as List<dynamic>? ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Text('Commande #${commande['id']}'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Client : #${commande['clientId']}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('Statut : ${commande['statut']}'),
                  const SizedBox(height: 8),
                  Text('Date de retrait : ${commande['dateRetrait']}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Plats commandés',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          ...lignes.map((element) {
            final ligne = Map<String, dynamic>.from(element);

            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                title: Text(
                  ligne['nomPlat'] ?? 'Plat',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  '${ligne['prixUnitaire']} DT × ${ligne['quantite']}',
                ),
                trailing: Text(
                  '${(ligne['sousTotal'] as num).toStringAsFixed(3)} DT',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 12),
          Card(
            color: AppColors.lightGreen,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Montant total',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    '${(commande['montantTotal'] as num).toStringAsFixed(3)} DT',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
