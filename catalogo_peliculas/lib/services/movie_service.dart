import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/movie.dart';

// URl
const String baseUrl = 'https://catalogo-peliculas-flutter-default-rtdb.firebaseio.com';

class MovieService {
  // GET /movies.json
  static Future<List<Movie>> fetchMovies() async {
    final url = Uri.parse('$baseUrl/movies.json');
    final resp = await http.get(url);

    if (resp.statusCode != 200) {
      throw Exception('Error al obtener películas');
    }

    final data = json.decode(resp.body);
    if (data == null) return [];

    final List<Movie> movies = [];
    (data as Map<String, dynamic>).forEach((key, value) {
      movies.add(Movie.fromJson(Map<String, dynamic>.from(value), id: key));
    });
    return movies;
  }

  // POST /movies.json
  static Future<void> addMovie(Movie movie) async {
    final url = Uri.parse('$baseUrl/movies.json');
    final resp = await http.post(
      url,
      body: json.encode(movie.toJson()),
    );

    if (resp.statusCode >= 400) {
      throw Exception('Error al agregar película');
    }
  }

  // DELETE /movies/{id}.json
  static Future<void> deleteMovie(String id) async {
    final url = Uri.parse('$baseUrl/movies/$id.json');
    final resp = await http.delete(url);

    if (resp.statusCode >= 400) {
      throw Exception('Error al eliminar película');
    }
  }
}
