import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import '../models/game.dart';
import '../theme/app_theme.dart';

class GameCard extends StatelessWidget {
  final Game game;
  final VoidCallback onTap;
  final VoidCallback onFavoriteToggle;
  final bool isFavorite;

  const GameCard({
    super.key,
    required this.game,
    required this.onTap,
    required this.onFavoriteToggle,
    required this.isFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.cardBorder, width: 1),
          color: AppTheme.surfaceElevated,
        ),
        clipBehavior: Clip.hardEdge,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cover image
            Expanded(
              flex: 3,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _buildImage(),
                  // Gradient overlay
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    height: 60,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            AppTheme.surfaceElevated.withOpacity(0.9),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Favorite button
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: onFavoriteToggle,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppTheme.background.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isFavorite
                                ? AppTheme.accent
                                : AppTheme.cardBorder,
                            width: 1,
                          ),
                        ),
                        child: Icon(
                          isFavorite ? Icons.bookmark : Icons.bookmark_outline,
                          size: 16,
                          color: isFavorite
                              ? AppTheme.accent
                              : AppTheme.textMuted,
                        ),
                      ),
                    ),
                  ),
                  // Rating badge
                  if (game.rating != null)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppTheme.background.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: _ratingColor(game.rating!),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.star_rounded,
                              size: 10,
                              color: _ratingColor(game.rating!),
                            ),
                            const SizedBox(width: 3),
                            Text(
                              game.rating!.toStringAsFixed(1),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: _ratingColor(game.rating!),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // Info section
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      game.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontSize: 13,
                            color: AppTheme.textPrimary,
                            height: 1.2,
                          ),
                    ),
                    const Spacer(),
                    if (game.genres.isNotEmpty)
                      Text(
                        game.genres.take(2).join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 11,
                              color: AppTheme.accent,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    if (game.released != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        _formatYear(game.released!),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 11,
                              color: AppTheme.textMuted,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage() {
    if (game.backgroundImage != null && game.backgroundImage!.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: game.backgroundImage!,
        fit: BoxFit.cover,
        placeholder: (context, url) => Shimmer.fromColors(
          baseColor: AppTheme.surface,
          highlightColor: AppTheme.surfaceElevated,
          child: Container(color: AppTheme.surface),
        ),
        errorWidget: (context, url, error) => _placeholderImage(),
      );
    }
    return _placeholderImage();
  }

  Widget _placeholderImage() {
    return Container(
      color: AppTheme.surface,
      child: const Center(
        child: Icon(
          Icons.sports_esports_rounded,
          size: 40,
          color: AppTheme.textMuted,
        ),
      ),
    );
  }

  Color _ratingColor(double rating) {
    if (rating >= 4.5) return AppTheme.gold;
    if (rating >= 3.5) return AppTheme.success;
    if (rating >= 2.5) return AppTheme.accentSecondary;
    return AppTheme.textMuted;
  }

  String _formatYear(String released) {
    try {
      return released.split('-')[0];
    } catch (_) {
      return released;
    }
  }
}
