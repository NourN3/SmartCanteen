
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/plat_service.dart';

class PlatFormScreen extends StatefulWidget {
  final Map<String, dynamic>? plat;

  const PlatFormScreen({super.key, this.plat});

  @override
  State<PlatFormScreen> createState() => _PlatFormScreenState();
}

class _PlatFormScreenState extends State<PlatFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _platService = PlatService();

  final _nomController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _prixController = TextEditingController();

  String? _categorie;
  bool _actif = true;
  bool _isSaving = false;

  bool get _isEditing => widget.plat != null;

  final Map<String, String> _categories = {
    'PLAT_PRINCIPAL': 'Plat principal',
    'DESSERT': 'Dessert',
    'BOISSON': 'Boisson',
    'ACCOMPAGNEMENT': 'Accompagnement',
  };

  @override
  void initState() {
    super.initState();

    if (_isEditing) {
      final plat = widget.plat!;
      _nomController.text = plat['nom'] ?? '';
      _descriptionController.text = plat['description'] ?? '';
      _prixController.text = plat['prix']?.toString() ?? '';
      _categorie = plat['categorie'];
      _actif = plat['actif'] == true;
    }
  }

  @override
  void dispose() {
    _nomController.dispose();
    _descriptionController.dispose();
    _prixController.dispose();
    super.dispose();
  }

  Future<void> _enregistrer() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final plat = {
      'nom': _nomController.text.trim(),
      'description': _descriptionController.text.trim(),
      'prix': double.parse(_prixController.text.replaceAll(',', '.')),
      'categorie': _categorie,
      'actif': _actif,
    };

    try {
      if (_isEditing) {
        await _platService.modifierPlat(widget.plat!['id'] as int, plat);
      } else {
        await _platService.ajouterPlat(plat);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Plat modifié avec succès.'
                : 'Plat ajouté avec succès.',
          ),
          backgroundColor: AppColors.secondary,
        ),
      );

      Navigator.pop(context, true);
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
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  InputDecoration _decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: AppColors.secondary),
      filled: true,
      fillColor: AppColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.secondary,
          width: 1.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_isEditing ? 'Modifier un plat' : 'Ajouter un plat'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.secondary],
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.restaurant_menu,
                    color: Colors.white,
                    size: 35,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      _isEditing
                          ? 'Modifiez les informations de votre plat.'
                          : 'Ajoutez un nouveau plat au catalogue.',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Informations du plat',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller: _nomController,
              decoration: _decoration('Nom du plat', Icons.restaurant),
              maxLength: 100,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Le nom est obligatoire.';
                }
                return null;
              },
            ),

            const SizedBox(height: 14),

            TextFormField(
              controller: _descriptionController,
              decoration: _decoration(
                'Description (facultative)',
                Icons.description_outlined,
              ),
              maxLength: 500,
              maxLines: 3,
            ),

            const SizedBox(height: 14),

            TextFormField(
              controller: _prixController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: _decoration('Prix (DT)', Icons.payments_outlined),
              validator: (value) {
                final prix = double.tryParse(
                  (value ?? '').replaceAll(',', '.'),
                );
                if (prix == null || prix <= 0) {
                  return 'Saisissez un prix valide supérieur à zéro.';
                }
                return null;
              },
            ),

            const SizedBox(height: 14),

            DropdownButtonFormField<String>(
              value: _categorie,
              decoration: _decoration(
                'Catégorie',
                Icons.category_outlined,
              ),
              items: _categories.entries.map((entry) {
                return DropdownMenuItem(
                  value: entry.key,
                  child: Text(entry.value),
                );
              }).toList(),
              onChanged: (value) => setState(() => _categorie = value),
              validator: (value) =>
                  value == null ? 'Choisissez une catégorie.' : null,
            ),

            const SizedBox(height: 18),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Plat actif',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  _actif
                      ? 'Ce plat est disponible dans le catalogue.'
                      : 'Ce plat est désactivé.',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                value: _actif,
                activeColor: AppColors.secondary,
                onChanged: (value) => setState(() => _actif = value),
              ),
            ),

            const SizedBox(height: 28),

            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : _enregistrer,
                icon: _isSaving
                    ? const SizedBox(
                        width: 19,
                        height: 19,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.check),
                label: Text(
                  _isSaving
                      ? 'Enregistrement...'
                      : 'Enregistrer',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
