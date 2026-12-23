import 'package:equatable/equatable.dart';

import '../../../../core/utils/formatters.dart';

/// Represents a product category returned by the API.
class CategoryModel extends Equatable {
  const CategoryModel({
    required this.slug,
    required this.name,
    this.url,
  });

  final String slug;
  final String name;
  final String? url;

  factory CategoryModel.fromJson(dynamic json) {
    if (json is String) {
      return CategoryModel(
        slug: json,
        name: Formatters.titleCase(json),
      );
    }
    if (json is Map<String, dynamic>) {
      final slug = (json['slug'] ?? '').toString();
      final name = (json['name'] ?? '').toString();
      return CategoryModel(
        slug: slug,
        name: name.isNotEmpty ? name : Formatters.titleCase(slug),
        url: json['url']?.toString(),
      );
    }
    return const CategoryModel(slug: 'general', name: 'General');
  }

  @override
  List<Object?> get props => [slug, name, url];
}
