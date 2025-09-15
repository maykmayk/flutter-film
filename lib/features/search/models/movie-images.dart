// lib/features/search/models/movie-images.dart
class MovieImages {
  MovieImages({
    required this.backdrops,
    required this.posters,
    required this.logos,
  });

  final List<TmdbImage> backdrops;
  final List<TmdbImage> posters;
  final List<TmdbImage> logos;

  factory MovieImages.fromTmdb(Map<String, dynamic> json) {
    List<TmdbImage> _map(List? list) =>
        (list ?? []).map((e) => TmdbImage.fromTmdb(e)).toList();

    return MovieImages(
      backdrops: _map(json['backdrops'] as List?),
      posters: _map(json['posters'] as List?),
      logos: _map(json['logos'] as List?),
    );
  }
}

class TmdbImage {
  TmdbImage({
    required this.filePath,
    required this.aspectRatio,
    required this.width,
    required this.height,
    this.iso639_1,
    required this.voteAverage,
    required this.voteCount,
  });

  final String filePath;
  final double aspectRatio;
  final int width;
  final int height;
  final String? iso639_1;
  final double voteAverage;
  final int voteCount;

  factory TmdbImage.fromTmdb(Map<String, dynamic> json) => TmdbImage(
        filePath: json['file_path'] as String,
        aspectRatio: (json['aspect_ratio'] as num?)?.toDouble() ?? 0,
        width: (json['width'] as num?)?.toInt() ?? 0,
        height: (json['height'] as num?)?.toInt() ?? 0,
        iso639_1: json['iso_639_1'] as String?,
        voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0,
        voteCount: (json['vote_count'] as num?)?.toInt() ?? 0,
      );

  /// Helper per ottenere la URL completa
  String url({String size = 'w1280'}) => 'https://image.tmdb.org/t/p/$size$filePath';
}

class MovieLogo {
  final String filePath;
  final String? language;
  final double aspectRatio;
  final int width;
  final int height;

  MovieLogo({
    required this.filePath,
    required this.aspectRatio,
    required this.width,
    required this.height,
    this.language,
  });

  factory MovieLogo.fromTmdb(Map<String, dynamic> json) {
    return MovieLogo(
      filePath: 'https://image.tmdb.org/t/p/w500${json['file_path']}',
      aspectRatio: (json['aspect_ratio'] ?? 0).toDouble(),
      width: json['width'] ?? 0,
      height: json['height'] ?? 0,
      language: json['iso_639_1'],
    );
  }
}
