import 'package:flutter/material.dart';
import '../models/game.dart';
import '../services/rawg_api_service.dart';
import '../services/favorites_service.dart';
import '../widgets/game_card.dart';
import '../theme/app_theme.dart';
import 'game_detail_page.dart';
import 'package:shimmer/shimmer.dart';

class BrowsePage extends StatefulWidget {
  const BrowsePage({super.key});

  @override
  State<BrowsePage> createState() => _BrowsePageState();
}

class _BrowsePageState extends State<BrowsePage> {
  final RawgApiService _apiService = RawgApiService();
  final FavoritesService _favoritesService = FavoritesService();
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<Game> _games = [];
  Set<int> _favoriteIds = {};
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasError = false;
  String _errorMessage = '';
  int _currentPage = 1;
  bool _hasMore = true;
  String _searchQuery = '';
  bool _usingMockData = false;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
    _loadGames();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 300 &&
        !_isLoadingMore &&
        _hasMore &&
        !_usingMockData) {
      _loadMoreGames();
    }
  }

  Future<void> _loadFavorites() async {
    final ids = await _favoritesService.getFavoriteIds();
    if (mounted) setState(() => _favoriteIds = ids.toSet());
  }

  Future<void> _loadGames({bool refresh = false}) async {
    if (refresh) {
      setState(() {
        _games = [];
        _currentPage = 1;
        _hasMore = true;
        _isLoading = true;
        _hasError = false;
      });
    }

    try {
      final games = await _apiService.fetchGames(
        page: _currentPage,
        search: _searchQuery,
      );
      if (mounted) {
        setState(() {
          _games = games;
          _isLoading = false;
          _usingMockData = false;
          _hasMore = games.length >= 20;
        });
      }
    } catch (e) {
      // Fall back to mock data if API fails
      if (mounted) {
        setState(() {
          _games = _apiService.getMockGames();
          _isLoading = false;
          _usingMockData = true;
          _hasMore = false;
        });
      }
    }
  }

  Future<void> _loadMoreGames() async {
    if (_isLoadingMore || !_hasMore) return;
    setState(() => _isLoadingMore = true);

    try {
      _currentPage++;
      final moreGames = await _apiService.fetchGames(
        page: _currentPage,
        search: _searchQuery,
      );
      if (mounted) {
        setState(() {
          _games.addAll(moreGames);
          _isLoadingMore = false;
          _hasMore = moreGames.length >= 20;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingMore = false;
          _currentPage--;
        });
      }
    }
  }

  void _onSearch(String query) {
    setState(() => _searchQuery = query);
    _loadGames(refresh: true);
  }

  Future<void> _toggleFavorite(Game game) async {
    await _favoritesService.toggleFavorite == null
        ? null
        : await _favoritesService.saveFavoriteGame(game);

    final isFav = await _favoritesService.isFavorite(game.id);
    if (isFav) {
      await _favoritesService.removeFavoriteGame(game.id);
    } else {
      await _favoritesService.saveFavoriteGame(game);
    }

    await _loadFavorites();
  }

  Future<void> _handleFavoriteTap(Game game) async {
    final isFav = _favoriteIds.contains(game.id);
    if (isFav) {
      await _favoritesService.removeFavoriteGame(game.id);
    } else {
      await _favoritesService.saveFavoriteGame(game);
    }
    await _loadFavorites();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSearchBar(),
            if (_usingMockData) _buildMockDataBanner(),
            Expanded(child: _buildContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'GAME VAULT',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: AppTheme.textPrimary,
                      letterSpacing: 3,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                'DISCOVER YOUR NEXT ADVENTURE',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.accent,
                      fontSize: 10,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
          const Spacer(),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.accentGlow,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppTheme.accent, width: 1),
            ),
            child: const Icon(
              Icons.sports_esports_rounded,
              color: AppTheme.accent,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: TextField(
        controller: _searchController,
        onSubmitted: _onSearch,
        onChanged: (v) {
          if (v.isEmpty) _onSearch('');
        },
        style: Theme.of(context)
            .textTheme
            .bodyLarge
            ?.copyWith(color: AppTheme.textPrimary),
        decoration: InputDecoration(
          hintText: 'Search games...',
          prefixIcon: const Icon(Icons.search_rounded, size: 20),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: () {
                    _searchController.clear();
                    _onSearch('');
                  },
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildMockDataBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.accentSecondary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
            color: AppTheme.accentSecondary.withOpacity(0.3), width: 1),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded,
              color: AppTheme.accentSecondary, size: 14),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Add your RAWG API key to load live data',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.accentSecondary,
                    fontSize: 12,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) return _buildLoadingGrid();
    if (_hasError) return _buildError();
    if (_games.isEmpty) return _buildEmpty();

    return RefreshIndicator(
      onRefresh: () => _loadGames(refresh: true),
      color: AppTheme.accent,
      backgroundColor: AppTheme.surface,
      child: GridView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.68,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: _games.length + (_isLoadingMore ? 2 : 0),
        itemBuilder: (context, index) {
          if (index >= _games.length) {
            return _buildLoadingCard();
          }
          final game = _games[index];
          return GameCard(
            game: game,
            isFavorite: _favoriteIds.contains(game.id),
            onTap: () => _openDetail(game),
            onFavoriteToggle: () => _handleFavoriteTap(game),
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
          isFavorite: _favoriteIds.contains(game.id),
          onFavoriteToggle: () => _handleFavoriteTap(game),
        ),
      ),
    );
    await _loadFavorites();
  }

  Widget _buildLoadingGrid() {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.68,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: 8,
      itemBuilder: (_, __) => _buildLoadingCard(),
    );
  }

  Widget _buildLoadingCard() {
    return Shimmer.fromColors(
      baseColor: AppTheme.surface,
      highlightColor: AppTheme.surfaceElevated,
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline_rounded,
              color: AppTheme.error, size: 48),
          const SizedBox(height: 16),
          Text('Something went wrong',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(color: AppTheme.textPrimary)),
          const SizedBox(height: 8),
          Text(_errorMessage,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppTheme.textSecondary),
              textAlign: TextAlign.center),
          const SizedBox(height: 24),
          _buildRetryButton(),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.search_off_rounded,
              color: AppTheme.textMuted, size: 48),
          const SizedBox(height: 16),
          Text('No games found',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(color: AppTheme.textSecondary)),
          const SizedBox(height: 8),
          Text('Try a different search term',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppTheme.textMuted)),
        ],
      ),
    );
  }

  Widget _buildRetryButton() {
    return OutlinedButton.icon(
      onPressed: () => _loadGames(refresh: true),
      icon: const Icon(Icons.refresh_rounded),
      label: const Text('RETRY'),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppTheme.accent,
        side: const BorderSide(color: AppTheme.accent),
      ),
    );
  }
}
