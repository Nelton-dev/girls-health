import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../shell/app_shell.dart';
import 'article_repository.dart';

class LearnPage extends ConsumerStatefulWidget {
  const LearnPage({super.key});

  @override
  ConsumerState<LearnPage> createState() => _LearnPageState();
}

class _LearnPageState extends ConsumerState<LearnPage> {
  String? _category; // null = todas as categorias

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
    final articlesAsync = ref.watch(articlesProvider);
    final articles = articlesAsync.valueOrNull ?? const <Article>[];
    final visible = _category == null
        ? articles
        : articles.where((a) => a.category == _category).toList();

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

              // Categorias (filtro)
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.35,
                children: [
                  for (final (title, icon, color) in _categories)
                    _CategoryCard(
                      title: title,
                      icon: icon,
                      color: color,
                      selected: _category == title,
                      onTap: () => setState(() =>
                          _category = _category == title ? null : title),
                    ),
                ],
              ),
              const SizedBox(height: 20),

              // Artigos
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _category == null
                          ? 'Artigos (${articles.length})'
                          : '$_category · ${visible.length}',
                      style: const TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: GColors.ink,
                      ),
                    ),
                  ),
                  if (_category != null)
                    GestureDetector(
                      onTap: () => setState(() => _category = null),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: GColors.actionPink,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'Limpar ✕',
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: GColors.primaryStrong,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),

              if (articlesAsync.isLoading)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (visible.isEmpty)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: GColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: whisperShadow,
                  ),
                  child: const Text(
                    'Ainda não há artigos nesta categoria — conteúdo em '
                    'preparação, revisto antes de publicar (ADR-008).',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 13,
                      height: 1.5,
                      color: GColors.inkMuted,
                    ),
                  ),
                )
              else
                for (final a in visible)
                  _ArticleCard(article: a),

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
                        'Todo o conteúdo é revisto por profissionais de '
                        'saúde antes de ser publicado (ADR-008).',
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

// ---------------------------------------------------------------------------

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: GColors.surface,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            boxShadow: whisperShadow,
            border: selected
                ? Border.all(color: GColors.primaryStrong, width: 2)
                : null,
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
      ),
    );
  }
}

class _ArticleCard extends StatelessWidget {
  const _ArticleCard({required this.article});

  final Article article;

  @override
  Widget build(BuildContext context) {
    final meta = _CategoryMeta.of(article.category);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: GColors.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: whisperShadow,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => context.push('/aprender/artigo/${article.id}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: meta.color.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(meta.icon, size: 22, color: GColors.ink),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: GColors.surfaceSoft,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            article.category,
                            style: const TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: GColors.secondaryStrong,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${article.readingMinutes} min',
                          style: const TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 10,
                            color: GColors.inkMuted,
                          ),
                        ),
                        const Spacer(),
                        if (article.isReviewed)
                          const Icon(Icons.fact_check_rounded,
                              size: 14, color: GColors.tertiaryStrong),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      article.title,
                      style: const TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: GColors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      article.summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 12,
                        height: 1.4,
                        color: GColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ícone/cor por categoria de artigo.
class _CategoryMeta {
  const _CategoryMeta(this.icon, this.color);

  final IconData icon;
  final Color color;

  static _CategoryMeta of(String category) => switch (category) {
        'Saúde menstrual' => const _CategoryMeta(
            Icons.water_drop_rounded, GColors.primary),
        'Nutrição' =>
          const _CategoryMeta(Icons.restaurant_rounded, GColors.tertiary),
        'Anemia' => const _CategoryMeta(
            Icons.bloodtype_rounded, Color(0xFFE27396)),
        'Higiene íntima' =>
          const _CategoryMeta(Icons.clean_hands_rounded, GColors.secondary),
        'Puberdade' =>
          const _CategoryMeta(Icons.spa_rounded, Color(0xFFFBBF24)),
        'Saúde mental' => const _CategoryMeta(
            Icons.self_improvement_rounded, GColors.secondary),
        'Direitos das meninas' =>
          const _CategoryMeta(Icons.gavel_rounded, Color(0xFF8B5CF6)),
        _ => const _CategoryMeta(Icons.menu_book_rounded, GColors.secondary),
      };
}
