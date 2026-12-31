
import 'package:material_ui/material_ui.dart';

import 'commande_detail_screen.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/commande_service.dart';

class MesCommandesScreen extends StatefulWidget {
  const MesCommandesScreen({super.key});

  @override
  State<MesCommandesScreen> createState() => _MesCommandesScreenState();
}

class _MesCommandesScreenState extends State<MesCommandesScreen> {
  final CommandeService _commandeService = CommandeService();

  List<dynamic> _commandes = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _chargerCommandes();
  }

  // Vérifier si une commande peut être annulée
  bool _peutAnnuler(Map<String, dynamic> commande) {
    if (commande['statut'] != 'CONFIRMEE') {
      return false;
    }

    final dateRetrait = DateTime.tryParse(
      commande['dateRetrait']?.toString() ?? '',
    );

    if (dateRetrait == null) return false;

    final deadline = DateTime(
      dateRetrait.year,
      dateRetrait.month,
      dateRetrait.day,
    ).subtract(const Duration(days: 1)).add(
          const Duration(hours: 18),
        );

    return !DateTime.now().isAfter(deadline);
  }

  // Charger les commandes
  Future<void> _chargerCommandes() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final commandes = await _commandeService.getCommandesByClient();

      commandes.sort((a, b) {
        final dateA = DateTime.tryParse(
          a['dateCommande']?.toString() ?? '',
        );
        final dateB = DateTime.tryParse(
          b['dateCommande']?.toString() ?? '',
        );

        return (dateB ?? DateTime(2000))
            .compareTo(dateA ?? DateTime(2000));
      });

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

  // Calculer le total des commandes non annulées
  double _calculerTotalCommandes() {
    double total = 0;

    for (final commande in _commandes) {
      final statut = commande['statut']?.toString();

      if (statut != 'ANNULEE') {
        total += (commande['montantTotal'] as num?)?.toDouble() ?? 0;
      }
    }

    return total;
  }

  Color _couleurStatut(String statut) {
    switch (statut) {
      case 'CONFIRMEE':
        return AppColors.secondary;
      case 'ANNULEE':
        return AppColors.error;
      case 'CLOTUREE':
        return AppColors.textSecondary;
      default:
        return AppColors.orange;
    }
  }

  Color _fondStatut(String statut) {
    switch (statut) {
      case 'CONFIRMEE':
        return AppColors.lightGreen;
      case 'ANNULEE':
        return AppColors.lightRed;
      case 'CLOTUREE':
        return AppColors.background;
      default:
        return AppColors.lightOrange;
    }
  }

  String _nomStatut(String statut) {
    switch (statut) {
      case 'CONFIRMEE':
        return 'Confirmée';
      case 'ANNULEE':
        return 'Annulée';
      case 'CLOTUREE':
        return 'Clôturée';
      default:
        return statut;
    }
  }

  IconData _iconeStatut(String statut) {
    switch (statut) {
      case 'CONFIRMEE':
        return Icons.check_circle_outline;
      case 'ANNULEE':
        return Icons.cancel_outlined;
      case 'CLOTUREE':
        return Icons.task_alt;
      default:
        return Icons.info_outline;
    }
  }

  // Annuler une commande
  Future<void> _annulerCommande(int id) async {
    final confirmation = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: AppColors.error,
            ),
            SizedBox(width: 10),
            Expanded(child: Text('Annuler la commande')),
          ],
        ),
        content: const Text(
          'Voulez-vous vraiment annuler cette commande ? '
          'Les quantités seront restituées aux disponibilités.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Non',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Oui, annuler'),
          ),
        ],
      ),
    );

    if (confirmation != true) return;

    try {
      await _commandeService.annulerCommande(id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Commande annulée avec succès.'),
          backgroundColor: AppColors.secondary,
        ),
      );

      await _chargerCommandes();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  String _formaterDate(String? date) {
    if (date == null) return '-';

    final parsed = DateTime.tryParse(date);
    if (parsed == null) return date;

    return '${parsed.day.toString().padLeft(2, '0')}/'
        '${parsed.month.toString().padLeft(2, '0')}/'
        '${parsed.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: _chargerCommandes,
            child: _buildContent(),
          ),
        ),

        // Message fixe en bas
        if (!_isLoading && _error == null)
          _buildTotalBanner(),
      ],
    );
  }

  // Contenu principal
  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.primary,
        ),
      );
    }

    if (_error != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 100),
          const Icon(
            Icons.error_outline,
            size: 55,
            color: AppColors.error,
          ),
          const SizedBox(height: 15),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 15),
          Center(
            child: ElevatedButton.icon(
              onPressed: _chargerCommandes,
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
            ),
          ),
        ],
      );
    }

    if (_commandes.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 95),
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: AppColors.lightGreen,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.receipt_long_outlined,
              size: 55,
              color: AppColors.secondary,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Aucune commande pour le moment',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Vos commandes apparaîtront ici après votre première réservation.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
      children: [
        // En-tête
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.lightOrange,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.receipt_long,
                color: AppColors.orange,
                size: 25,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Mon historique',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Retrouvez toutes vos commandes.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: AppColors.lightGreen,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${_commandes.length} commande(s)',
                style: const TextStyle(
                  color: AppColors.secondary,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 22),

        ..._commandes.map((commande) {
          final statut = commande['statut']?.toString() ?? '';
          final id = (commande['id'] as num).toInt();

          return _buildCommandeCard(
            commande: commande,
            statut: statut,
            id: id,
          );
        }),
      ],
    );
  }

  // Carte d'une commande
  Widget _buildCommandeCard({
    required dynamic commande,
    required String statut,
    required int id,
  }) {
    final couleur = _couleurStatut(statut);
    final montant =
        (commande['montantTotal'] as num?)?.toDouble() ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: AppColors.border,
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Identifiant et statut
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.lightGreen,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.shopping_bag_outlined,
                    color: AppColors.primary,
                    size: 23,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(
                    'Commande #$id',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: _fondStatut(statut),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _iconeStatut(statut),
                        color: couleur,
                        size: 14,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        _nomStatut(statut),
                        style: TextStyle(
                          color: couleur,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const Padding(
              padding: EdgeInsets.symmetric(vertical: 15),
              child: Divider(
                height: 1,
                color: AppColors.border,
              ),
            ),

            // Dates
            _buildInfoRow(
              Icons.calendar_today_outlined,
              'Date de commande',
              _formaterDate(
                commande['dateCommande']?.toString(),
              ),
            ),
            const SizedBox(height: 11),
            _buildInfoRow(
              Icons.event_available_outlined,
              'Date de retrait',
              _formaterDate(
                commande['dateRetrait']?.toString(),
              ),
            ),

            const SizedBox(height: 15),

            // Montant
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Montant total',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    '${montant.toStringAsFixed(2)} DT',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CommandeDetailScreen(
                            commandeId: id,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.visibility_outlined,
                      size: 18,
                    ),
                    label: const Text('Détails'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(
                        color: AppColors.primary,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                if (_peutAnnuler(commande)) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _annulerCommande(id),
                      icon: const Icon(
                        Icons.close,
                        size: 18,
                      ),
                      label: const Text('Annuler'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppColors.orange,
          size: 18,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  // Bandeau fixe du total et de l'information sur le salaire
  Widget _buildTotalBanner() {
    final total = _calculerTotalCommandes();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.lightRed,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: AppColors.error.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(
                Icons.account_balance_wallet_outlined,
                color: AppColors.error,
                size: 22,
              ),
              const SizedBox(width: 9),
              const Expanded(
                child: Text(
                  'Total de mes commandes',
                  style: TextStyle(
                    color: AppColors.error,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
              Text(
                '${total.toStringAsFixed(2)} DT',
                style: const TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.bold,
                  fontSize: 19,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(
            color: Color(0x33D9534F),
            height: 1,
          ),
          const SizedBox(height: 10),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline,
                color: AppColors.error,
                size: 17,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Ce montant sera déduit de votre salaire au début de chaque mois.',
                  style: TextStyle(
                    color: AppColors.error,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
