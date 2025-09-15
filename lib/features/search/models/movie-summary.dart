class MovieSummary {
  final int id;
  final String title;
  final String year;   // es. "2010"
  final String poster; // URL completo oppure 'N/A'

  MovieSummary({
    required this.id,
    required this.title,
    required this.year,
    required this.poster,
  });

  /// TMDb -> MovieSummary
  /// TMDb fields: id, title (o name per le serie), release_date (YYYY-MM-DD), poster_path (/abcd.jpg)
  factory MovieSummary.fromTmdb(Map<String, dynamic> json) {
    final release = (json['release_date'] ?? json['first_air_date'] ?? '') as String;
    final y = release.isNotEmpty ? release.substring(0, 4) : '';
    final posterPath = json['poster_path'] as String?;
    final posterUrl = (posterPath != null)
        ? 'https://image.tmdb.org/t/p/w500$posterPath'
        : 'N/A';

    return MovieSummary(
      id: json['id'] as int? ?? 0,
      title: (json['title'] ?? json['name'] ?? '') as String,
      year: y,
      poster: posterUrl,
    );
  }
}
