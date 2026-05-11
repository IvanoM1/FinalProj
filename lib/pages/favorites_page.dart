import 'package:flutter/material.dart';
import '../models/game.dart';
import '../services/favorites_service.dart';
import '../widgets/game_card.dart';
import '../theme/app_theme.dart';
import 'game_detail_page.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  final FavoritesService _favoritesService = FavoritesService();
  List<Game> _favorites = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    setState(() => _isLoading = true);
    final games = await _favoritesService.getFavoriteGames();
    if (mounted) setState(() {
      _favorites = games;
      _isLoading = false;
    });
  }

  Future<void> _removeFavorite(Game game) async {
    await _favoritesService.removeFavoriteGame(game.id);
    await _loadFavorites();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${game.name} removed from favorites'),
          backgroundColor: AppTheme.surface,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          action: SnackBarAction(
            label: 'UNDO',
            textColor: AppTheme.accent,
            onPressed: () async {
              await _favoritesService.saveFavoriteGame(game);
              await _loadFavorites();
            },
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(child: _buildContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'MY VAULT',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: AppTheme.textPrimary, letterSpacing: 3),
              ),
              const SizedBox(height: 2),
              Text(
                _favorites.isEmpty
                    ? 'NO SAVED GAMES YET'
                    : '${_favorites.length} GAME${_favorites.length == 1 ? '' : 'S'} SAVED',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.accent,
                      fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const Spacer(),
          if (_favorites.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_rounded,
                  color: AppTheme.textMuted, size: 22),
              tooltip: 'Clear all favorites',
              onPressed: _confirmClearAll,
            ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) return _buildLoadingState();
    if (_favorites.isEmpty) return _buildEmptyState();

    return RefreshIndicator(
      onRefresh: _loadFavorites,
      color: AppTheme.accent,
      backgroundColor: AppTheme.surface,
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.68,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: _favorites.length,
        itemBuilder: (context, index) {
          final game = _favorites[index];
          return GameCard(
            game: game,
            isFavorite: true,
            onTap: () => _openDetail(game),
            onFavoriteToggle: () => _removeFavorite(game),
          );
        },
      ),
    );
  }

  void _openDetail(Game game) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GameDetailPage(
          game: game,
          isFavorite: true,
          onFavoriteToggle: () => _removeFavorite(game),
        ),
      ),
    );
    await _loadFavorites();
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(
              color: AppTheme.accentGlow,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.accent.withOpacity(0.3), width: 1),
            ),
            child: const Icon(Icons.bookmark_outline_rounded,
                color: AppTheme.accent, size: 36),
          ),
          const SizedBox(height: 20),
          Text('Your vault is empty',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppTheme.textPrimary)),
          const SizedBox(height: 8),
          Text(
            'Tap the bookmark icon on any\ngame to save it here',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textMuted),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(color: AppTheme.accent, strokeWidth: 2),
    );
  }

  void _confirmClearAll() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppTheme.cardBorder),
        ),
        title: Text('Clear All Favorites',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppTheme.textPrimary)),
        content: Text(
          'Remove all ${_favorites.length} games from your vault?',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('CANCEL',
                style: TextStyle(color: AppTheme.textMuted, fontSize: 12,
                    letterSpacing: 1)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _favoritesService.clearAllFavorites();
              await _loadFavorites();
            },
            child: const Text('CLEAR ALL',
                style: TextStyle(color: AppTheme.error, fontSize: 12,
                    letterSpacing: 1, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}
