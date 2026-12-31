import 'package:material_ui/material_ui.dart';
import '../../core/services/auth_service.dart';
import '../auth/login_screen.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/menu_service.dart';
import 'menu_detail_screen.dart';
import 'mes_commandes_screen.dart';
import '../../core/services/notification_service.dart';
import 'notifications/notifications_screen.dart';


class ClientHomeScreen extends StatefulWidget {
  const ClientHomeScreen({super.key});

  @override
  State<ClientHomeScreen> createState() => _ClientHomeScreenState();
}

class _ClientHomeScreenState extends State<ClientHomeScreen> {
  final MenuService _menuService = MenuService();

  final NotificationService _notificationService = NotificationService();

  int _notificationsNonLues = 0;

//notifications
  Future<void> _chargerNotifications() async {
    try {
      final notifications =
          await _notificationService.getNotifications();

      if (!mounted) return;

      setState(() {
        _notificationsNonLues = notifications
            .where((n) => n['lu'] == false)
            .length;
      });
    } catch (e) {
      // On conserve l'accueil même si les notifications ne sont pas disponibles.
    }
  }

  List<dynamic> _menus = [];
  bool _isLoading = true;
  String? _error;

  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _chargerMenus();
    _chargerNotifications();

  }

  Future<void> _chargerMenus() async {
    try {
      final menus = await _menuService.getMenusPublies();

      if (!mounted) return;

      setState(() {
        _menus = menus;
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

  Future<void> _logout() async {
  final confirmer = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Déconnexion'),
      content: const Text('Voulez-vous vraiment vous déconnecter ?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.error,
          ),
          child: const Text('Déconnexion'),
        ),
      ],
    ),
  );

  if (confirmer != true) return;

  await AuthService().logout();

  if (!mounted) return;

  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(
      builder: (_) => const LoginScreen(),
    ),
    (route) => false,
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        titleSpacing: 20,
        title: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.coral,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.restaurant_menu,
                color: Colors.white,
                size: 25,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'SmartCanteen',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
        actions: [
  if (_selectedIndex == 0)
    IconButton(
      onPressed: _chargerMenus,
      icon: const Icon(
        Icons.refresh_rounded,
        color: AppColors.primary,
      ),
      tooltip: 'Actualiser',
    ),

  IconButton(
    onPressed: () async {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const NotificationsScreen(),
        ),
      );

      _chargerNotifications();
    },
    tooltip: 'Notifications',
    icon: Stack(
      clipBehavior: Clip.none,
      children: [
        const Icon(
          Icons.notifications_outlined,
          color: AppColors.primary,
          size: 27,
        ),
        if (_notificationsNonLues > 0)
          Positioned(
            right: -6,
            top: -5,
            child: Container(
              padding: const EdgeInsets.all(4),
              constraints: const BoxConstraints(
                minWidth: 18,
                minHeight: 18,
              ),
              decoration: const BoxDecoration(
                color: AppColors.coral,
                shape: BoxShape.circle,
              ),
              child: Text(
                _notificationsNonLues > 9
                    ? '9+'
                    : '$_notificationsNonLues',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    ),
  ),
  
 // btn decnx
  IconButton(
    tooltip: 'Déconnexion',
    onPressed: _logout,
    icon: const Icon(
      Icons.logout_rounded,
      color: AppColors.error,
    ),
  ),
  const SizedBox(width: 8),
],
      ),

      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildMenusPage(),
          const MesCommandesScreen(),
        ],
      ),

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(color: AppColors.border),
          ),
        ),
        child: NavigationBar(
          height: 70,
          backgroundColor: AppColors.surface,
          indicatorColor: AppColors.lightGreen,
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.restaurant_menu_outlined),
              selectedIcon: Icon(Icons.restaurant_menu),
              label: 'Menus',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long),
              label: 'Mes commandes',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenusPage() {
    return RefreshIndicator(
      color: AppColors.secondary,
      onRefresh: _chargerMenus,
      child: _buildContent(),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.secondary,
        ),
      );
    }

    if (_error != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(25),
        children: [
          const SizedBox(height: 100),
          const Icon(
            Icons.error_outline,
            size: 55,
            color: AppColors.error,
          ),
          const SizedBox(height: 15),
          Center(child: Text(_error!)),
          Center(
            child: TextButton(
              onPressed: _chargerMenus,
              child: const Text('Réessayer'),
            ),
          ),
        ],
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 25),
      children: [
        _buildWelcomeBanner(),

        const SizedBox(height: 28),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              const Icon(
                Icons.restaurant,
                color: AppColors.secondary,
                size: 27,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Nos menus',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
              Text(
                '${_menus.length} menu(s)',
                style: const TextStyle(
                  color: AppColors.secondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        if (_menus.isEmpty)
          _buildEmptyState()
        else
          ..._menus.asMap().entries.map((entry) {
            return _buildMenuCard(entry.value, entry.key);
          }),
      ],
    );
  }

  // Bannière de bienvenue
  Widget _buildWelcomeBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      height: 165,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.secondary,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -15,
            bottom: -25,
            child: Icon(
              Icons.restaurant,
              size: 165,
              color: Colors.white.withOpacity(0.12),
            ),
          ),
          Positioned(
            right: 105,
            top: 15,
            child: Icon(
              Icons.soup_kitchen,
              size: 48,
              color: AppColors.orange.withOpacity(0.9),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Bonjour ! 👋',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 9),
                const SizedBox(
                  width: 220,
                  child: Text(
                    'De bons repas vous attendent aujourd’hui !',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 13),
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.orange,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Carte menu sans photo
  Widget _buildMenuCard(dynamic menu, int index) {
    final colors = [
      AppColors.coral,
      AppColors.orange,
      AppColors.freshGreen,
      AppColors.blue,
    ];

    final color = colors[index % colors.length];

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 15),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 55,
                height: 55,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Icon(
                  Icons.restaurant_menu,
                  color: color,
                  size: 30,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  menu['titre'] ?? 'Menu',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.freshGreen,
                size: 23,
              ),
            ],
          ),

          const SizedBox(height: 17),

          SizedBox(
            width: double.infinity,
            height: 47,
            child: FilledButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MenuDetailScreen(menu: menu),
                  ),
                );
              },
              icon: const Icon(Icons.restaurant, size: 19),
              label: const Text(
                'Découvrir les plats',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.orange,
                foregroundColor: AppColors.primary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 35),
      child: Column(
        children: [
          const Icon(
            Icons.restaurant_menu,
            size: 65,
            color: AppColors.orange,
          ),
          const SizedBox(height: 14),
          const Text(
            'Aucun menu publié pour le moment.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: _chargerMenus,
            icon: const Icon(Icons.refresh),
            label: const Text('Actualiser'),
          ),
        ],
      ),
    );
  }
}
