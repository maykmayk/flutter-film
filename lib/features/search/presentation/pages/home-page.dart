// home-page.dart
import 'package:flutter/material.dart';
import 'package:ricerca_film/features/search/data/tmdb-api.dart';
import 'package:ricerca_film/features/search/models/movie-summary.dart';
import 'package:ricerca_film/features/search/models/movie-detail.dart';
import 'package:ricerca_film/features/search/presentation/widgets/film-horizontal-list.dart';
import 'package:ricerca_film/features/search/presentation/widgets/highlighted-film-card.dart';
import 'package:ricerca_film/features/search/presentation/widgets/loading-indicator.dart';
import 'package:ricerca_film/features/search/models/movie-images.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _tmdbKey = 'be2ccd6cb109a05037446c356af0599a';
  final _api = TmdbApi(apiKey: _tmdbKey, language: 'it-IT');

  bool _loading = false;
  String? _error;

  List<MovieSummary> _popular = [];
  List<MovieSummary> _comedy = [];
  List<MovieSummary> _action = [];
  List<MovieSummary> _topRated = [];
  List<MovieSummary> _upcoming = [];

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  MovieDetail? _highlight;
  String? _highlightBackdropOverride;
  String? _highlightLogo;

  Future<void> _loadAll() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        _api.popular(),
        _api.byGenre(35),
        _api.byGenre(28),
        _api.topRated(),
        _api.upcoming(),
      ]);

      final allPopular = results[0];
      MovieDetail? highlight;
      List<MovieSummary> restPopular = allPopular;

      if (allPopular.isNotEmpty) {
        final first = allPopular.first;

        // dettaglio film
        final highlightDetail = await _api.movieDetail(first.id);

        // loghi
        final logos = await _api.movieLogos(first.id);
        String? logo;
        if (logos.isNotEmpty) {
          final preferred = logos.firstWhere(
            (l) => l.language == 'it',
            orElse: () => logos.firstWhere(
              (l) => l.language == 'en',
              orElse: () => logos.first,
            ),
          );
          logo = preferred.filePath;
        }

        // immagini alternative (per backdrop diverso dal default)
        final images = await _api.movieImages(
          first.id,
          includeImageLanguage: 'it,en,null',
        );
        final excludePath = highlightDetail.backdrop.replaceFirst(
          'https://image.tmdb.org/t/p/w1280',
          '',
        );
        final altBackdrop = _api.pickAlternativeBackdrop(
          images,
          excludePath: excludePath,
        );

        setState(() {
          _highlight = highlightDetail;
          _highlightLogo = logo;
          _highlightBackdropOverride = altBackdrop;
          _popular = allPopular.skip(1).toList(); // togli il primo
          _comedy = results[1];
          _action = results[2];
          _topRated = results[3];
          _upcoming = results[4];
        });
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  Widget _buildSection(String title, List<MovieSummary> movies) {
    if (movies.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
        ),
        FilmHorizontalList(movies: movies, api: _api),
        const SizedBox(height: 12),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        top: false,
        bottom: true,
        child: ListView(
          children: [
            if (_error != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(_error!, style: const TextStyle(color: Colors.red)),
              ),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(16),
                child: LoadingIndicator(),
              )
            else
              (Column(
                children: [
                  Center(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: EdgeInsets.only(left: 16),
                        child: Text(
                          'For Sarah Jones',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // 🔥 Highlight con dettaglio (non è più in Popolari)
                  if (_highlight != null)
                    Padding(
                      padding: const EdgeInsets.only(
                        top: 16,
                        bottom: 16,
                        left: 28,
                        right: 28,
                      ),
                      child: HighlightedFilmCard(
                        detail: _highlight!,
                        imageUrlOverride: _highlightBackdropOverride,
                        logoUrl: _highlightLogo, // 👈 aggiungi questo
                      ),
                    ),
                  _buildSection("Popolari", _popular),
                  _buildSection("Commedie", _comedy),
                  _buildSection("Azione", _action),
                  _buildSection("Ultime uscite", _topRated),
                  _buildSection("Upcoming", _upcoming),
                  const SizedBox(height: 16),
                ],
              )),
          ],
        ),
      ),
    );
  }
}
