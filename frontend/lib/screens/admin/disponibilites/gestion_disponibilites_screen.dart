
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/disponibilite_service.dart';

class GestionDisponibilitesScreen extends StatefulWidget {
  final Map<String, dynamic> menu;

  const GestionDisponibilitesScreen({
    super.key,
    required this.menu,
  });

  @override
  State<GestionDisponibilitesScreen> createState() =>
      _GestionDisponibilitesScreenState();
}

class _GestionDisponibilitesScreenState
    extends State<GestionDisponibilitesScreen> {
  final DisponibiliteService _service = DisponibiliteService();

  final Map<int, TextEditingController> _controllers = {};
  final Map<int, Map<String, dynamic>?> _disponibilites = {};

  bool _isLoading = true;
  bool _isSaving = false;
  String? _error;

  List<dynamic> get _plats => widget.menu['plats'] ?? [];

  String get _date => widget.menu['date'].toString();

  bool get _modifiable =>
      widget.menu['statut']?.toString() == 'BROUILLON';

  @override
  void initState() {
    super.initState();
    _chargerDisponibilites();
  }

  Future<void> _chargerDisponibilites() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      for (final element in _plats) {
        final plat = Map<String, dynamic>.from(element);
        final int platId = plat['id'];

        final disponibilite = await _service.getDisponibilite(
          platId: platId,
          date: _date,
        );

        _disponibilites[platId] = disponibilite;

        _controllers[platId]?.dispose();
        _controllers[platId] = TextEditingController(
          text: disponibilite == null
              ? ''
              : disponibilite['quantitePrevue'].toString(),
        );
      }

      if (!mounted) return;
      setState(() => _isLoading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Future<void> _enregistrerQuantite(Map<String, dynamic> plat) async {
    if (_isSaving) return;

    final int platId = plat['id'];
    final quantite = int.tryParse(
      _controllers[platId]!.text.trim(),
    );

    if (quantite == null || quantite < 0) {
      _message('Veuillez saisir une quantité valide.', erreur: true);
      return;
    }

    setState(() => _isSaving = true);

    try {
      final disponibilite = _disponibilites[platId];

      if (disponibilite == null) {
        await _service.creerDisponibilite(
          platId: platId,
          date: _date,
          quantitePrevue: quantite,
        );
      } else {
        await _service.modifierQuantitePrevue(
          id: disponibilite['id'],
          quantitePrevue: quantite,
        );
      }

      if (!mounted) return;

      _message('Quantité enregistrée pour ${plat['nom']}.');
      await _chargerDisponibilites();
    } catch (e) {
      _message(
        e.toString().replaceFirst('Exception: ', ''),
        erreur: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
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

  Widget _buildPlatCard(Map<String, dynamic> plat) {
    final int platId = plat['id'];
    final disponibilite = _disponibilites[platId];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              plat['nom'] ?? '',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            if (disponibilite != null) ...[
              Text(
                'Quantité réservée : ${disponibilite['quantiteReservee']}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
            ],
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controllers[platId],
                    enabled: _modifiable && !_isSaving,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Quantité prévue',
                      suffixText: 'unités',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                if (_modifiable) ...[
                  const SizedBox(width: 10),
                  IconButton.filled(
                    onPressed: _isSaving
                        ? null
                        : () => _enregistrerQuantite(plat),
                    icon: const Icon(Icons.save_outlined),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                    tooltip: 'Enregistrer',
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Gestion des disponibilités',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: _chargerDisponibilites,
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
                        onPressed: _chargerDisponibilites,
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
                            'Date : $_date',
                            style: const TextStyle(color: Colors.white70),
                          ),
                          if (!_modifiable)
                            const Padding(
                              padding: EdgeInsets.only(top: 8),
                              child: Text(
                                'Consultation uniquement : menu non modifiable.',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: _plats.isEmpty
                          ? const Center(
                              child: Text('Aucun plat dans ce menu.'),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              itemCount: _plats.length,
                              itemBuilder: (context, index) {
                                return _buildPlatCard(
                                  Map<String, dynamic>.from(_plats[index]),
                                );
                              },
                            ),
                    ),
                  ],
                ),
    );
  }
}
