import 'package:flutter/material.dart';
import 'package:ricerca_film/features/search/data/tmdb-api.dart';
import 'package:ricerca_film/features/search/models/movie-summary.dart';
import 'package:ricerca_film/features/search/presentation/widgets/film-horizontal-list.dart';
import 'package:ricerca_film/features/search/presentation/widgets/loading-indicator.dart';
import 'package:ricerca_film/features/search/presentation/widgets/search-input.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  static const _tmdbKey = 'be2ccd6cb109a05037446c356af0599a';
  final _api = TmdbApi(apiKey: _tmdbKey, language: 'it-IT');
  final _controller = TextEditingController();

  bool _loading = false;
  String? _error;
  List<MovieSummary> _results = [];

  @override
  void initState() {
    super.initState();
  }

  Future<void> _search() async {
    final q = _controller.text.trim();
    if (q.isEmpty) {
      setState(() => _results = []);
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
      _results = [];
    });

    try {
      final items = await _api.searchMovies(q, page: 1);
      setState(() => _results = items);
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
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        FilmHorizontalList(movies: movies, api: _api),
        const SizedBox(height: 12),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final showResults = _results.isNotEmpty;

    return Scaffold(
      body: SafeArea(
        top: false,
        bottom: true,
        child: ListView(
          children: [
            // input con padding interno
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: SearchInput(controller: _controller, onSearch: _search),
            ),

            if (_loading)
              const Padding(
                padding: EdgeInsets.all(16),
                child: LoadingIndicator(),
              ),

            if (_error != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(_error!, style: TextStyle(color: Colors.red)),
              ),

            if (showResults) ...[
              _buildSection("Risultati", _results),
            ] else ...[
              
            ],
          ],
        ),
      ),
    );
  }
}
