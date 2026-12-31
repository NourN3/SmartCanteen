import 'dart:async';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/admin_menu_service.dart';
import '../../../core/services/plat_service.dart';

// Permet de consulter les plats actifs, d'ajouter des plats
// au menu et de retirer ceux déjà sélectionnés.

class MenuCompositionScreen extends StatefulWidget {
  final Map<String, dynamic> menu;

  const MenuCompositionScreen({
    super.key,
    required this.menu,
  });

  @override
  State<MenuCompositionScreen> createState() =>
      _MenuCompositionScreenState();
}

class _MenuCompositionScreenState extends State<MenuCompositionScreen> {
  final AdminMenuService _menuService = AdminMenuService();
  final PlatService _platService = PlatService();

  Timer? _refreshTimer;

  List<dynamic> _plats = [];
  List<dynamic> _platsSelectionnes = [];

  bool _isLoading = true;
  bool _isRefreshing = false;
  bool _isUpdating = false;

  String? _error;

  int get _menuId => widget.menu['id'] as int;

  String get _statut =>
      widget.menu['statut']?.toString() ?? 'BROUILLON';

  bool get _modifiable =>
      _statut == 'BROUILLON' || _statut == 'PUBLIE';

  @override
  void initState() {
    super.initState();

    _chargerDonnees();

    _refreshTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) {
        if (mounted && !_isRefreshing && !_isUpdating) {
          _chargerDonnees(silencieux: true);
        }
      },
    );
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _chargerDonnees({bool silencieux = false}) async {
    if (_isRefreshing || _isUpdating) return;

    _isRefreshing = true;

    if (!silencieux && mounted) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final results = await Future.wait([
        _platService.getPlatsActifs(),
        _menuService.getAllMenus(),
      ]);

      final menus = results[1] as List<dynamic>;

      final menuActuel = menus.firstWhere(
        (m) => m['id'] == _menuId,
        orElse: () => widget.menu,
      );

      if (!mounted) return;

      setState(() {
        _plats = results[0] as List<dynamic>;
        _platsSelectionnes = List<dynamic>.from(
          menuActuel['plats'] ?? [],
        );
        _isLoading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;

      // On conserve les données affichées en cas d'échec
      // d'une actualisation automatique.
      if (!silencieux) {
        setState(() {
          _error = e.toString().replaceFirst('Exception: ', '');
          _isLoading = false;
        });
      }
    } finally {
      _isRefreshing = false;
    }
  }

  bool _estSelectionne(int platId) {
    return _platsSelectionnes.any((p) => p['id'] == platId);
  }

  Future<void> _ajouterPlat(Map<String, dynamic> plat) async {
    if (_isUpdating || !_modifiable) return;

    setState(() => _isUpdating = true);

    try {
      await _menuService.ajouterPlatAuMenu(
        _menuId,
        plat['id'] as int,
      );

      if (!mounted) return;

      _message('${plat['nom']} ajouté au menu.');

    } catch (e) {
      if (!mounted) return;

      _message(
        e.toString().replaceFirst('Exception: ', ''),
        erreur: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isUpdating = false);
        await _chargerDonnees();
      }
    }
  }

  Future<void> _retirerPlat(Map<String, dynamic> plat) async {
    if (_isUpdating || !_modifiable) return;

    setState(() => _isUpdating = true);

    try {
      await _menuService.retirerPlatDuMenu(
        _menuId,
        plat['id'] as int,
      );

      if (!mounted) return;

      _message('${plat['nom']} retiré du menu.');

    } catch (e) {
      if (!mounted) return;

      _message(
        e.toString().replaceFirst('Exception: ', ''),
        erreur: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isUpdating = false);
        await _chargerDonnees();
      }
    }
  }

  void _message(String message, {bool erreur = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            erreur ? AppColors.error : AppColors.primary,
      ),
    );
  }

  IconData _iconeCategorie(String categorie) {
    switch (categorie) {
      case 'PLAT_PRINCIPAL':
        return Icons.restaurant;
      case 'DESSERT':
        return Icons.cake_outlined;
      case 'BOISSON':
        return Icons.local_cafe_outlined;
      case 'ACCOMPAGNEMENT':
        return Icons.rice_bowl_outlined;
      default:
        return Icons.fastfood;
    }
  }

  Color _couleurCategorie(String categorie) {
    switch (categorie) {
      case 'PLAT_PRINCIPAL':
        return AppColors.primary;
      case 'DESSERT':
        return AppColors.coral;
      case 'BOISSON':
        return AppColors.blue;
      case 'ACCOMPAGNEMENT':
        return AppColors.freshGreen;
      default:
        return AppColors.orange;
    }
  }

  String _nomCategorie(String categorie) {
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
        return categorie;
    }
  }

  Widget _buildPlatCard(Map<String, dynamic> plat) {
    final categorie = plat['categorie']?.toString() ?? '';
    final couleur = _couleurCategorie(categorie);
    final selectionne = _estSelectionne(plat['id'] as int);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: couleur.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _iconeCategorie(categorie),
                color: couleur,
                size: 25,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plat['nom'] ?? '',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _nomCategorie(categorie),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${(plat['prix'] as num).toStringAsFixed(3)} DT',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: !_modifiable || _isUpdating
                  ? null
                  : () => selectionne
                      ? _retirerPlat(plat)
                      : _ajouterPlat(plat),
              icon: Icon(
                selectionne
                    ? Icons.remove_circle
                    : Icons.add_circle,
                color: selectionne
                    ? AppColors.error
                    : AppColors.freshGreen,
                size: 28,
              ),
              tooltip: selectionne ? 'Retirer' : 'Ajouter',
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Composition du menu',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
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
                        onPressed: _chargerDonnees,
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            AppColors.primary,
                            AppColors.secondary,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.menu['titre'] ?? 'Menu',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${_platsSelectionnes.length} plat(s) sélectionné(s)',
                            style: const TextStyle(
                              color: Colors.white70,
                            ),
                          ),
                          if (!_modifiable)
                            const Padding(
                              padding: EdgeInsets.only(top: 8),
                              child: Text(
                                'Ce menu ne peut plus être modifié.',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Plats disponibles',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            '${_plats.length} plat(s)',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: _plats.isEmpty
                          ? const Center(
                              child: Text(
                                'Aucun plat actif disponible.',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(
                                16, 0, 16, 20,
                              ),
                              itemCount: _plats.length,
                              itemBuilder: (context, index) {
                                return _buildPlatCard(
                                  Map<String, dynamic>.from(
                                    _plats[index],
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
