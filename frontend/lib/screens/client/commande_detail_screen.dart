
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/commande_service.dart';

class CommandeDetailScreen extends StatefulWidget {
  final int commandeId;

  const CommandeDetailScreen({
    super.key,
    required this.commandeId,
  });

  @override
  State<CommandeDetailScreen> createState() =>
      _CommandeDetailScreenState();
}

class _CommandeDetailScreenState extends State<CommandeDetailScreen> {
  final CommandeService _commandeService = CommandeService();

  Map<String, dynamic>? _commande;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _chargerDetails();
  }

  Future<void> _chargerDetails() async {
    try {
      final resultat = await _commandeService.getCommandeById(
        widget.commandeId,
      );

      if (!mounted) return;

      setState(() {
        _commande = resultat;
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

  String _formaterDate(dynamic date) {
    if (date == null) return '-';

    final parsed = DateTime.tryParse(date.toString());
    if (parsed == null) return date.toString();

    return '${parsed.day.toString().padLeft(2, '0')}/'
        '${parsed.month.toString().padLeft(2, '0')}/'
        '${parsed.year}';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Détails de la commande',
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
            fontSize: 19,
          ),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(
          color: AppColors.primary,
        ),
      ),
      body: _buildContent(),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.primary,
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: AppColors.error,
                size: 50,
              ),
              const SizedBox(height: 14),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 14),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _isLoading = true;
                    _error = null;
                  });
                  _chargerDetails();
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Réessayer'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final commande = _commande!;
    final lignes = commande['lignes'] as List<dynamic>? ?? [];
    final statut = commande['statut']?.toString() ?? '';
    final montant =
        (commande['montantTotal'] as num?)?.toDouble() ?? 0;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        _buildHeader(commande, statut),
        const SizedBox(height: 22),

        _buildSectionTitle(
          Icons.calendar_month_outlined,
          'Informations',
        ),
        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: _buildDateCard(
                icon: Icons.shopping_bag_outlined,
                label: 'Commandée le',
                date: _formaterDate(commande['dateCommande']),
                color: AppColors.orange,
                background: AppColors.lightOrange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildDateCard(
                icon: Icons.event_available_outlined,
                label: 'Retrait prévu',
                date: _formaterDate(commande['dateRetrait']),
                color: AppColors.secondary,
                background: AppColors.lightGreen,
              ),
            ),
          ],
        ),

        const SizedBox(height: 25),

        _buildSectionTitle(
          Icons.restaurant_menu,
          'Plats commandés',
          trailing: '${lignes.length} plat(s)',
        ),
        const SizedBox(height: 12),

        if (lignes.isEmpty)
          _buildEmptyLines()
        else
          ...lignes.map((ligne) => _buildPlatCard(ligne)),

        const SizedBox(height: 18),

        _buildTotalCard(montant),
      ],
    );
  }

  // En-tête de la commande
  Widget _buildHeader(
    Map<String, dynamic> commande,
    String statut,
  ) {
    final couleur = _couleurStatut(statut);

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.secondary,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -8,
            top: -10,
            child: Icon(
              Icons.receipt_long,
              size: 105,
              color: Colors.white.withValues(alpha: 0.09),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'RÉCAPITULATIF',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Commande #${commande['id']}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 17),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: couleur.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: couleur.withValues(alpha: 0.6),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _iconeStatut(statut),
                      color: Colors.white,
                      size: 17,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      _nomStatut(statut),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(
    IconData icon,
    String title, {
    String? trailing,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppColors.orange,
          size: 22,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        if (trailing != null)
          Text(
            trailing,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }

  Widget _buildDateCard({
    required IconData icon,
    required String label,
    required String date,
    required Color color,
    required Color background,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              color: color,
              size: 21,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            date,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // Carte d'un plat commandé
  Widget _buildPlatCard(dynamic ligne) {
    final prix = (ligne['prixUnitaire'] as num?)?.toDouble() ?? 0;

    final quantite = (ligne['quantite'] as num?)?.toInt() ?? 0;

    final sousTotal =
        (ligne['sousTotal'] as num?)?.toDouble() ?? prix * quantite;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.035),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.lightOrange,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.restaurant,
                  color: AppColors.orange,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  ligne['nomPlat']?.toString() ?? 'Plat',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(
              height: 1,
              color: AppColors.border,
            ),
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${prix.toStringAsFixed(2)} DT × $quantite',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              Text(
                '${sousTotal.toStringAsFixed(2)} DT',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyLines() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Text(
        'Aucun plat dans cette commande.',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: AppColors.textSecondary,
        ),
      ),
    );
  }

  // Total de la commande
  Widget _buildTotalCard(double montant) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.lightGreen,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: AppColors.secondary.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.receipt_long_outlined,
                color: AppColors.secondary,
                size: 22,
              ),
              const SizedBox(width: 9),
              const Expanded(
                child: Text(
                  'Total de la commande',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
              Text(
                '${montant.toStringAsFixed(2)} DT',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          const Divider(color: AppColors.secondary),
          const SizedBox(height: 8),
          const Row(
            children: [
              Icon(
                Icons.info_outline,
                color: AppColors.secondary,
                size: 17,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Conservez ce récapitulatif pour consulter les détails de votre commande.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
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
