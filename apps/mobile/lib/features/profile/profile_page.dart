import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../onboarding/profile_provider.dart';
import '../../shell/app_shell.dart';
import '../../update/update_service.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(displayNameProvider).valueOrNull ?? '';

    return Column(
      children: [
        const HomeHeader(title: 'Perfil'),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                        color: GColors.secondary,
                        shape: BoxShape.circle,
                        boxShadow: whisperShadow,
                      ),
                      child: const Icon(Icons.person_rounded,
                          size: 42, color: Colors.white),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      name.isEmpty ? 'O meu perfil' : name,
                      style: const TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: GColors.ink,
                      ),
                    ),
                    Text(
                      'Modo demonstração sem conta em nuvem',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 12,
                        color: GColors.inkMuted.withValues(alpha: 0.95),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _Section(
                title: 'Aplicação',
                items: [
                  _Item(
                    icon: Icons.system_update_alt_rounded,
                    label: 'Procurar atualizações',
                    onTap: () => UpdateService.checkManually(context),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _Section(
                title: 'Os meus dados',
                items: [
                  _Item(
                    icon: Icons.download_rounded,
                    label: 'Exportar os meus dados',
                    onTap: () {},
                  ),
                  _Item(
                    icon: Icons.delete_outline_rounded,
                    label: 'Eliminar dados locais',
                    destructive: true,
                    onTap: () {},
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _Section(
                title: 'Privacidade',
                items: [
                  _Item(
                    icon: Icons.lock_outline_rounded,
                    label: 'Dados guardados apenas neste telemóvel',
                    enabled: false,
                  ),
                  _Item(
                    icon: Icons.school_rounded,
                    label: 'A escola nunca vê dados individuais',
                    enabled: false,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline_rounded,
                        size: 18, color: Color(0xFFB45309)),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Girls Health é educativa e de apoio. Não substitui '
                        'consulta com profissionais de saúde.',
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 12,
                          height: 1.4,
                          color: GColors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.items});

  final String title;
  final List<_Item> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: GColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: whisperShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Text(
              title,
              style: const TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: GColors.primaryStrong,
              ),
            ),
          ),
          for (final i in items) i,
        ],
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.icon,
    required this.label,
    this.onTap,
    this.destructive = false,
    this.enabled = true,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool destructive;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: enabled ? onTap : null,
      leading: Icon(icon,
          size: 20,
          color: destructive
              ? const Color(0xFFBA1A1A)
              : enabled
                  ? GColors.ink
                  : GColors.inkMuted),
      title: Text(
        label,
        style: TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: destructive
              ? const Color(0xFFBA1A1A)
              : enabled
                  ? GColors.ink
                  : GColors.inkMuted,
        ),
      ),
      trailing: enabled
          ? const Icon(Icons.chevron_right_rounded,
              size: 18, color: GColors.inkMuted)
          : const Icon(Icons.check_circle_rounded,
              size: 16, color: GColors.tertiaryStrong),
    );
  }
}
