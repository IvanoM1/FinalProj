import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 32),
              _buildAppCard(context),
              const SizedBox(height: 24),
              _buildSectionTitle(context, 'DATA SOURCES'),
              const SizedBox(height: 12),
              _buildApiCard(
                context,
                title: 'RAWG API',
                subtitle: 'rawg.io',
                description:
                    'Powers the main game library — cover images, ratings, genres, platforms, release dates, and descriptions.',
                icon: Icons.grid_view_rounded,
                color: AppTheme.accent,
                tag: 'Browse Page',
              ),
              const SizedBox(height: 12),
              _buildApiCard(
                context,
                title: 'IGDB API',
                subtitle: 'igdb.com · by Twitch',
                description:
                    'Provides supplemental detail — critic scores, age ratings, and screenshots shown on the game detail screen.',
                icon: Icons.analytics_rounded,
                color: AppTheme.accentSecondary,
                tag: 'Detail Page',
              ),
              const SizedBox(height: 24),
              _buildSectionTitle(context, 'TECHNOLOGY'),
              const SizedBox(height: 12),
              _buildTechRow(context, [
                _TechItem('Flutter', Icons.flutter_dash, AppTheme.accent),
                _TechItem('Dart', Icons.code_rounded, AppTheme.accentSecondary),
                _TechItem('shared_preferences', Icons.bookmark_rounded, AppTheme.gold),
              ]),
              const SizedBox(height: 12),
              _buildTechRow(context, [
                _TechItem('cached_network_image', Icons.image_rounded, AppTheme.success),
                _TechItem('http', Icons.cloud_rounded, AppTheme.textSecondary),
                _TechItem('shimmer', Icons.auto_awesome_rounded, AppTheme.textMuted),
              ]),
              const SizedBox(height: 24),
              _buildSectionTitle(context, 'FEATURES'),
              const SizedBox(height: 12),
              _buildFeatureList(context),
              const SizedBox(height: 24),
              _buildVersionBadge(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ABOUT',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: AppTheme.textPrimary, letterSpacing: 3)),
            const SizedBox(height: 2),
            Text('GAME VAULT',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.accent,
                      fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.w600)),
          ],
        ),
      ],
    );
  }

  Widget _buildAppCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 56, height: 56,
            decoration: BoxDecoration(
              color: AppTheme.accentGlow,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.accent.withOpacity(0.4)),
            ),
            child: const Icon(Icons.sports_esports_rounded,
                color: AppTheme.accent, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Game Vault',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppTheme.textPrimary)),
                const SizedBox(height: 4),
                Text(
                  'A dynamic game library explorer. Browse top-rated games, save your favorites, and explore rich details powered by two live APIs.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary, fontSize: 13, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApiCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String description,
    required IconData icon,
    required Color color,
    required String tag,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: AppTheme.textPrimary, fontSize: 15)),
                    Text(subtitle,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: color, fontSize: 12)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(color: color.withOpacity(0.3)),
                ),
                child: Text(tag,
                    style: TextStyle(
                        color: color, fontSize: 10,
                        fontWeight: FontWeight.w700, letterSpacing: 0.5)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(description,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondary, height: 1.5, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildTechRow(BuildContext context, List<_TechItem> items) {
    return Row(
      children: items.map((item) {
        return Expanded(
          child: Container(
            margin: EdgeInsets.only(right: items.last == item ? 0 : 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            decoration: BoxDecoration(
              color: AppTheme.surfaceElevated,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppTheme.cardBorder),
            ),
            child: Column(
              children: [
                Icon(item.icon, color: item.color, size: 20),
                const SizedBox(height: 6),
                Text(item.label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 10, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFeatureList(BuildContext context) {
    final features = [
      (Icons.grid_view_rounded, 'Browse top-rated games from RAWG', AppTheme.accent),
      (Icons.search_rounded, 'Search the entire RAWG database', AppTheme.accent),
      (Icons.bookmark_rounded, 'Save favorites with shared_preferences', AppTheme.gold),
      (Icons.analytics_rounded, 'IGDB critic scores on detail page', AppTheme.accentSecondary),
      (Icons.shield_rounded, 'IGDB age ratings per game', AppTheme.accentSecondary),
      (Icons.photo_library_rounded, 'IGDB screenshots gallery', AppTheme.accentSecondary),
      (Icons.cached_rounded, 'Cached images for smooth browsing', AppTheme.success),
      (Icons.offline_pin_rounded, 'Favorites persist across sessions', AppTheme.gold),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Column(
        children: features.asMap().entries.map((entry) {
          final i = entry.key;
          final f = entry.value;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Icon(f.$1, color: f.$3, size: 16),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(f.$2,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppTheme.textSecondary, fontSize: 13)),
                    ),
                  ],
                ),
              ),
              if (i < features.length - 1)
                Container(height: 1, color: AppTheme.cardBorder),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildVersionBadge(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppTheme.surfaceElevated,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.cardBorder),
        ),
        child: Text('Game Vault  ·  v1.0.0  ·  Built with Flutter',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textMuted, fontSize: 12)),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Row(
      children: [
        Container(
          width: 3, height: 16,
          decoration: BoxDecoration(
              color: AppTheme.accent, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(width: 8),
        Text(title,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppTheme.textSecondary, letterSpacing: 2)),
      ],
    );
  }
}

class _TechItem {
  final String label;
  final IconData icon;
  final Color color;
  const _TechItem(this.label, this.icon, this.color);
}
