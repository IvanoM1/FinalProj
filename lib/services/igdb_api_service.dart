import 'dart:convert';
import 'package:http/http.dart' as http;

/// IGDB API Service (by Twitch)
/// Provides supplemental game data: screenshots, age ratings, summary
///
/// Setup:
/// 1. Go to https://dev.twitch.tv/console and register an app
/// 2. Get your Client ID and Client Secret
/// 3. Replace the constants below
///
/// IGDB uses OAuth2 — this service handles token fetching automatically.
class IgdbApiService {
  static const String _clientId = 'u612hkec25p661kxkl5ai5aforxr6f';
  static const String _clientSecret = 'p2s19itbe4436iw4eu0b0uyjcq9eiu';
  static const String _baseUrl = 'https://api.igdb.com/v4';
  static const String _authUrl =
      'https://id.twitch.tv/oauth2/token?grant_type=client_credentials';

  String? _accessToken;
  DateTime? _tokenExpiry;

  // ── Auth ──────────────────────────────────────────────────────────────────

  Future<String?> _getAccessToken() async {
    // Return cached token if still valid
    if (_accessToken != null &&
        _tokenExpiry != null &&
        DateTime.now().isBefore(_tokenExpiry!)) {
      return _accessToken;
    }

    try {
      final response = await http.post(
        Uri.parse(
            '$_authUrl&client_id=$_clientId&client_secret=$_clientSecret'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _accessToken = data['access_token'];
        final expiresIn = data['expires_in'] as int;
        _tokenExpiry =
            DateTime.now().add(Duration(seconds: expiresIn - 60));
        return _accessToken;
      }
    } catch (_) {}
    return null;
  }

  Future<Map<String, String>> _buildHeaders() async {
    final token = await _getAccessToken();
    return {
      'Client-ID': _clientId,
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  // ── Search by name ────────────────────────────────────────────────────────

  /// Searches IGDB for a game by name and returns the best match's IGDB ID.
  Future<int?> findGameId(String gameName) async {
    try {
      final headers = await _buildHeaders();
      final body = '''
        search "${gameName.replaceAll('"', '')}";
        fields id, name;
        limit 1;
      ''';

      final response = await http.post(
        Uri.parse('$_baseUrl/games'),
        headers: headers,
        body: body,
      );

      if (response.statusCode == 200) {
        final results = json.decode(response.body) as List;
        if (results.isNotEmpty) return results[0]['id'] as int;
      }
    } catch (_) {}
    return null;
  }

  // ── Game extras ───────────────────────────────────────────────────────────

  /// Fetches supplemental detail for a game: summary, age rating, screenshots.
  Future<IgdbGameExtra?> fetchGameExtras(String gameName) async {
    try {
      final igdbId = await findGameId(gameName);
      print('IGDB found ID: $igdbId for "$gameName"'); // 1st print

      if (igdbId == null) return null;

      final headers = await _buildHeaders();
      final body = '''
        fields id, name, summary, rating, rating_count,
              age_ratings.*,
              screenshots.url, screenshots.image_id;
        where id = $igdbId;
        limit 1;
      ''';

      final response = await http.post(
        Uri.parse('$_baseUrl/games'),
        headers: headers,
        body: body,
      );

      if (response.statusCode == 200) {
        final results = json.decode(response.body) as List;
        print('IGDB raw response: $results');
        if (results.isNotEmpty) {
          final extras = IgdbGameExtra.fromJson(results[0]);
          print('IGDB extras fetched: rating=${extras.criticRating}, age=${extras.ageRating}'); // 2nd print
          return extras;
        }
      }
    } catch (_) {}
    return null;
  }

  // ── Mock fallback ─────────────────────────────────────────────────────────

  IgdbGameExtra getMockExtras(String gameName) {
    final mockData = <String, IgdbGameExtra>{
      'The Witcher 3: Wild Hunt': IgdbGameExtra(
        summary:
            'An open-world action RPG set in a dark fantasy universe full of meaningful choices. Play as Geralt of Rivia, a mercenary monster-slayer, and navigate a wartorn world.',
        ageRating: 'M (Mature 17+)',
        criticRating: 94.0,
        screenshots: [
          'https://images.igdb.com/igdb/image/upload/t_screenshot_big/sc49p0.jpg',
          'https://images.igdb.com/igdb/image/upload/t_screenshot_big/sc49p1.jpg',
        ],
      ),
      'Red Dead Redemption 2': IgdbGameExtra(
        summary:
            'An epic tale of life in America\'s unforgiving heartland. The game\'s vast and atmospheric world also provides the foundation for a brand new online multiplayer experience.',
        ageRating: 'M (Mature 17+)',
        criticRating: 97.0,
        screenshots: [],
      ),
      'Elden Ring': IgdbGameExtra(
        summary:
            'A new fantasy action RPG where worlds collide. Created by Hidetaka Miyazaki and George R. R. Martin. Unravel the mysteries of the Elden Ring\'s destruction.',
        ageRating: 'M (Mature 17+)',
        criticRating: 96.0,
        screenshots: [],
      ),
    };

    return mockData[gameName] ??
        IgdbGameExtra(
          summary: null,
          ageRating: 'Not Rated',
          criticRating: null,
          screenshots: [],
        );
  }
}

// ── Model ─────────────────────────────────────────────────────────────────────

class IgdbGameExtra {
  final String? summary;
  final String? ageRating;
  final double? criticRating;
  final List<String> screenshots;

  IgdbGameExtra({
    this.summary,
    this.ageRating,
    this.criticRating,
    required this.screenshots,
  });

  factory IgdbGameExtra.fromJson(Map<String, dynamic> json) {
    // Parse age rating
    String? ageRating;
    if (json['age_ratings'] != null && (json['age_ratings'] as List).isNotEmpty) {
      final rating = (json['age_ratings'] as List)[0];
      // IGDB ESRB category = 1, PEGI = 2
      final category = rating['category'];
      final ratingVal = rating['rating'];
      if (category == 1) {
        // ESRB
        const esrb = {
          1: 'RP (Rating Pending)',
          2: 'EC (Early Childhood)',
          3: 'E (Everyone)',
          4: 'E10+ (Everyone 10+)',
          5: 'T (Teen)',
          6: 'M (Mature 17+)',
          7: 'AO (Adults Only)',
        };
        ageRating = esrb[ratingVal] ?? 'Not Rated';
      } else if (category == 2) {
        // PEGI
        const pegi = {
          1: 'PEGI 3',
          2: 'PEGI 7',
          3: 'PEGI 12',
          4: 'PEGI 16',
          5: 'PEGI 18',
        };
        ageRating = pegi[ratingVal] ?? 'Not Rated';
      }
    }

    // Parse screenshots — convert thumb URLs to full-size
    List<String> screenshots = [];
    if (json['screenshots'] != null) {
      screenshots = (json['screenshots'] as List)
          .take(4)
          .map((s) {
            final imageId = s['image_id']?.toString() ?? '';
            return 'https://images.igdb.com/igdb/image/upload/t_screenshot_big/$imageId.jpg';
          })
          .where((url) => url.isNotEmpty)
          .toList();
    }

    return IgdbGameExtra(
      summary: json['summary']?.toString(),
      ageRating: ageRating,
      criticRating: (json['rating'] as num?)?.toDouble(),
      screenshots: screenshots,
    );
  }
}
