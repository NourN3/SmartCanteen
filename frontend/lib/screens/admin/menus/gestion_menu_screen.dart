import 'package:material_ui/material_ui.dart';
import '../disponibilites/gestion_disponibilites_screen.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/admin_menu_service.dart';
import 'menu_form_screen.dart';
import 'menu_composition_screen.dart';

class GestionMenusScreen extends StatefulWidget {
  const GestionMenusScreen({super.key});

  @override
  State<GestionMenusScreen> createState() => _GestionMenusScreenState();
}

class _GestionMenusScreenState extends State<GestionMenusScreen> {
  final AdminMenuService _menuService = AdminMenuService();

  List<dynamic> _menus = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _chargerMenus();
  }


  Future<void> _ouvrirDisponibilites(
    Map<String, dynamic> menu) async {
  await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => GestionDisponibilitesScreen(menu: menu),
    ),
  );
}

  Future<void> _chargerMenus() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final menus = await _menuService.getAllMenus();

      menus.sort((a, b) =>
          DateTime.parse(a['date']).compareTo(DateTime.parse(b['date'])));

      if (!mounted) return;

      setState(() {
        _menus = menus;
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

  Future<void> _ouvrirFormulaire({Map<String, dynamic>? menu}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MenuFormScreen(menu: menu),
      ),
    );

    if (result == true) {
      _chargerMenus();
    }
  }

  Future<void> _ouvrirComposition(Map<String, dynamic> menu) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MenuCompositionScreen(menu: menu),
      ),
    );

    if (result == true) {
      _chargerMenus();
    }
  }

  Future<bool> _confirmer(String titre, String message) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(titre),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Retour'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Confirmer'),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _publierMenu(int id) async {
    final confirme = await _confirmer(
      'Publier le menu',
      'Voulez-vous publier ce menu ? Il sera visible par les clients.',
    );

    if (!confirme) return;

    try {
      await _menuService.publierMenu(id);
      _message('Menu publié avec succès.');
      _chargerMenus();
    } catch (e) {
      _message(e.toString().replaceFirst('Exception: ', ''), erreur: true);
    }
  }

  Future<void> _annulerMenu(int id) async {
    final confirme = await _confirmer(
      'Annuler le menu',
      'Les clients concernés seront notifiés de cette annulation. Continuer ?',
    );

    if (!confirme) return;

    try {
      await _menuService.annulerMenu(id);
      _message('Menu annulé. Les clients concernés seront notifiés.');
      _chargerMenus();
    } catch (e) {
      _message(e.toString().replaceFirst('Exception: ', ''), erreur: true);
    }
  }

  Future<void> _supprimerMenu(int id) async {
    final confirme = await _confirmer(
      'Supprimer le menu',
      'Voulez-vous supprimer définitivement ce brouillon ?',
    );

    if (!confirme) return;

    try {
      await _menuService.supprimerMenu(id);
      _message('Menu supprimé avec succès.');
      _chargerMenus();
    } catch (e) {
      _message(e.toString().replaceFirst('Exception: ', ''), erreur: true);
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

  Color _statutColor(String statut) {
    switch (statut) {
      case 'PUBLIE':
        return AppColors.freshGreen;
      case 'ANNULE':
        return AppColors.coral;
      default:
        return AppColors.orange;
    }
  }

  Color _statutBackground(String statut) {
    switch (statut) {
      case 'PUBLIE':
        return AppColors.lightGreen;
      case 'ANNULE':
        return AppColors.lightCoral;
      default:
        return AppColors.lightOrange;
    }
  }

  String _formatDate(String date) {
    final d = DateTime.parse(date);
    return '${d.day.toString().padLeft(2, '0')}/'
        '${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  Widget _buildMenuCard(Map<String, dynamic> menu) {
    final id = menu['id'] as int;
    final statut = menu['statut']?.toString() ?? 'BROUILLON';
    final plats = menu['plats'] as List? ?? [];

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.lightGreen,
                    borderRadius: BorderRadius.circular(12),
                    
                  ),
                  child: const Icon(
                    Icons.restaurant_menu,
                    color: AppColors.primary,
                    size: 25,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        menu['titre'] ?? 'Sans titre',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Date : ${_formatDate(menu['date'])}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _statutBackground(statut),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    statut,
                    style: TextStyle(
                      color: _statutColor(statut),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

              if (statut != 'ANNULE') ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _ouvrirDisponibilites(menu),
                    icon: const Icon(Icons.inventory_2_outlined),
                    label: const Text('Gérer les disponibilités'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.secondary,
                    ),
                  ),
                ),
              ],
            Row(
              children: [
                const Icon(
                  Icons.restaurant,
                  size: 17,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 7),
                Text(
                  '${plats.length} plat(s)',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                
                const Spacer(),
                TextButton.icon(
                  onPressed: () => _ouvrirComposition(menu),
                  icon: const Icon(Icons.edit_note, size: 18),
                  label: const Text('Composition'),
                ),
              ],
            ),

            const Divider(),

            if (statut != 'ANNULE') ...[
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                children: [
                  if (statut == 'BROUILLON') ...[
                    IconButton(
                      tooltip: 'Modifier',
                      onPressed: () => _ouvrirFormulaire(menu: menu),
                      icon: const Icon(
                        Icons.edit_outlined,
                        color: AppColors.primary,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Supprimer',
                      onPressed: () => _supprimerMenu(id),
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppColors.error,
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _publierMenu(id),
                      icon: const Icon(Icons.publish, size: 18),
                      label: const Text('Publier'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                  if (statut == 'PUBLIE')
                    TextButton.icon(
                      onPressed: () => _annulerMenu(id),
                      icon: const Icon(
                        Icons.cancel_outlined,
                        color: AppColors.error,
                      ),
                      label: const Text(
                        'Annuler',
                        style: TextStyle(color: AppColors.error),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 45, color: AppColors.error),
            const SizedBox(height: 12),
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _chargerMenus,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    if (_menus.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.restaurant_menu,
              size: 65,
              color: AppColors.textSecondary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 12),
            const Text(
              'Aucun menu pour le moment',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Créez votre premier menu.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _chargerMenus,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '${_menus.length} menu(s)',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          ..._menus.map((menu) => _buildMenuCard(
                Map<String, dynamic>.from(menu),
              )),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Gestion des menus',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: _chargerMenus,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _buildContent(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _ouvrirFormulaire(),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Créer un menu'),
      ),
    );
  }
}
