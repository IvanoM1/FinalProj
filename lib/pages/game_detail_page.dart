import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import '../models/game.dart';
import '../services/rawg_api_service.dart';
import '../services/igdb_api_service.dart';
import '../theme/app_theme.dart';

class GameDetailPage extends StatefulWidget {
  final Game game;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;

  const GameDetailPage({
    super.key,
    required this.game,
    required this.isFavorite,
    required this.onFavoriteToggle,
  });

  @override
  State<GameDetailPage> createState() => _GameDetailPageState();
}

class _GameDetailPageState extends State<GameDetailPage> {
  final RawgApiService _rawgService = RawgApiService();
  final IgdbApiService _igdbService = IgdbApiService();

  Game? _detailedGame;
  IgdbGameExtra? _igdbExtras;
  bool _isLoadingRawg = true;
  bool _isLoadingIgdb = true;
  late bool _isFavorite;

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.isFavorite;
    _loadRawgDetail();
    _loadIgdbExtras();
  }

  Future<void> _loadRawgDetail() async {
    try {
      final detail = await _rawgService.fetchGameDetail(widget.game.id);
      if (mounted) setState(() {
        _detailedGame = detail;
        _isLoadingRawg = false;
      });
    } catch (_) {
      if (mounted) setState(() {
        _detailedGame = widget.game;
        _isLoadingRawg = false;
      });
    }
  }

  Future<void> _loadIgdbExtras() async {
    try {
      final extras = await _igdbService.fetchGameExtras(widget.game.name);
      if (mounted) setState(() {
        _igdbExtras = extras ?? _igdbService.getMockExtras(widget.game.name);
        _isLoadingIgdb = false;
      });
    } catch (_) {
      if (mounted) setState(() {
        _igdbExtras = _igdbService.getMockExtras(widget.game.name);
        _isLoadingIgdb = false;
      });
    }
  }

  Game get _game => _detailedGame ?? widget.game;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          SliverToBoxAdapter(
            child: _isLoadingRawg ? _buildLoadingContent() : _buildContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 280,
      pinned: true,
      backgroundColor: AppTheme.background,
      leading: IconButton(
        icon: _iconButton(Icons.arrow_back_rounded),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: _iconButton(
            _isFavorite ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
            color: _isFavorite ? AppTheme.accent : AppTheme.textPrimary,
            borderColor: _isFavorite ? AppTheme.accent : AppTheme.cardBorder,
          ),
          onPressed: () {
            setState(() => _isFavorite = !_isFavorite);
            widget.onFavoriteToggle();
          },
        ),
        const SizedBox(width: 8),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            _buildHeroImage(),
            Positioned(
              bottom: 0, left: 0, right: 0, height: 120,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, AppTheme.background],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _iconButton(IconData icon,
      {Color color = AppTheme.textPrimary,
      Color borderColor = AppTheme.cardBorder}) {
    return Container(
      width: 36, height: 36,
      decoration: BoxDecoration(
        color: AppTheme.background.withOpacity(0.8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor),
      ),
      child: Icon(icon, color: color, size: 18),
    );
  }

  Widget _buildHeroImage() {
    final img = _game.backgroundImage;
    if (img != null && img.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: img,
        fit: BoxFit.cover,
        placeholder: (_, __) => Shimmer.fromColors(
          baseColor: AppTheme.surface,
          highlightColor: AppTheme.surfaceElevated,
          child: Container(color: AppTheme.surface),
        ),
        errorWidget: (_, __, ___) => _placeholderHero(),
      );
    }
    return _placeholderHero();
  }

  Widget _placeholderHero() => Container(
        color: AppTheme.surface,
        child: const Center(
          child: Icon(Icons.sports_esports_rounded, size: 80, color: AppTheme.textMuted),
        ),
      );

  Widget _buildContent() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTitleRow(),
          const SizedBox(height: 12),
          _buildMetaRow(),
          const SizedBox(height: 16),
          _buildApiSourceRow(),
          const SizedBox(height: 20),
          _buildDivider(),
          const SizedBox(height: 20),
          _buildStatsRow(),
          const SizedBox(height: 20),
          _buildDivider(),
          const SizedBox(height: 20),
          _buildIgdbSection(),
          _buildDescriptionSection(),
          _buildScreenshotsSection(),
          if (_game.platforms.isNotEmpty) ...[
            _buildSectionTitle('PLATFORMS'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: _game.platforms
                  .map((p) => _buildChip(p, Icons.gamepad_rounded))
                  .toList(),
            ),
            const SizedBox(height: 24),
          ],
          if (_game.genres.isNotEmpty) ...[
            _buildSectionTitle('GENRES'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: _game.genres
                  .map((g) => _buildChip(g, Icons.category_rounded, color: AppTheme.accent))
                  .toList(),
            ),
            const SizedBox(height: 24),
          ],
          if (_game.developers != null) ...[
            _buildSectionTitle('DEVELOPER'),
            const SizedBox(height: 12),
            _buildInfoRow(Icons.code_rounded, _game.developers!, AppTheme.accentSecondary),
          ],
        ],
      ),
    );
  }

  Widget _buildTitleRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            _game.name,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: AppTheme.textPrimary, fontSize: 24, height: 1.2),
          ),
        ),
        if (_game.rating != null) ...[
          const SizedBox(width: 12),
          _buildRatingBadge(_game.rating!),
        ],
      ],
    );
  }

  Widget _buildMetaRow() {
    return Row(
      children: [
        if (_game.released != null) ...[
          _buildMetaItem(Icons.calendar_today_rounded, _formatDate(_game.released!)),
          const SizedBox(width: 16),
        ],
        if (_game.ratingsCount != null)
          _buildMetaItem(Icons.people_rounded,
              '${_formatCount(_game.ratingsCount!)} ratings'),
      ],
    );
  }

  Widget _buildApiSourceRow() {
    return Row(
      children: [
        _buildSourceBadge('RAWG', AppTheme.accent),
        const SizedBox(width: 8),
        _buildSourceBadge('IGDB', AppTheme.accentSecondary),
      ],
    );
  }

  Widget _buildSourceBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 5, height: 5,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 5),
          Text(label,
              style: TextStyle(
                  color: color, fontSize: 10,
                  fontWeight: FontWeight.w700, letterSpacing: 1)),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        if (_game.rating != null) ...[
          _buildStatBox('RAWG RATING', _game.rating!.toStringAsFixed(2), AppTheme.gold),
          const SizedBox(width: 10),
        ],
        if (_igdbExtras?.criticRating != null) ...[
          _buildStatBox('IGDB SCORE',
              _igdbExtras!.criticRating!.toStringAsFixed(0), AppTheme.accentSecondary),
          const SizedBox(width: 10),
        ],
        if (_game.platforms.isNotEmpty)
          _buildStatBox('PLATFORMS', _game.platforms.length.toString(), AppTheme.accent),
      ],
    );
  }

  Widget _buildIgdbSection() {
    if (_isLoadingIgdb) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('FROM IGDB'),
          const SizedBox(height: 12),
          Shimmer.fromColors(
            baseColor: AppTheme.surface,
            highlightColor: AppTheme.surfaceElevated,
            child: Container(
                height: 50,
                decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(8))),
          ),
          const SizedBox(height: 24),
          _buildDivider(),
          const SizedBox(height: 24),
        ],
      );
    }
    if (_igdbExtras == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('FROM IGDB'),
        const SizedBox(height: 12),
        Row(
          children: [
            if (_igdbExtras!.ageRating != null)
              _buildAgeRatingBadge(_igdbExtras!.ageRating!),
            if (_igdbExtras!.criticRating != null) ...[
              const SizedBox(width: 12),
              _buildIgdbScorePill(_igdbExtras!.criticRating!),
            ],
          ],
        ),
        const SizedBox(height: 24),
        _buildDivider(),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildAgeRatingBadge(String rating) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.error.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.error.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          const Icon(Icons.shield_rounded, color: AppTheme.error, size: 18),
          const SizedBox(height: 4),
          Text(rating,
              style: const TextStyle(
                  color: AppTheme.error, fontSize: 11, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _buildIgdbScorePill(double score) {
    final color = score >= 80
        ? AppTheme.success
        : score >= 60 ? AppTheme.gold : AppTheme.error;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(score.toStringAsFixed(0),
              style: TextStyle(
                  color: color, fontSize: 20, fontWeight: FontWeight.w800)),
          Text('IGDB SCORE',
              style: TextStyle(
                  color: color.withOpacity(0.6),
                  fontSize: 9, letterSpacing: 1.2, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildDescriptionSection() {
    final igdbSummary = _igdbExtras?.summary;
    final rawgDesc = _game.description;
    final description =
        (igdbSummary != null && igdbSummary.length > (rawgDesc?.length ?? 0))
            ? igdbSummary
            : rawgDesc;
    if (description == null || description.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('ABOUT'),
        const SizedBox(height: 12),
        Text(description,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppTheme.textSecondary, height: 1.6, fontSize: 15),
            maxLines: 8,
            overflow: TextOverflow.ellipsis),
        const SizedBox(height: 24),
        _buildDivider(),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildScreenshotsSection() {
    final shots = _igdbExtras?.screenshots ?? [];
    if (shots.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('SCREENSHOTS  ·  via IGDB'),
        const SizedBox(height: 12),
        SizedBox(
          height: 130,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: shots.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, i) => ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CachedNetworkImage(
                imageUrl: shots[i],
                width: 200, height: 130, fit: BoxFit.cover,
                placeholder: (_, __) => Shimmer.fromColors(
                  baseColor: AppTheme.surface,
                  highlightColor: AppTheme.surfaceElevated,
                  child: Container(width: 200, color: AppTheme.surface),
                ),
                errorWidget: (_, __, ___) => Container(
                  width: 200, color: AppTheme.surface,
                  child: const Icon(Icons.broken_image_rounded,
                      color: AppTheme.textMuted),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        _buildDivider(),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildRatingBadge(double rating) {
    final color = rating >= 4.5
        ? AppTheme.gold
        : rating >= 3.5 ? AppTheme.success : AppTheme.accentSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.5), width: 1),
      ),
      child: Column(
        children: [
          Icon(Icons.star_rounded, color: color, size: 18),
          const SizedBox(height: 2),
          Text(rating.toStringAsFixed(1),
              style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.w700)),
          Text('/ 5',
              style: TextStyle(color: color.withOpacity(0.6), fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildStatBox(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.2), width: 1),
        ),
        child: Column(
          children: [
            Text(value,
                style: TextStyle(
                    color: color, fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: color.withOpacity(0.6),
                      fontSize: 9, letterSpacing: 1.5)),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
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

  Widget _buildChip(String label, IconData icon, {Color? color}) {
    final c = color ?? AppTheme.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: c.withOpacity(0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: c.withOpacity(0.2), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: c),
          const SizedBox(width: 5),
          Text(label,
              style: TextStyle(color: c, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text, Color color) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppTheme.textSecondary, fontSize: 15)),
        ),
      ],
    );
  }

  Widget _buildMetaItem(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppTheme.textMuted),
        const SizedBox(width: 4),
        Text(text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textMuted, fontSize: 13)),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
            colors: [Colors.transparent, AppTheme.cardBorder, Colors.transparent]),
      ),
    );
  }

  Widget _buildLoadingContent() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Shimmer.fromColors(
        baseColor: AppTheme.surface,
        highlightColor: AppTheme.surfaceElevated,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(height: 32, width: 250,
                decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(6))),
            const SizedBox(height: 16),
            Container(height: 16, width: 180,
                decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(4))),
            const SizedBox(height: 24),
            Container(height: 80,
                decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(10))),
            const SizedBox(height: 24),
            Container(height: 120,
                decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(10))),
          ],
        ),
      ),
    );
  }

  String _formatDate(String date) {
    try {
      final parts = date.split('-');
      const months = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
          'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${months[int.parse(parts[1])]} ${parts[0]}';
    } catch (_) {
      return date;
    }
  }

  String _formatCount(int count) {
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}K';
    return count.toString();
  }
}
