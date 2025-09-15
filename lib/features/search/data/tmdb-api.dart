import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:ricerca_film/features/search/models/movie-detail.dart';
import 'package:ricerca_film/features/search/models/movie-images.dart';
import '../models/movie-summary.dart';

class TmdbApi {
  TmdbApi({required this.apiKey, this.language = 'it-IT'});

  final String apiKey;
  final String language;

  static const _base = 'https://api.themoviedb.org/3';

  Future<List<MovieSummary>> searchMovies(String query, {int page = 1}) async {
    final url = Uri.parse(
      '$_base/search/movie?api_key=$apiKey&language=$language&query=${Uri.encodeComponent(query)}&include_adult=false&page=$page',
    );
    final res = await http.get(url);
    final data = _decode(res);

    if (data['results'] is List) {
      return (data['results'] as List)
          .map((e) => MovieSummary.fromTmdb(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<List<MovieSummary>> popular({int page = 1}) async {
    final url = Uri.parse(
      '$_base/movie/popular?api_key=$apiKey&language=$language&page=$page',
    );
    final res = await http.get(url);
    final data = _decode(res);

    if (data['results'] is List) {
      return (data['results'] as List)
          .map((e) => MovieSummary.fromTmdb(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<List<MovieSummary>> topRated({int page = 1}) async {
    final url = Uri.parse(
      '$_base/movie/top_rated?api_key=$apiKey&language=$language&page=$page',
    );
    final res = await http.get(url);
    final data = _decode(res);

    if (data['results'] is List) {
      return (data['results'] as List)
          .map((e) => MovieSummary.fromTmdb(e as Map<String, dynamic>))
          .toList();
    }

    return [];
  }

  Future<List<MovieSummary>> upcoming({int page = 1}) async {
    final url = Uri.parse(
      '$_base/movie/upcoming?api_key=$apiKey&language=$language&page=$page',
    );
    final res = await http.get(url);
    final data = _decode(res);

    if (data['results'] is List) {
      return (data['results'] as List)
          .map((e) => MovieSummary.fromTmdb(e as Map<String, dynamic>))
          .toList();
    }

    return [];
  }

  Future<List<MovieSummary>> byGenre(int genreId, {int page = 1}) async {
    final url = Uri.parse(
      '$_base/discover/movie?api_key=$apiKey&language=$language&page=$page&with_genres=$genreId',
    );
    final res = await http.get(url);
    final data = _decode(res);

    if (data['results'] is List) {
      return (data['results'] as List)
          .map((e) => MovieSummary.fromTmdb(e as Map<String, dynamic>))
          .toList();
    }

    return [];
  }

  Future<MovieDetail> movieDetail(int id) async {
    final url = Uri.parse(
      '$_base/movie/$id?api_key=$apiKey&language=$language',
    );
    final res = await http.get(url);
    if (res.statusCode < 200 || res.statusCode >= 300)
      throw Exception('TMDb error: ${res.statusCode}');
    return MovieDetail.fromTmdb(json.decode(res.body) as Map<String, dynamic>);
  }

  Future<List<CastMember>> movieCast(int id) async {
    final url = Uri.parse(
      '$_base/movie/$id/credits?api_key=$apiKey&language=$language',
    );
    final res = await http.get(url);
    if (res.statusCode < 200 || res.statusCode >= 300)
      throw Exception('TMDb error: ${res.statusCode}');
    final map = json.decode(res.body) as Map<String, dynamic>;
    final list = (map['cast'] as List? ?? []);
    // print(list);
    return list
        .map((e) => CastMember.fromTmdb(e as Map<String, dynamic>))
        .toList();
  }

  /// Ritorna il codice YouTube del trailer ufficiale (se presente)
  Future<String?> movieTrailerYoutubeKey(int id) async {
    final url = Uri.parse(
      '$_base/movie/$id/videos?api_key=$apiKey&language=$language',
    );
    final res = await http.get(url);
    if (res.statusCode < 200 || res.statusCode >= 300) return null;
    final map = json.decode(res.body) as Map<String, dynamic>;
    final results = (map['results'] as List? ?? []);

    final trailer = results.firstWhere(
      (v) =>
          (v['site'] == 'YouTube') &&
          ((v['type'] ?? '') as String).toLowerCase().contains('trailer'),
      orElse: () => null,
    );
    // print(trailer);
    return trailer == null ? null : trailer['key'] as String?;
  }

  Future<String?> movieTrailerBackdrop(int id, {String? excludePath}) async {
    final url = Uri.parse('$_base/movie/$id/images?api_key=$apiKey');
    final res = await http.get(url);

    if (res.statusCode != 200) {
      throw Exception('Errore nel caricamento immagini');
    }

    final data = json.decode(res.body) as Map<String, dynamic>;
    final backdrops = data['backdrops'] as List<dynamic>?;

    if (backdrops == null || backdrops.isEmpty) return null;

    // log per debug
    // print("Exclude: $excludePath");
    // print("First backdrop: ${backdrops.first['file_path']}");

    final alt = backdrops.firstWhere(
      (b) => b['file_path'] != excludePath,
      orElse: () => backdrops.first,
    );

    final path = alt['file_path'] as String?;
    if (path == null) return null;

    return 'https://image.tmdb.org/t/p/w1280$path';
  }

  Future<MovieImages> movieImages(
    int id, {
    String includeImageLanguage = 'it,null',
  }) async {
    final url = Uri.parse(
      '$_base/movie/$id/images'
      '?api_key=$apiKey'
      '&include_image_language=$includeImageLanguage',
    );

    final res = await http.get(url);
    final data = _decode(res);

    return MovieImages.fromTmdb(data);
  }

  Future<List<MovieLogo>> movieLogos(int id) async {
    final url = Uri.parse('$_base/movie/$id/images?api_key=$apiKey');
    final res = await http.get(url);

    if (res.statusCode != 200) {
      throw Exception('Errore caricamento immagini');
    }

    final data = json.decode(res.body) as Map<String, dynamic>;
    final logos = data['logos'] as List<dynamic>? ?? [];

    return logos.map((e) => MovieLogo.fromTmdb(e)).toList();
  }

  /// Utility: scegli un backdrop diverso da `excludePath` (solo path, es. "/abc.jpg")
  String? pickAlternativeBackdrop(MovieImages images, {String? excludePath}) {
    if (images.backdrops.isEmpty) return null;

    // ordina per (voteCount desc, width desc) per qualità
    final sorted = [...images.backdrops]
      ..sort((a, b) {
        final byVotes = b.voteCount.compareTo(a.voteCount);
        return byVotes != 0 ? byVotes : b.width.compareTo(a.width);
      });

    final alt = sorted.firstWhere(
      (img) => img.filePath != excludePath,
      orElse: () => sorted.first,
    );
    return alt.url(size: 'w1280');
  }

  Map<String, dynamic> _decode(http.Response res) {
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('TMDb error: ${res.statusCode}');
    }
    return json.decode(res.body) as Map<String, dynamic>;
    // NB: TMDb può ritornare anche campi "success": false con messaggi
  }
}
