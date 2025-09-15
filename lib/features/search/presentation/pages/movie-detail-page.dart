import 'package:flutter/material.dart';
import 'package:ricerca_film/features/search/data/tmdb-api.dart';
import 'package:ricerca_film/features/search/models/movie-detail.dart';
import 'package:ricerca_film/features/search/models/movie-summary.dart';
import 'package:url_launcher/url_launcher.dart';

class MovieDetailArgs {
  final TmdbApi api;
  final MovieSummary summary;
  MovieDetailArgs({required this.api, required this.summary});
}

class MovieDetailPage extends StatefulWidget {
  const MovieDetailPage({super.key, required this.api, required this.summary});

  final TmdbApi api;
  final MovieSummary summary;

  @override
  State<MovieDetailPage> createState() => _MovieDetailPageState();
}

class _MovieDetailPageState extends State<MovieDetailPage> {
  MovieDetail? _detail;
  List<CastMember> _cast = [];
  String? _ytKey;
  String? _trailerBackdrop;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final d = await widget.api.movieDetail(widget.summary.id);
      final c = await widget.api.movieCast(widget.summary.id);
      final y = await widget.api.movieTrailerYoutubeKey(widget.summary.id);

      // estrai il file_path da backdrop (l'ultima parte dell'url)
      String? excludePath;
      if (d.backdrop.startsWith('https://image.tmdb.org/t/p/')) {
        excludePath = d.backdrop
            .split('/')
            .last; // 👉 "mEW9XMgYDO6U0MJcIRqRuSwjzN5.jpg"
        excludePath = '/$excludePath'; // 👉 deve avere lo slash davanti
      }

      final img = await widget.api.movieTrailerBackdrop(
        widget.summary.id,
        excludePath: excludePath,
      );

      setState(() {
        _detail = d;
        _cast = c.take(12).toList();
        _ytKey = y;
        _trailerBackdrop = img;
      });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = _detail;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(_error!))
          : CustomScrollView(
              slivers: [
                SliverAppBar(
                  pinned: true,
                  expandedHeight: size.height * 0.36,
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  actions: [
                    Padding(
                      padding: const EdgeInsets.only(right: 16.0, top: 8),
                      child: _voteBadge(d!.vote),
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        // backdrop
                        if (d!.backdrop != 'N/A')
                          Image.network(d.backdrop, fit: BoxFit.cover)
                        else
                          Container(color: Colors.grey.shade800),
                        // sfumatura
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withOpacity(0.25),
                                Colors.black.withOpacity(0.6),
                              ],
                            ),
                          ),
                        ),
                        // poster fluttuante + info crew snippet style
                        Positioned(
                          left: 16,
                          bottom: 16,
                          right: 16,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Hero(
                                tag: 'poster-${widget.summary.id}',
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: SizedBox(
                                    width: 110,
                                    child: AspectRatio(
                                      aspectRatio: 2 / 3,
                                      child: widget.summary.poster != 'N/A'
                                          ? Image.network(
                                              widget.summary.poster,
                                              fit: BoxFit.cover,
                                            )
                                          : Container(
                                              color: Colors.grey.shade700,
                                            ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      d.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${d.genres.take(2).join(', ')} • ${d.runtime}m • ${d.year}',
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Titolo grande
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Text(
                      '${d!.title} (${d.year})',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),

                // Bloccone trailer con radius e spacing
                if (_ytKey != null && _trailerBackdrop != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: AspectRatio(
                          aspectRatio: 16 / 9,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.network(
                                _trailerBackdrop!,
                                fit: BoxFit.cover,
                              ),
                              Container(color: Colors.black.withOpacity(0.35)),
                              Center(
                                child: IconButton(
                                  onPressed: () async {
                                    final url = Uri.parse(
                                      'https://www.youtube.com/watch?v=$_ytKey',
                                    );
                                    if (await canLaunchUrl(url)) {
                                      await launchUrl(
                                        url,
                                        mode: LaunchMode.externalApplication,
                                      );
                                    }
                                  },
                                  icon: const Icon(Icons.play_circle_fill),
                                  iconSize: 64,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                // Overview
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      d.overview.isNotEmpty
                          ? d.overview
                          : 'Nessuna descrizione disponibile.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 16)),

                // Cast
                if (_cast.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: Text(
                            'Cast',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        SizedBox(
                          height: 96,
                          child: ListView.separated(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            scrollDirection: Axis.horizontal,
                            itemCount: _cast.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 12),
                            itemBuilder: (context, i) {
                              final p = _cast[i];
                              return Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CircleAvatar(
                                    radius: 28,
                                    backgroundColor: Colors.grey.shade800,
                                    backgroundImage: p.profile != 'N/A'
                                        ? NetworkImage(p.profile)
                                        : null,
                                  ),
                                  const SizedBox(height: 6),
                                  SizedBox(
                                    width: 72,
                                    child: Text(
                                      p.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _voteBadge(double vote) {
    final text = vote.toStringAsFixed(1).replaceAll('.', ',');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.35),
        borderRadius: BorderRadius.circular(10),
      ),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.white),
          children: [
            TextSpan(
              text: text,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const TextSpan(
              text: '/10',
              style: TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}
