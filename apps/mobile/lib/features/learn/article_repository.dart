import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Secção de um artigo educativo.
class ArticleSection {
  const ArticleSection({
    required this.heading,
    required this.paragraphs,
  });

  factory ArticleSection.fromJson(Map<String, dynamic> json) => ArticleSection(
        heading: json['heading'] as String,
        paragraphs: (json['paragraphs'] as List).cast<String>(),
      );

  final String heading;
  final List<String> paragraphs;
}

/// Artigo educativo curado.
///
/// Fase inicial: embutido em `assets/articles/` (offline-first, ADR-003).
/// Fase futura: publicado pelo dashboard admin → Supabase — o esquema
/// `fromJson` é o mesmo, só troca a fonte dos dados (ADR-008: conteúdo
/// com `review_status` + `reviewed_by` + `sources`).
class Article {
  const Article({
    required this.id,
    required this.title,
    required this.category,
    required this.summary,
    required this.readingMinutes,
    required this.sections,
    required this.tips,
    required this.sources,
    required this.reviewStatus,
    required this.reviewedBy,
  });

  factory Article.fromJson(Map<String, dynamic> json) => Article(
        id: json['id'] as String,
        title: json['title'] as String,
        category: json['category'] as String,
        summary: json['summary'] as String,
        readingMinutes: (json['readingMinutes'] as num?)?.toInt() ?? 3,
        sections: (json['sections'] as List)
            .map((s) => ArticleSection.fromJson(s as Map<String, dynamic>))
            .toList(),
        tips: (json['tips'] as List?)?.cast<String>() ?? const [],
        sources: (json['sources'] as List).cast<String>(),
        reviewStatus: json['review_status'] as String? ?? 'pendente',
        reviewedBy: json['reviewed_by'] as String? ?? '',
      );

  final String id;
  final String title;
  final String category;
  final String summary;
  final int readingMinutes;
  final List<ArticleSection> sections;
  final List<String> tips;
  final List<String> sources;

  /// `revisto` | `pendente` — ADR-008 §2 (fluxo de revisão clínica).
  final String reviewStatus;
  final String reviewedBy;

  bool get isReviewed => reviewStatus == 'revisto';
}

/// Artigos carregados dos assets (futuro: API do dashboard com cache).
final articlesProvider = FutureProvider<List<Article>>((ref) async {
  final raw = await rootBundle.loadString('assets/articles/articles.json');
  final decoded = jsonDecode(raw) as Map<String, dynamic>;
  final list = (decoded['articles'] as List).cast<Map<String, dynamic>>();
  return list.map(Article.fromJson).toList();
});

/// Artigo por id (para a página de detalhe).
final articleByIdProvider = Provider.family<Article?, String>((ref, id) {
  final articles = ref.watch(articlesProvider).valueOrNull ?? const [];
  for (final a in articles) {
    if (a.id == id) return a;
  }
  return null;
});
