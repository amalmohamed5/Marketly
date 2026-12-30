class Category {
  final String id;
  final String name;
  final String slug;
  final String description;
  final String coverPictureUrl;

  Category({
    required this.id,
    required this.name,
    required this.slug,
    required this.description,
    required this.coverPictureUrl,
  });

  factory Category.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      final slug =
          json['slug']?.toString() ??
          json['name']?.toString() ??
          json['id']?.toString() ??
          '';
      final rawName = json['name']?.toString() ?? _capitalize(slug);
      return Category(
        id: slug,
        name: rawName,
        slug: slug,
        description:
            json['description']?.toString() ??
            'Explore our $rawName collection',
        coverPictureUrl:
            json['coverPictureUrl']?.toString() ??
            json['url']?.toString() ??
            '',
      );
    } else if (json is String) {
      return Category(
        id: json,
        name: _capitalize(json),
        slug: json,
        description: 'Explore our ${_capitalize(json)} collection',
        coverPictureUrl: '',
      );
    }
    return Category(
      id: '',
      name: '',
      slug: '',
      description: '',
      coverPictureUrl: '',
    );
  }

  static String _capitalize(String str) {
    if (str.isEmpty) return str;
    final words = str.replaceAll('-', ' ').split(' ');
    return words
        .map((w) => w.isNotEmpty ? w[0].toUpperCase() + w.substring(1) : '')
        .join(' ');
  }
}
