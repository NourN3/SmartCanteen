
import 'package:material_ui/material_ui.dart';

import '../../core/services/commande_service.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/disponibilite_service.dart';

class MenuDetailScreen extends StatefulWidget {
  final Map<String, dynamic> menu;

  const MenuDetailScreen({
    super.key,
    required this.menu,
  });

  @override
  State<MenuDetailScreen> createState() => _MenuDetailScreenState();
}

class _MenuDetailScreenState extends State<MenuDetailScreen> {
  final DisponibiliteService _disponibiliteService =
      DisponibiliteService();
  final CommandeService _commandeService = CommandeService();

  bool _isSubmitting = false;
  bool? _commandable;
  bool _isCheckingCommande = true;
  String? _commandeError;

  Map<int, Map<String, dynamic>?> _disponibilites = {};
  final Map<int, int> _quantitesSelectionnees = {};

  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _chargerDisponibilites();
    _verifierCommande();
  }

  // Icône selon la catégorie
  IconData _getCategorieIcon(String? categorie) {
    switch (categorie?.toUpperCase()) {
      case 'PLAT_PRINCIPAL':
        return Icons.restaurant;
      case 'DESSERT':
        return Icons.cake;
      case 'BOISSON':
        return Icons.local_cafe;
      case 'ACCOMPAGNEMENT':
        return Icons.rice_bowl;
      default:
        return Icons.restaurant_menu;
    }
  }

  // Couleur selon la catégorie
  Color _getCategorieColor(String? categorie) {
    switch (categorie?.toUpperCase()) {
      case 'PLAT_PRINCIPAL':
        return AppColors.coral;
      case 'DESSERT':
        return AppColors.orange;
      case 'BOISSON':
        return AppColors.blue;
      case 'ACCOMPAGNEMENT':
        return AppColors.freshGreen;
      default:
        return AppColors.secondary;
    }
  }

  Color _getCategorieBackground(String? categorie) {
    switch (categorie?.toUpperCase()) {
      case 'PLAT_PRINCIPAL':
        return AppColors.lightCoral;
      case 'DESSERT':
        return AppColors.lightOrange;
      case 'BOISSON':
        return const Color(0xFFE8F0F9);
      case 'ACCOMPAGNEMENT':
        return AppColors.lightGreen;
      default:
        return AppColors.lightGreen;
    }
  }

  String _getCategorieLabel(String? categorie) {
    switch (categorie?.toUpperCase()) {
      case 'PLAT_PRINCIPAL':
        return 'Plat principal';
      case 'DESSERT':
        return 'Dessert';
      case 'BOISSON':
        return 'Boisson';
      case 'ACCOMPAGNEMENT':
        return 'Accompagnement';
      default:
        return 'Autre';
    }
  }

  Future<void> _verifierCommande() async {
    try {
      final menuId = (widget.menu['id'] as num).toInt();

      final resultat =
          await _commandeService.estCommandable(menuId);

      if (!mounted) return;

      setState(() {
        _commandable = resultat;
        _isCheckingCommande = false;
        _commandeError = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _commandable = false;
        _isCheckingCommande = false;
        _commandeError = e.toString();
      });
    }
  }

  Future<void> _chargerDisponibilites() async {
    try {
      final plats = widget.menu['plats'] as List<dynamic>? ?? [];
      final date = widget.menu['date'].toString();

      final resultats = await Future.wait(
        plats.map((plat) async {
          final platId = (plat['id'] as num).toInt();

          try {
            final disponibilite =
                await _disponibiliteService.getDisponibilite(
              platId: platId,
              date: date,
            );

            return MapEntry(platId, disponibilite);
          } catch (e) {
            throw Exception(
              'Impossible de récupérer la disponibilité du plat ${plat['nom']}. $e',
            );
          }
        }),
      );

      if (!mounted) return;

      setState(() {
        _disponibilites = Map.fromEntries(resultats);
        _isLoading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  int _quantiteDisponible(int platId) {
    final disponibilite = _disponibilites[platId];

    if (disponibilite == null) return 0;

    final prevue =
        disponibilite['quantitePrevue'] as num? ?? 0;
    final reservee =
        disponibilite['quantiteReservee'] as num? ?? 0;

    return (prevue - reservee).toInt();
  }

  void _augmenterQuantite(int platId) {
    final disponible = _quantiteDisponible(platId);
    final actuelle = _quantitesSelectionnees[platId] ?? 0;

    if (actuelle < disponible) {
      setState(() {
        _quantitesSelectionnees[platId] = actuelle + 1;
      });
    }
  }

  void _diminuerQuantite(int platId) {
    final actuelle = _quantitesSelectionnees[platId] ?? 0;

    if (actuelle > 0) {
      setState(() {
        _quantitesSelectionnees[platId] = actuelle - 1;
      });
    }
  }

  int _calculerNombrePortions() {
    return _quantitesSelectionnees.values.fold(
      0,
      (total, quantite) => total + quantite,
    );
  }

  double _calculerTotal(List<dynamic> plats) {
    double total = 0;

    for (final plat in plats) {
      final platId = (plat['id'] as num).toInt();
      final quantite = _quantitesSelectionnees[platId] ?? 0;
      final prix = (plat['prix'] as num?)?.toDouble() ?? 0;

      total += prix * quantite;
    }

    return total;
  }

  Future<void> _passerCommande() async {
    if (_isSubmitting) return;

    final menuId = (widget.menu['id'] as num).toInt();

    final lignes = _quantitesSelectionnees.entries
        .where((entry) => entry.value > 0)
        .map((entry) => {
              'platId': entry.key,
              'quantite': entry.value,
            })
        .toList();

    if (lignes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner au moins un plat.'),
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      await _commandeService.creerCommande(
        menuId: menuId,
        lignes: lignes,
      );

      if (!mounted) return;

      setState(() {
        _quantitesSelectionnees.clear();
        _isSubmitting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Votre commande a été créée avec succès !'),
          backgroundColor: AppColors.secondary,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isSubmitting = false;
      });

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

  @override
  Widget build(BuildContext context) {
    final plats = widget.menu['plats'] as List<dynamic>? ?? [];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          widget.menu['titre'] ?? 'Détail du menu',
          style: const TextStyle(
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
      body: _buildBody(plats),
      bottomNavigationBar:
          !_isLoading && _error == null && plats.isNotEmpty
              ? _buildResumeCommande(plats)
              : null,
    );
  }

  // Résumé de la commande
  Widget _buildResumeCommande(List<dynamic> plats) {
    final nombrePortions = _calculerNombrePortions();
    final total = _calculerTotal(plats);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 15,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.lightOrange,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(
                    Icons.shopping_bag_outlined,
                    color: AppColors.orange,
                    size: 25,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$nombrePortions portion(s) sélectionnée(s)',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${total.toStringAsFixed(2)} DT',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const Text(
                  'Total',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),

            if (_isCheckingCommande)
              const CircularProgressIndicator(
                color: AppColors.primary,
              )
            else if (_commandeError != null)
              const Text(
                'Impossible de vérifier la période de commande.',
                style: TextStyle(
                  color: AppColors.error,
                  fontSize: 13,
                ),
              )
            else if (_commandable == true)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: nombrePortions > 0 && !_isSubmitting
                      ? _passerCommande
                      : null,
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.shopping_cart_outlined),
                  label: Text(
                    _isSubmitting
                        ? 'Création en cours...'
                        : 'Commander',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.border,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 0,
                  ),
                ),
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: AppColors.lightRed,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.lock_clock,
                      color: AppColors.error,
                      size: 19,
                    ),
                    SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'La période de commande est terminée.',
                        style: TextStyle(
                          color: AppColors.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(List<dynamic> plats) {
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
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: AppColors.error,
                size: 48,
              ),
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  setState(() {
                    _isLoading = true;
                    _error = null;
                  });
                  _chargerDisponibilites();
                },
                child: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      );
    }

    if (plats.isEmpty) {
      return const Center(
        child: Text(
          'Aucun plat dans ce menu.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 15,
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        _buildHeader(plats.length),
        const SizedBox(height: 24),

        ...plats.map((plat) {
          final platId = (plat['id'] as num).toInt();
          final disponibilite = _disponibilites[platId];
          final disponible = _quantiteDisponible(platId);
          final actif = plat['actif'] == true;

          final estDisponible =
              disponibilite != null && disponible > 0 && actif;

          final quantite = _quantitesSelectionnees[platId] ?? 0;

          return _buildPlatCard(
            plat: plat,
            platId: platId,
            disponibilite: disponibilite,
            disponible: disponible,
            actif: actif,
            estDisponible: estDisponible,
            quantite: quantite,
          );
        }),
      ],
    );
  }

  // En-tête du menu
  Widget _buildHeader(int nombrePlats) {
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
            right: -5,
            top: -8,
            child: Icon(
              Icons.restaurant,
              size: 95,
              color: Colors.white.withValues(alpha: 0.10),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'AU MENU AUJOURD\'HUI',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    letterSpacing: 1,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'Découvrez notre menu',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 9),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    color: AppColors.orange,
                    size: 16,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    'Date : ${widget.menu['date']}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 13),
              Row(
                children: [
                  const Icon(
                    Icons.restaurant_menu,
                    color: AppColors.orange,
                    size: 17,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    '$nombrePlats plats proposés',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Carte individuelle d'un plat
  Widget _buildPlatCard({
    required dynamic plat,
    required int platId,
    required Map<String, dynamic>? disponibilite,
    required int disponible,
    required bool actif,
    required bool estDisponible,
    required int quantite,
  }) {
    final categorie = plat['categorie']?.toString();
    final couleur = _getCategorieColor(categorie);
    final couleurFond = _getCategorieBackground(categorie);
    final nom = plat['nom']?.toString() ?? 'Plat';
    final description = plat['description']?.toString() ?? '';
    final prix = (plat['prix'] as num?)?.toDouble() ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.border,
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 65,
                  height: 65,
                  decoration: BoxDecoration(
                    color: couleurFond,
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Icon(
                    _getCategorieIcon(categorie),
                    color: couleur,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nom,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (description.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Text(
                          description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: couleurFond,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _getCategorieLabel(categorie),
                          style: TextStyle(
                            color: couleur,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Prix',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                Text(
                  '${prix.toStringAsFixed(2)} DT',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const Padding(
              padding: EdgeInsets.symmetric(vertical: 13),
              child: Divider(
                height: 1,
                color: AppColors.border,
              ),
            ),

            if (!actif)
              _buildStatut(
                Icons.block,
                'Plat désactivé',
                AppColors.error,
                AppColors.lightRed,
              )
            else if (disponibilite == null)
              _buildStatut(
                Icons.info_outline,
                'Disponibilité non renseignée',
                AppColors.error,
                AppColors.lightRed,
              )
            else
              _buildStatut(
                estDisponible
                    ? Icons.check_circle
                    : Icons.remove_circle,
                estDisponible
                    ? '$disponible portions disponibles'
                    : 'Épuisé',
                estDisponible
                    ? AppColors.secondary
                    : AppColors.error,
                estDisponible
                    ? AppColors.lightGreen
                    : AppColors.lightRed,
              ),

            if (estDisponible) ...[
              const SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Flexible(
                    child: Text(
                      'Quantité souhaitée',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildQuantityButton(
                        icon: Icons.remove,
                        color: AppColors.coral,
                        onPressed: quantite > 0
                            ? () => _diminuerQuantite(platId)
                            : null,
                      ),
                      Container(
                        width: 43,
                        alignment: Alignment.center,
                        margin: const EdgeInsets.symmetric(
                          horizontal: 10,
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Text(
                          '$quantite',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      _buildQuantityButton(
                        icon: Icons.add,
                        color: AppColors.secondary,
                        onPressed: quantite < disponible
                            ? () => _augmenterQuantite(platId)
                            : null,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatut(
    IconData icon,
    String message,
    Color color,
    Color background,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 17),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              message,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityButton({
    required IconData icon,
    required Color color,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      width: 38,
      height: 38,
      child: Material(
        color: onPressed == null ? AppColors.border : color,
        borderRadius: BorderRadius.circular(11),
        child: InkWell(
          borderRadius: BorderRadius.circular(11),
          onTap: onPressed,
          child: Icon(
            icon,
            color: onPressed == null
                ? AppColors.textSecondary
                : Colors.white,
            size: 20,
          ),
        ),
      ),
    );
  }
}
