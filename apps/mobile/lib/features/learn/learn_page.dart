import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../shell/app_shell.dart';

class LearnPage extends StatelessWidget {
  const LearnPage({super.key});

  static const _categories = [
    ('Saúde menstrual', Icons.water_drop_rounded, GColors.primary),
    ('Nutrição', Icons.restaurant_rounded, GColors.tertiary),
    ('Anemia', Icons.bloodtype_rounded, Color(0xFFE27396)),
    ('Higiene íntima', Icons.clean_hands_rounded, GColors.secondary),
    ('Puberdade', Icons.spa_rounded, Color(0xFFFBBF24)),
    ('Primeiros socorros', Icons.medical_services_rounded, Color(0xFFE27396)),
    ('Saúde mental', Icons.self_improvement_rounded, GColors.secondary),
    ('Prevenção da gravidez', Icons.favorite_rounded, GColors.primary),
    ('Prevenção de IST', Icons.shield_rounded, GColors.tertiary),
    ('Direitos das meninas', Icons.gavel_rounded, Color(0xFF8B5CF6)),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const HomeHeader(title: 'Aprender'),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              const Text(
                'Biblioteca educativa',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: GColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Conteúdos simples, revistos por profissionais de saúde',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 13,
                  color: GColors.inkMuted.withValues(alpha: 0.95),
                ),
              ),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.35,
                children: [
                  for (final (title, icon, color) in _categories)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: GColors.surface,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: whisperShadow,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.3),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(icon, size: 20, color: GColors.ink),
                          ),
                          const Spacer(),
                          Text(
                            title,
                            style: const TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: GColors.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFBF0FF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.verified_rounded,
                        size: 18, color: GColors.secondaryStrong),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Todo o conteúdo é revisto e validado por profissionais '
                        'competentes antes de ser publicado (ADR-008).',
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 11,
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
