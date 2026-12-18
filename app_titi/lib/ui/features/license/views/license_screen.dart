import 'package:app_titi/domain/models/license_models.dart';
import 'package:app_titi/ui/core/titi_theme.dart';
import 'package:app_titi/ui/features/license/view_models/license_view_model.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Screen for displaying device ID, license expiration status, and offline activation.
class LicenseScreen extends StatefulWidget {
  /// Creates a [LicenseScreen].
  const LicenseScreen({
    super.key,
    required this.viewModel,
    this.onCheckUpdates,
  });

  /// Backing ViewModel.
  final LicenseViewModel viewModel;

  /// Optional callback to check GitHub Releases for app updates.
  final VoidCallback? onCheckUpdates;

  @override
  State<LicenseScreen> createState() => _LicenseScreenState();
}

class _LicenseScreenState extends State<LicenseScreen> {
  final TextEditingController _tokenController = TextEditingController();

  @override
  void dispose() {
    _tokenController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        final status = vm.status;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _StatusCard(status: status),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '1. Tu ID de Dispositivo',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: TitiTheme.navy,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Envía este código por WhatsApp a Estudia con TITI después de realizar tu pago para recibir tu clave personal.',
                          style: TextStyle(color: TitiTheme.slate),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: TitiTheme.sand,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: TitiTheme.border),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: SelectableText(
                                  vm.deviceId,
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: TitiTheme.navy,
                                    letterSpacing: 1.1,
                                  ),
                                ),
                              ),
                              OutlinedButton.icon(
                                onPressed: () async {
                                  await Clipboard.setData(
                                    ClipboardData(text: vm.deviceId),
                                  );
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'ID de Dispositivo copiado al portapapeles.',
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.copy_rounded, size: 18),
                                label: const Text('Copiar'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '2. Pegar código de licencia',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: TitiTheme.navy,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Funciona 100% sin internet. La licencia queda vinculada a este dispositivo hasta su fecha de vencimiento.',
                          style: TextStyle(color: TitiTheme.slate),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _tokenController,
                          minLines: 2,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            hintText: 'Pega aquí tu código (TITI1....)',
                            labelText: 'Código de licencia',
                          ),
                        ),
                        if (vm.feedbackMessage != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: vm.feedbackIsError
                                  ? TitiTheme.danger.withValues(alpha: 0.08)
                                  : TitiTheme.teal.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: vm.feedbackIsError
                                    ? TitiTheme.danger
                                    : TitiTheme.teal,
                              ),
                            ),
                            child: Text(
                              vm.feedbackMessage!,
                              style: TextStyle(
                                color: vm.feedbackIsError
                                    ? TitiTheme.danger
                                    : TitiTheme.teal,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 12,
                          runSpacing: 10,
                          children: [
                            FilledButton.icon(
                              onPressed: vm.isLoading
                                  ? null
                                  : () async {
                                      final ok = await vm.activateLicense(
                                        _tokenController.text,
                                      );
                                      if (ok) {
                                        _tokenController.clear();
                                      }
                                    },
                              icon: const Icon(Icons.verified_user_rounded),
                              label: Text(
                                vm.isLoading ? 'Verificando...' : 'Activar TITI',
                              ),
                            ),
                            if (status?.payload != null)
                              OutlinedButton.icon(
                                onPressed: vm.isLoading ? null : vm.clearLicense,
                                icon: const Icon(Icons.delete_outline_rounded),
                                label: const Text('Quitar licencia'),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                    leading: const Icon(
                      Icons.system_update_rounded,
                      color: TitiTheme.teal,
                    ),
                    title: const Text(
                      'Versión instalada: v1.2.0',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: TitiTheme.navy,
                      ),
                    ),
                    subtitle: const Text(
                      'Las actualizaciones conservan tu licencia y tu progreso.',
                    ),
                    trailing: widget.onCheckUpdates == null
                        ? null
                        : OutlinedButton(
                            onPressed: widget.onCheckUpdates,
                            child: const Text('Buscar'),
                          ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.status});

  final LicenseStatus? status;

  @override
  Widget build(BuildContext context) {
    final state = status?.state ?? LicenseState.unlicensed;
    final (Color accent, IconData icon, String title) = switch (state) {
      LicenseState.active => (
          TitiTheme.teal,
          Icons.check_circle_rounded,
          'Acceso completo activo',
        ),
      LicenseState.expired => (
          TitiTheme.danger,
          Icons.lock_clock_rounded,
          'Licencia vencida — Acceso bloqueado',
        ),
      LicenseState.clockTampered => (
          TitiTheme.danger,
          Icons.warning_amber_rounded,
          'Reloj del dispositivo alterado',
        ),
      LicenseState.invalid => (
          TitiTheme.danger,
          Icons.error_outline_rounded,
          'Licencia no válida',
        ),
      LicenseState.unlicensed => (
          TitiTheme.coral,
          Icons.explore_outlined,
          'Modo Vista Previa Gratuita',
        ),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: accent, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: accent,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    status?.message ??
                        'Puedes probar la lección de muestra en cada materia o activar tu licencia completa.',
                    style: const TextStyle(color: TitiTheme.navy, height: 1.4),
                  ),
                  if (state == LicenseState.active && status != null) ...[
                    const SizedBox(height: 10),
                    Chip(
                      label: Text('${status!.daysRemaining} días restantes'),
                      backgroundColor: TitiTheme.teal.withValues(alpha: 0.12),
                      side: BorderSide.none,
                      labelStyle: const TextStyle(
                        color: TitiTheme.teal,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
