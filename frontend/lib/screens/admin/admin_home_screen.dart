import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import 'plats/gestion_plats_screen.dart';
import 'commandes/gestion_commandes_screen.dart';
import 'menus/gestion_menu_screen.dart';
import '../../core/services/auth_service.dart';
import '../auth/login_screen.dart';


class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  Future<void> _logout(BuildContext context) async {
  final confirmer = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Déconnexion'),
      content: const Text('Voulez-vous vraiment vous déconnecter ?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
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

  if (!context.mounted) return;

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
        title: const Text(
          'Espace administrateur',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      actions: [
      TextButton.icon(
        onPressed: () => _logout(context),
        icon: const Icon(
          Icons.logout_rounded,
          color: AppColors.error,
        ),
        label: const Text(
          'Déconnexion',
          style: TextStyle(
            color: AppColors.error,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      const Padding(
        padding: EdgeInsets.only(left: 4, right: 16),
        child: CircleAvatar(
          backgroundColor: AppColors.lightGreen,
          child: Icon(
            Icons.admin_panel_settings,
            color: AppColors.primary,
          ),
        ),
      ),
    ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWelcomeBanner(),

            const SizedBox(height: 28),

            const Text(
              'Gestion de la cantine',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Accédez rapidement aux différentes fonctionnalités.',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: 20),

            _buildMenuCard(
              icon: Icons.restaurant,
              title: 'Gestion des plats',
              description: 'Ajouter, modifier et supprimer des plats.',
              color: AppColors.coral,
              backgroundColor: AppColors.lightCoral,
              //lien vers la page de gestion des plats
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const GestionPlatsScreen(),
                  ),
                );
              },
            ),

            _buildMenuCard(
            icon: Icons.menu_book,
            title: 'Gestion des menus',
            description: 'Créer, organiser et publier les menus.',
            color: AppColors.orange,
            backgroundColor: AppColors.lightOrange,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const GestionMenusScreen(),
                ),
    );
  },
),

            _buildMenuCard(
            icon: Icons.inventory_2_outlined,
            title: 'Disponibilités',
            description: 'Gérer les quantités et les disponibilités.',
            color: AppColors.freshGreen,
            backgroundColor: AppColors.lightGreen,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const GestionMenusScreen(),
                ),
    );
  },
),

            _buildMenuCard(
              icon: Icons.receipt_long,
              title: 'Commandes',
              description: 'Consulter et suivre les commandes des clients.',
              color: AppColors.blue,
              backgroundColor: const Color(0xFFEAF1F8),
              onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const GestionCommandesScreen(),
                ),
              );
            },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeBanner() {
    return Container(
      width: double.infinity,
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
            right: 0,
            top: 0,
            child: Icon(
              Icons.restaurant_menu,
              size: 85,
              color: Colors.white.withValues(alpha: 0.12),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Bonjour Administrateur ! 👋',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Gérez votre cantine facilement '
                'depuis votre espace.',
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.orange,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Administration',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

 
Widget _buildMenuCard({
  required IconData icon,
  required String title,
  required String description,
  required Color color,
  required Color backgroundColor,
  VoidCallback? onTap,
}) {
  return Card(
    margin: const EdgeInsets.only(bottom: 14),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 55,
              height: 55,
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: color, size: 29),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.arrow_forward_ios, size: 16, color: color),
          ],
        ),
      ),
    ),
  );
}
}
