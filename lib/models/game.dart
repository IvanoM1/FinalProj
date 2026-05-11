class Game {
  final int id;
  final String name;
  final String? backgroundImage;
  final double? rating;
  final int? ratingsCount;
  final String? released;
  final List<String> genres;
  final List<String> platforms;
  final String? description;
  final String? website;
  final String? developers;
  bool isFavorite;

  Game({
    required this.id,
    required this.name,
    this.backgroundImage,
    this.rating,
    this.ratingsCount,
    this.released,
    this.genres = const [],
    this.platforms = const [],
    this.description,
    this.website,
    this.developers,
    this.isFavorite = false,
  });

  factory Game.fromJson(Map<String, dynamic> json) {
    List<String> genres = [];
    if (json['genres'] != null) {
      genres = (json['genres'] as List)
          .map((g) => g['name'].toString())
          .toList();
    }

    List<String> platforms = [];
    if (json['platforms'] != null) {
      platforms = (json['platforms'] as List)
          .map((p) => p['platform']['name'].toString())
          .toList();
    }

    List<String> developers = [];
    if (json['developers'] != null) {
      developers = (json['developers'] as List)
          .map((d) => d['name'].toString())
          .toList();
    }

    return Game(
      id: json['id'],
      name: json['name'] ?? 'Unknown',
      backgroundImage: json['background_image'],
      rating: (json['rating'] as num?)?.toDouble(),
      ratingsCount: json['ratings_count'],
      released: json['released'],
      genres: genres,
      platforms: platforms,
      description: json['description_raw'],
      website: json['website'],
      developers: developers.isNotEmpty ? developers.join(', ') : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'background_image': backgroundImage,
      'rating': rating,
      'ratings_count': ratingsCount,
      'released': released,
      'genres': genres.map((g) => {'name': g}).toList(),
      'platforms': platforms.map((p) => {'platform': {'name': p}}).toList(),
      'description_raw': description,
      'website': website,
      'developers': developers != null
          ? developers!.split(', ').map((d) => {'name': d}).toList()
          : [],
    };
  }
}
