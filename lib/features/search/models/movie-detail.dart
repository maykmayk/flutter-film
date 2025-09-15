class MovieDetail {
  final int id;
  final String title;
  final String year;
  final String overview;
  final String poster;
  final String backdrop;
  final double vote;
  final int runtime;
  final List<String> genres;

  MovieDetail({
    required this.id,
    required this.title,
    required this.year,
    required this.overview,
    required this.poster,
    required this.backdrop,
    required this.vote,
    required this.runtime,
    required this.genres,
  });

  factory MovieDetail.fromTmdb(Map<String, dynamic> json) {
    return MovieDetail(
      id: json['id'] as int,
      title: json['title'] ?? '',
      year: (json['release_date'] as String?)?.split('-').first ?? '',
      overview: json['overview'] ?? '',
      poster: json['poster_path'] != null
          ? 'https://image.tmdb.org/t/p/w500${json['poster_path']}'
          : 'N/A',
      backdrop: json['backdrop_path'] != null
          ? 'https://image.tmdb.org/t/p/w1280${json['backdrop_path']}'
          : 'N/A',
      vote: (json['vote_average'] ?? 0).toDouble(),
      runtime: (json['runtime'] ?? 0) as int,
      genres: (json['genres'] as List? ?? [])
          .map((g) => g['name'] as String)
          .toList(),
    );
  }
}

class CastMember {
  final int id;
  final String name;
  final String character;
  final String profile; // url o 'N/A'

  CastMember({
    required this.id,
    required this.name,
    required this.character,
    required this.profile,
  });

  factory CastMember.fromTmdb(Map<String, dynamic> j) {
    final p = j['profile_path'] as String?;
    return CastMember(
      id: j['id'] as int,
      name: (j['name'] ?? '') as String,
      character: (j['character'] ?? '') as String,
      profile: p != null ? 'https://image.tmdb.org/t/p/w185$p' : 'N/A',
    );
  }
}
