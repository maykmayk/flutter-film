// highlighted-film-card.dart
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:ricerca_film/features/search/models/movie-detail.dart';
import 'package:ricerca_film/features/search/presentation/widgets/app-button.dart';

class HighlightedFilmCard extends StatelessWidget {
  const HighlightedFilmCard({
    super.key,
    required this.detail,
    this.onTap,
    this.imageUrlOverride,
    this.logoUrl,
  });

  final MovieDetail detail;
  final VoidCallback? onTap;
  final String? imageUrlOverride;
  final String? logoUrl;

  @override
  Widget build(BuildContext context) {
    final img =
        imageUrlOverride ??
        ((detail.poster != 'N/A' && detail.poster.isNotEmpty)
            ? detail.poster
            : (detail.backdrop != 'N/A' ? detail.backdrop : ''));

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: double.infinity,
        child: AspectRatio(
          aspectRatio: 4 / 6,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (img.isNotEmpty)
                  Hero(
                    tag: 'poster-${detail.id}',
                    child: Image.network(img, fit: BoxFit.cover),
                  )
                else
                  Container(color: Colors.grey.shade800),

                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.black.withOpacity(0.65),
                        Colors.transparent,
                      ],
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                    ),
                  ),
                ),

                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (logoUrl != null)
                        Image.network(logoUrl!, width: 200, fit: BoxFit.contain)
                      else
                        Text(
                          detail.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                      const SizedBox(height: 12),
                      Text(
                        '${detail.genres[0]} • ${detail.genres[1]} • ${detail.year}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white70,
                          fontWeight: FontWeight.w400,
                          height: 1.0,
                        ),
                      ),

                      const SizedBox(height: 24),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AppButton(
                            label: "Play",
                            onPressed: () {},
                            variant: AppButtonVariant.primary,
                            icon: LucideIcons.play,
                            isFullWidth: true,
                          ),
                          const SizedBox(width: 12),
                          AppButton(
                            label: "My List",
                            onPressed: () {},
                            variant: AppButtonVariant.secondary,
                            icon: LucideIcons.plus,
                            isFullWidth: true,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
