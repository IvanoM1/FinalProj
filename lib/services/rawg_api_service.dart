import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/game.dart';

class RawgApiService {
  // RAWG API - free tier, get your key at https://rawg.io/apidocs
  static const String _apiKey = '59d2f4faa0c24b98a7a147a306cabaae';
  static const String _baseUrl = 'https://api.rawg.io/api';

  Future<List<Game>> fetchGames({
    int page = 1,
    int pageSize = 20,
    String? search,
    String? genre,
    String ordering = '-rating',
  }) async {
    final queryParams = {
      'key': _apiKey,
      'page': page.toString(),
      'page_size': pageSize.toString(),
      'ordering': ordering,
    };

    if (search != null && search.isNotEmpty) {
      queryParams['search'] = search;
    }
    if (genre != null && genre.isNotEmpty) {
      queryParams['genres'] = genre;
    }

    final uri = Uri.parse('$_baseUrl/games').replace(queryParameters: queryParams);

    try {
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['results'] as List;
        return results.map((g) => Game.fromJson(g)).toList();
      } else {
        throw Exception('Failed to load games: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Game> fetchGameDetail(int gameId) async {
    final uri = Uri.parse('$_baseUrl/games/$gameId').replace(
      queryParameters: {'key': _apiKey},
    );

    try {
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Game.fromJson(data);
      } else {
        throw Exception('Failed to load game detail: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<List<Map<String, dynamic>>> fetchGenres() async {
    final uri = Uri.parse('$_baseUrl/genres').replace(
      queryParameters: {'key': _apiKey},
    );

    try {
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data['results']);
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  // Fallback mock data when API key is not set
  List<Game> getMockGames() {
    return [
      Game(
        id: 1,
        name: 'The Witcher 3: Wild Hunt',
        backgroundImage: 'https://media.rawg.io/media/games/618/618c2031a07bbff6b4f611f10b6bcdbc.jpg',
        rating: 4.66,
        ratingsCount: 6893,
        released: '2015-05-18',
        genres: ['RPG', 'Adventure'],
        platforms: ['PC', 'PlayStation 4', 'Xbox One', 'Nintendo Switch'],
        description: 'An open-world action RPG set in a visually stunning fantasy universe full of meaningful choices and impactful consequences.',
        developers: 'CD Projekt Red',
      ),
      Game(
        id: 2,
        name: 'Red Dead Redemption 2',
        backgroundImage: 'https://media.rawg.io/media/games/511/5118aff5091cb3efec399c808f8c598f.jpg',
        rating: 4.65,
        ratingsCount: 5298,
        released: '2018-10-26',
        genres: ['Action', 'Adventure'],
        platforms: ['PC', 'PlayStation 4', 'Xbox One'],
        description: 'America, 1899. The end of the Wild West era has begun. After a robbery goes badly wrong, Arthur Morgan and the Van der Linde gang are forced to flee.',
        developers: 'Rockstar Games',
      ),
      Game(
        id: 3,
        name: 'Elden Ring',
        backgroundImage: 'https://media.rawg.io/media/games/b29/b294fdd866dcdb643e7bab370a552855.jpg',
        rating: 4.56,
        ratingsCount: 3921,
        released: '2022-02-25',
        genres: ['Action', 'RPG'],
        platforms: ['PC', 'PlayStation 4', 'PlayStation 5', 'Xbox One', 'Xbox Series S/X'],
        description: 'A new fantasy action RPG. Rise, Tarnished, and be guided by grace to brandish the power of the Elden Ring.',
        developers: 'FromSoftware',
      ),
      Game(
        id: 4,
        name: 'God of War',
        backgroundImage: 'https://media.rawg.io/media/games/4be/4be6a6ad0364751a96229c56bf69be73.jpg',
        rating: 4.62,
        ratingsCount: 4102,
        released: '2018-04-20',
        genres: ['Action', 'Adventure'],
        platforms: ['PlayStation 4', 'PC'],
        description: 'His vengeance against the Gods of Olympus years behind him, Kratos now lives as a man in the realm of Norse Gods and monsters.',
        developers: 'SIE Santa Monica Studio',
      ),
      Game(
        id: 5,
        name: 'Cyberpunk 2077',
        backgroundImage: 'https://media.rawg.io/media/games/26d/26d4437715bee60138dab4a7c8c59c92.jpg',
        rating: 4.12,
        ratingsCount: 5701,
        released: '2020-12-10',
        genres: ['Action', 'RPG'],
        platforms: ['PC', 'PlayStation 4', 'PlayStation 5', 'Xbox One', 'Xbox Series S/X'],
        description: 'Cyberpunk 2077 is an open-world, action-adventure story set in Night City, a megalopolis obsessed with power, glamour and body modification.',
        developers: 'CD Projekt Red',
      ),
      Game(
        id: 6,
        name: 'Hollow Knight',
        backgroundImage: 'https://media.rawg.io/media/games/4cf/4cfc6b7f1850590a4634b08bfab308ab.jpg',
        rating: 4.42,
        ratingsCount: 2983,
        released: '2017-02-24',
        genres: ['Action', 'Indie'],
        platforms: ['PC', 'Nintendo Switch', 'PlayStation 4', 'Xbox One'],
        description: 'A challenging 2D action-adventure. Forge your own path through a vast underground kingdom of insects and heroes.',
        developers: 'Team Cherry',
      ),
      Game(
        id: 7,
        name: 'Hades',
        backgroundImage: 'https://media.rawg.io/media/games/1f4/1f47a270b8f241f1a1a5eb50e98e3dca.jpg',
        rating: 4.49,
        ratingsCount: 2756,
        released: '2020-09-17',
        genres: ['Action', 'Indie', 'RPG'],
        platforms: ['PC', 'Nintendo Switch', 'PlayStation 4', 'PlayStation 5', 'Xbox One'],
        description: 'Defy the god of the dead as you hack and slash out of the Underworld in this rogue-like dungeon crawler from the creators of Bastion and Transistor.',
        developers: 'Supergiant Games',
      ),
      Game(
        id: 8,
        name: 'Disco Elysium',
        backgroundImage: 'https://media.rawg.io/media/games/d69/d69810315bd7e226ea2d21f337ffe00a.jpg',
        rating: 4.51,
        ratingsCount: 1843,
        released: '2019-10-15',
        genres: ['RPG', 'Adventure'],
        platforms: ['PC', 'PlayStation 4', 'PlayStation 5', 'Xbox One'],
        description: 'You\'re a detective with a unique skill system at your disposal and a whole city block to carve your path across.',
        developers: 'ZA/UM',
      ),
    ];
  }
}
