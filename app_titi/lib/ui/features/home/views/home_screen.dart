import 'dart:io';

import 'package:app_titi/data/services/app_update_service.dart';
import 'package:app_titi/domain/models/curriculum_models.dart';
import 'package:app_titi/domain/models/license_models.dart';
import 'package:app_titi/ui/core/titi_theme.dart';
import 'package:app_titi/ui/features/arcade/views/arcade_hub_screen.dart';
import 'package:app_titi/ui/features/exam/view_models/exam_view_model.dart';
import 'package:app_titi/ui/features/exam/views/exam_simulator_screen.dart';
import 'package:app_titi/ui/features/home/view_models/home_view_model.dart';
import 'package:app_titi/ui/features/home/views/module_detail_screen.dart';
import 'package:app_titi/ui/features/license/view_models/license_view_model.dart';
import 'package:app_titi/ui/features/license/views/license_screen.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Responsive main shell for TITI supporting Android and Windows desktop layouts.
class HomeScreen extends StatefulWidget {
  /// Creates a [HomeScreen].
  const HomeScreen({
    super.key,
    required this.homeViewModel,
    required this.examViewModel,
    required this.licenseViewModel,
    this.autoCheckUpdates = true,
  });

  /// Study modules, Arcade, XP, and update ViewModel.
  final HomeViewModel homeViewModel;

  /// Timed exam simulator ViewModel.
  final ExamViewModel examViewModel;

  /// Offline licensing ViewModel.
  final LicenseViewModel licenseViewModel;

  /// Whether to run a background GitHub Releases check on startup.
  final bool autoCheckUpdates;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const double _largeScreenBreakpoint = 720;
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    if (widget.autoCheckUpdates) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.homeViewModel.checkForUpdates();
      });
    }
  }

  Future<void> _handleUpdateTap(AppUpdateInfo info) async {
    final service = widget.homeViewModel.updateService;
    if (Platform.isWindows && info.windowsZipUrl != null) {
      double progress = 0;
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: Text('Actualizando a v${info.latestVersion}...'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Descargando la nueva versión de TITI. Tu licencia y progreso se conservarán intactos.',
                  ),
                  const SizedBox(height: 14),
                  LinearProgressIndicator(
                    value: progress > 0 ? progress : null,
                    color: TitiTheme.coral,
                  ),
                ],
              ),
            );
          },
        ),
      );
      final ok = await service.downloadAndInstallWindowsUpdate(
        info,
        onProgress: (p) => progress = p,
      );
      if (!ok && mounted) {
        Navigator.of(context).pop();
        await service.openExternalUrl(info.releaseUrl);
      }
      return;
    }

    final url = (Platform.isAndroid && info.androidApkUrl != null)
        ? info.androidApkUrl!
        : info.releaseUrl;
    final opened = await service.openExternalUrl(url);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Abre este enlace para actualizar: ${info.releaseUrl}'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.homeViewModel,
        widget.licenseViewModel,
      ]),
      builder: (context, _) {
        final hasFullAccess = widget.licenseViewModel.hasFullAccess;
        final licenseStatus = widget.licenseViewModel.status;
        final updateInfo = widget.homeViewModel.availableUpdate;

        final body = switch (_selectedTab) {
          0 => _SubjectFeed(
              subject: SubjectArea.matematicas,
              homeViewModel: widget.homeViewModel,
              hasFullAccess: hasFullAccess,
              licenseStatus: licenseStatus,
              updateInfo: updateInfo,
              onUpdateTap: _handleUpdateTap,
              onGoToLicense: () => setState(() => _selectedTab = 4),
            ),
          1 => _SubjectFeed(
              subject: SubjectArea.lenguaje,
              homeViewModel: widget.homeViewModel,
              hasFullAccess: hasFullAccess,
              licenseStatus: licenseStatus,
              updateInfo: updateInfo,
              onUpdateTap: _handleUpdateTap,
              onGoToLicense: () => setState(() => _selectedTab = 4),
            ),
          2 => ArcadeHubScreen(
              homeViewModel: widget.homeViewModel,
              hasFullAccess: hasFullAccess,
              onGoToLicense: () => setState(() => _selectedTab = 4),
            ),
          3 => ExamSimulatorScreen(
              viewModel: widget.examViewModel,
              hasFullAccess: hasFullAccess,
              onGoToLicense: () => setState(() => _selectedTab = 4),
            ),
          _ => LicenseScreen(
              viewModel: widget.licenseViewModel,
              onCheckUpdates: () async {
                final found = await widget.homeViewModel.checkForUpdates();
                if (!context.mounted) return;
                if (found != null) {
                  await _handleUpdateTap(found);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Ya tienes la última versión disponible (o estás sin conexión).',
                      ),
                    ),
                  );
                }
              },
            ),
        };

        return LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= _largeScreenBreakpoint;
            return Scaffold(
              appBar: AppBar(
                title: Row(
                  children: [
                    ClipOval(
                      child: Image.asset(
                        'assets/images/titi_hero.jpg',
                        width: 34,
                        height: 34,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Flexible(
                      child: Text(
                        'TITI · Estudia con TITI',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                actions: [
                  if (widget.homeViewModel.streakDays > 0 && isWide)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Chip(
                        avatar: const Icon(
                          Icons.local_fire_department_rounded,
                          size: 16,
                          color: TitiTheme.coral,
                        ),
                        label: Text('${widget.homeViewModel.streakDays}d'),
                        backgroundColor: TitiTheme.sand,
                        side: BorderSide.none,
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: ActionChip(
                      avatar: Icon(
                        hasFullAccess
                            ? Icons.verified_rounded
                            : Icons.lock_open_rounded,
                        size: 16,
                        color: hasFullAccess ? TitiTheme.teal : TitiTheme.coral,
                      ),
                      label: Text(
                        hasFullAccess
                            ? '${licenseStatus?.daysRemaining ?? 0}d activos'
                            : 'Vista previa',
                      ),
                      backgroundColor: TitiTheme.sand,
                      side: BorderSide.none,
                      onPressed: () => setState(() => _selectedTab = 4),
                    ),
                  ),
                ],
              ),
              body: isWide
                  ? Row(
                      children: [
                        NavigationRail(
                          minWidth: 104,
                          selectedIndex: _selectedTab,
                          onDestinationSelected: (i) {
                            widget.homeViewModel.loadProgress();
                            setState(() => _selectedTab = i);
                          },
                          backgroundColor: TitiTheme.sand,
                          labelType: NavigationRailLabelType.all,
                          destinations: const [
                            NavigationRailDestination(
                              icon: Icon(Icons.calculate_outlined),
                              selectedIcon: Icon(Icons.calculate_rounded),
                              label: Text('Matemáticas'),
                            ),
                            NavigationRailDestination(
                              icon: Icon(Icons.menu_book_outlined),
                              selectedIcon: Icon(Icons.menu_book_rounded),
                              label: Text('Lenguaje'),
                            ),
                            NavigationRailDestination(
                              icon: Icon(Icons.sports_esports_outlined),
                              selectedIcon: Icon(Icons.sports_esports_rounded),
                              label: Text('Arcade'),
                            ),
                            NavigationRailDestination(
                              icon: Icon(Icons.quiz_outlined),
                              selectedIcon: Icon(Icons.quiz_rounded),
                              label: Text('Simulador'),
                            ),
                            NavigationRailDestination(
                              icon: Icon(Icons.vpn_key_outlined),
                              selectedIcon: Icon(Icons.vpn_key_rounded),
                              label: Text('Licencia'),
                            ),
                          ],
                        ),
                        const VerticalDivider(width: 1, color: TitiTheme.border),
                        Expanded(child: body),
                      ],
                    )
                  : body,
              bottomNavigationBar: isWide
                  ? null
                  : NavigationBar(
                      selectedIndex: _selectedTab,
                      onDestinationSelected: (i) {
                        widget.homeViewModel.loadProgress();
                        setState(() => _selectedTab = i);
                      },
                      backgroundColor: TitiTheme.surface,
                      destinations: const [
                        NavigationDestination(
                          icon: Icon(Icons.calculate_outlined),
                          selectedIcon: Icon(Icons.calculate_rounded),
                          label: 'Mate',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.menu_book_outlined),
                          selectedIcon: Icon(Icons.menu_book_rounded),
                          label: 'Lengua',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.sports_esports_outlined),
                          selectedIcon: Icon(Icons.sports_esports_rounded),
                          label: 'Arcade',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.quiz_outlined),
                          selectedIcon: Icon(Icons.quiz_rounded),
                          label: 'Examen',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.vpn_key_outlined),
                          selectedIcon: Icon(Icons.vpn_key_rounded),
                          label: 'Licencia',
                        ),
                      ],
                    ),
            );
          },
        );
      },
    );
  }
}

class _SubjectFeed extends StatelessWidget {
  const _SubjectFeed({
    required this.subject,
    required this.homeViewModel,
    required this.hasFullAccess,
    required this.licenseStatus,
    required this.updateInfo,
    required this.onUpdateTap,
    required this.onGoToLicense,
  });

  final SubjectArea subject;
  final HomeViewModel homeViewModel;
  final bool hasFullAccess;
  final LicenseStatus? licenseStatus;
  final AppUpdateInfo? updateInfo;
  final Future<void> Function(AppUpdateInfo info) onUpdateTap;
  final VoidCallback onGoToLicense;

  @override
  Widget build(BuildContext context) {
    final modules = homeViewModel.modulesForSubject(subject);
    final completed = homeViewModel.completedModules;
    final isMath = subject == SubjectArea.matematicas;
    final subjectTitle = isMath
        ? 'Matemáticas y Álgebra desde cero'
        : 'Lenguaje, Ortografía y Lectura';
    final bannerAsset =
        isMath ? 'assets/images/titi_math.jpg' : 'assets/images/titi_language.jpg';

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 880),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (updateInfo != null) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F3F1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: TitiTheme.teal),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.system_update_rounded, color: TitiTheme.teal),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '¡Nueva versión v${updateInfo!.latestVersion} disponible!',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: TitiTheme.navy,
                            ),
                          ),
                          const Text(
                            'Conserva tu licencia y progreso al actualizar.',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: TitiTheme.slate,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () => onUpdateTap(updateInfo!),
                      child: const Text('Actualizar'),
                    ),
                  ],
                ),
              ),
            ],
            // Illustrated Subject Banner
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: AspectRatio(
                aspectRatio: 16 / 7,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(bannerAsset, fit: BoxFit.cover),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            TitiTheme.navy.withValues(alpha: 0.72),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: 12,
                      child: Text(
                        subjectTitle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          shadows: [
                            Shadow(
                              color: Colors.black54,
                              blurRadius: 6,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            _ProgressHeader(
              completedCount: completed.length,
              totalCount: homeViewModel.totalModulesCount,
              bestExamPct: homeViewModel.bestExamPct,
              xp: homeViewModel.xp,
              streakDays: homeViewModel.streakDays,
              licenseStatus: licenseStatus,
              onGoToLicense: onGoToLicense,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilterChip(
                  label: const Text('Todos los niveles'),
                  selected: homeViewModel.selectedGradeBand == null,
                  onSelected: (_) => homeViewModel.setGradeBand(null),
                ),
                FilterChip(
                  label: const Text('8.º - 10.º EGB'),
                  selected:
                      homeViewModel.selectedGradeBand == GradeBand.basicaSuperior,
                  onSelected: (_) =>
                      homeViewModel.setGradeBand(GradeBand.basicaSuperior),
                ),
                FilterChip(
                  label: const Text('1.º - 3.º Bachillerato'),
                  selected:
                      homeViewModel.selectedGradeBand == GradeBand.bachillerato,
                  onSelected: (_) =>
                      homeViewModel.setGradeBand(GradeBand.bachillerato),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...modules.map((m) {
              final unlocked = hasFullAccess || m.isFreePreview;
              final isDone = completed.contains(m.id);

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    if (!unlocked) {
                      onGoToLicense();
                      return;
                    }
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ModuleDetailScreen(
                          module: m,
                          isCompleted: isDone,
                          onMarkCompleted: () =>
                              homeViewModel.markCompleted(m.id),
                          onWrongQuestion: homeViewModel.recordWrongQuestion,
                          onCorrectQuestion: homeViewModel.resolveWrongQuestion,
                        ),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: unlocked
                                ? (isDone ? TitiTheme.teal : TitiTheme.navy)
                                : TitiTheme.sand,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            unlocked
                                ? (isDone
                                    ? Icons.check_rounded
                                    : Icons.play_arrow_rounded)
                                : Icons.lock_rounded,
                            color: unlocked ? Colors.white : TitiTheme.slate,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    m.gradeLabel,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: TitiTheme.coral,
                                    ),
                                  ),
                                  if (m.isFreePreview && !hasFullAccess)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE6F3F1),
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                      child: const Text(
                                        'Gratis',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: TitiTheme.teal,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                m.title,
                                style: const TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w800,
                                  color: TitiTheme.navy,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                m.subtitle,
                                style: const TextStyle(
                                  color: TitiTheme.slate,
                                  fontSize: 13.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                children: [
                                  _MiniStatChip(
                                    icon: Icons.style_rounded,
                                    label: '${m.flashcards.length} flashcards',
                                  ),
                                  _MiniStatChip(
                                    icon: Icons.edit_note_rounded,
                                    label: '${m.questions.length} ejercicios',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          unlocked
                              ? Icons.chevron_right_rounded
                              : Icons.vpn_key_outlined,
                          color: TitiTheme.slate,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({
    required this.completedCount,
    required this.totalCount,
    required this.bestExamPct,
    required this.xp,
    required this.streakDays,
    required this.licenseStatus,
    required this.onGoToLicense,
  });

  final int completedCount;
  final int totalCount;
  final int bestExamPct;
  final int xp;
  final int streakDays;
  final LicenseStatus? licenseStatus;
  final VoidCallback onGoToLicense;

  @override
  Widget build(BuildContext context) {
    final isLocked = licenseStatus != null && !licenseStatus!.hasFullAccess;

    return Card(
      color: TitiTheme.sand,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: totalCount == 0 ? 0 : completedCount / totalCount,
                minHeight: 8,
                backgroundColor: TitiTheme.surface,
                color: TitiTheme.teal,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 14,
              runSpacing: 6,
              children: [
                Text(
                  'Módulos: $completedCount / $totalCount',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: TitiTheme.navy,
                  ),
                ),
                Text(
                  'Mejor simulacro: $bestExamPct%',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: TitiTheme.teal,
                  ),
                ),
                Text(
                  '$xp XP · Racha ${streakDays}d',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: TitiTheme.coral,
                  ),
                ),
              ],
            ),
            if (isLocked) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: TitiTheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: TitiTheme.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        licenseStatus!.message,
                        style: const TextStyle(
                          fontSize: 13,
                          color: TitiTheme.navy,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton(
                      onPressed: onGoToLicense,
                      child: const Text('Activar'),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MiniStatChip extends StatelessWidget {
  const _MiniStatChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: TitiTheme.ivory,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: TitiTheme.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: TitiTheme.slate),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: TitiTheme.slate,
            ),
          ),
        ],
      ),
    );
  }
}
