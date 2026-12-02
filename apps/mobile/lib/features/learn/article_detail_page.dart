import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import 'article_repository.dart';

/// Página de artigo — mostra secções, dicas, fontes de revisão e o
/// disclaimer obrigatório (ADR-008 §4).
class ArticleDetailPage extends ConsumerWidget {
  const ArticleDetailPage({super.key, required this.articleId});

  final String articleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final article = ref.watch(articleByIdProvider(articleId));

    if (article == null) {
      return const Scaffold(
        backgroundColor: GColors.canvas,
        body: Center(
          child: Text(
            'Artigo não encontrado.',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 15,
              color: GColors.inkMuted,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: GColors.canvas,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            // Voltar
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back_rounded),
                color: GColors.ink,
              ),
            ),
            const SizedBox(height: 4),

            // Categoria + tempo de leitura
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: GColors.actionLavender,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    article.category,
                    style: const TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: GColors.secondaryStrong,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${article.readingMinutes} min de leitura',
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 11,
                    color: GColors.inkMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Título
            Text(
              article.title,
              style: const TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: GColors.ink,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 10),

            // Resumo
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: GColors.surfaceSoft,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                article.summary,
                style: const TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 14,
                  height: 1.5,
                  color: GColors.ink,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Secções
            for (final section in article.sections) ...[
              Text(
                section.heading,
                style: const TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: GColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              for (final p in section.paragraphs) ...[
                Text(
                  p,
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 14,
                    height: 1.6,
                    color: GColors.ink,
                  ),
                ),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 8),
            ],

            // Dicas
            if (article.tips.isNotEmpty) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: GColors.actionAmber,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.lightbulb_rounded,
                            size: 16, color: Color(0xFFB45309)),
                        SizedBox(width: 8),
                        Text(
                          'Para te lembrares',
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: GColors.ink,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    for (final tip in article.tips)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('• ',
                                style: TextStyle(
                                    fontFamily: 'PlusJakartaSans',
                                    fontSize: 13,
                                    color: GColors.ink)),
                            Expanded(
                              child: Text(
                                tip,
                                style: const TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: 13,
                                  height: 1.45,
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
              const SizedBox(height: 16),
            ],

            // Revisão + fontes (rastreabilidade ADR-008)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: GColors.actionMint,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.fact_check_outlined,
                          size: 16, color: GColors.tertiaryStrong),
                      const SizedBox(width: 8),
                      Text(
                        article.isReviewed ? 'Conteúdo revisto' : 'Revisão pendente',
                        style: const TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: GColors.ink,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Revisão de conteúdo: ${article.reviewedBy.isNotEmpty ? article.reviewedBy : '—'}',
                    style: const TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 12,
                      color: GColors.ink,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Fontes de referência:',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: GColors.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  for (final source in article.sources)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(
                        '· $source',
                        style: const TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 12,
                          color: GColors.ink,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Disclaimer obrigatório (ADR-008 §4)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline_rounded,
                    size: 15, color: GColors.inkMuted),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Conteúdo educativo, não substitui uma consulta com '
                    'profissional de saúde. Em caso de sinais de alerta, '
                    'procura aconselhamento.',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 11,
                      height: 1.4,
                      color: GColors.inkMuted.withValues(alpha: 0.95),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
