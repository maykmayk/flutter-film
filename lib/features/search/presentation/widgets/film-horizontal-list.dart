import 'package:flutter/material.dart';
import 'package:ricerca_film/features/search/data/tmdb-api.dart';
import 'package:ricerca_film/features/search/models/movie-summary.dart';
import 'package:ricerca_film/features/search/presentation/pages/movie-detail-page.dart';
import 'package:ricerca_film/features/search/presentation/widgets/film-card.dart';

class FilmHorizontalList extends StatelessWidget {
  const FilmHorizontalList({
    super.key,
    required this.movies,
    this.listHeight = 280,
    this.api,
  });

  final List<MovieSummary> movies;
  final double listHeight;
  final TmdbApi? api;

  @override
  Widget build(BuildContext context) {
    final cardWidth = listHeight * 9 / 16; // 👈 calcolata dal ratio

    return SizedBox(
      height: listHeight,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: movies.length,
        itemBuilder: (context, index) {
          final isFirst = index == 0;
          final isLast = index == movies.length - 1;

          return Padding(
            padding: EdgeInsets.only(
              left: isFirst ? 16.0 : 0.0,
              right: isLast ? 16.0 : 12.0,
            ),
            child: FilmCard(
              movie: movies[index],
              width: cardWidth,
              onTap: () {
                if (api == null) return;
                Navigator.of(context).pushNamed(
                  '/detail',
                  arguments: MovieDetailArgs(api: api!, summary: movies[index]),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
