import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/plat_service.dart';
import 'plats_form_screen.dart';

class GestionPlatsScreen extends StatefulWidget {
  const GestionPlatsScreen({super.key});

  @override
  State<GestionPlatsScreen> createState() => _GestionPlatsScreenState();
}

class _GestionPlatsScreenState extends State<GestionPlatsScreen> {
  final PlatService _platService = PlatService();

  List<dynamic> _plats = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _chargerPlats();
  }

  // Charger tous les plats
  Future<void> _chargerPlats() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final plats = await _platService.getAllPlats();

      if (!mounted) return;

      setState(() {
        _plats = plats;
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

  // Ouvrir le formulaire d'ajout ou de modification
  Future<void> _ouvrirFormulaire({Map<String, dynamic>? plat}) async {
    final resultat = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PlatFormScreen(plat: plat),
      ),
    );

    if (resultat == true) {
      _chargerPlats();
    }
  }

  // Supprimer un plat
  Future<void> _supprimerPlat(Map<String, dynamic> plat) async {
    final confirmation = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Text(
          'Supprimer ce plat ?',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        content: Text(
          'Voulez-vous vraiment désactiver "${plat['nom']}" ?',
          style: const TextStyle(
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Annuler',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmation != true) return;

    try {
      await _platService.supprimerPlat(plat['id'] as int);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Plat désactivé avec succès.'),
          backgroundColor: AppColors.secondary,
        ),
      );

      await _chargerPlats();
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

  // Icône selon la catégorie
  IconData _getCategorieIcon(String? categorie) {
    switch (categorie) {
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

  // Nom affiché de la catégorie
  String _getCategorieLabel(String? categorie) {
    switch (categorie) {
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

  // Couleur selon la catégorie
  Color _getCategorieColor(String? categorie) {
    switch (categorie) {
      case 'PLAT_PRINCIPAL':
        return AppColors.coral;
      case 'DESSERT':
        return AppColors.orange;
      case 'BOISSON':
        return AppColors.blue;
      case 'ACCOMPAGNEMENT':
        return AppColors.freshGreen;
      default:
        return AppColors.primary;
    }
  }

  Color _getCategorieBackground(String? categorie) {
    switch (categorie) {
      case 'PLAT_PRINCIPAL':
        return AppColors.lightCoral;
      case 'DESSERT':
        return AppColors.lightOrange;
      case 'BOISSON':
        return const Color(0xFFEAF1F8);
      case 'ACCOMPAGNEMENT':
        return AppColors.lightGreen;
      default:
        return AppColors.border;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Gestion des plats',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: _chargerPlats,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualiser',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _buildContent(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _ouvrirFormulaire(),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text(
          'Ajouter un plat',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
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
      return _buildErrorState();
    }

    if (_plats.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: _chargerPlats,
      color: AppColors.primary,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
        children: [
          _buildHeader(),
          const SizedBox(height: 22),

          ..._plats.map((plat) {
            return _buildPlatCard(
              Map<String, dynamic>.from(plat),
            );
          }),
        ],
      ),
    );
  }

  // En-tête de la liste
  Widget _buildHeader() {
    final actifs = _plats.where((p) => p['actif'] == true).length;
    final inactifs = _plats.length - actifs;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Votre catalogue',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Consultez et gérez les plats de votre cantine.',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildCounter(
                icon: Icons.restaurant,
                value: '${_plats.length}',
                label: 'Total',
                color: AppColors.primary,
                background: AppColors.lightGreen,
              ),
              const SizedBox(width: 10),
              _buildCounter(
                icon: Icons.check_circle_outline,
                value: '$actifs',
                label: 'Actifs',
                color: AppColors.secondary,
                background: AppColors.lightGreen,
              ),
              const SizedBox(width: 10),
              _buildCounter(
                icon: Icons.block,
                value: '$inactifs',
                label: 'Inactifs',
                color: AppColors.error,
                background: AppColors.lightRed,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCounter({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
    required Color background,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 5),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 19),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Carte d'un plat
  Widget _buildPlatCard(Map<String, dynamic> plat) {
    final categorie = plat['categorie']?.toString();
    final actif = plat['actif'] == true;
    final couleur = _getCategorieColor(categorie);

    final prix = double.tryParse(plat['prix'].toString()) ?? 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 13),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: _getCategorieBackground(categorie),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                _getCategorieIcon(categorie),
                color: couleur,
                size: 29,
              ),
            ),

            const SizedBox(width: 13),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plat['nom']?.toString() ?? '',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    _getCategorieLabel(categorie),
                    style: TextStyle(
                      fontSize: 12,
                      color: couleur,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    '${prix.toStringAsFixed(3)} DT',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),

                  const SizedBox(height: 7),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: actif
                          ? AppColors.lightGreen
                          : AppColors.lightRed,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      actif ? 'Actif' : 'Inactif',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: actif
                            ? AppColors.secondary
                            : AppColors.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 5),

            Column(
              children: [
                IconButton(
                  onPressed: () => _ouvrirFormulaire(plat: plat),
                  icon: const Icon(Icons.edit_outlined),
                  color: AppColors.blue,
                  tooltip: 'Modifier',
                ),
                IconButton(
                  onPressed: actif
                      ? () => _supprimerPlat(plat)
                      : null,
                  icon: const Icon(Icons.delete_outline),
                  color: AppColors.error,
                  tooltip: 'Désactiver',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // État vide
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(25),
              decoration: const BoxDecoration(
                color: AppColors.lightOrange,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.restaurant_menu,
                size: 55,
                color: AppColors.orange,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Aucun plat pour le moment',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Commencez par ajouter les plats proposés '
              'dans votre cantine.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 22),
            ElevatedButton.icon(
              onPressed: () => _ouvrirFormulaire(),
              icon: const Icon(Icons.add),
              label: const Text('Ajouter un plat'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // État d'erreur
  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 55,
              color: AppColors.error,
            ),
            const SizedBox(height: 15),
            const Text(
              'Impossible de charger les plats',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _chargerPlats,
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
}
