import 'package:flutter/material.dart';
import '../models/movie.dart';

class MovieDetailScreen extends StatelessWidget {
  static const routeName = '/detalle';

  final Movie movie;

  const MovieDetailScreen({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(movie.title),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: movie.imageUrl.isNotEmpty
                  ? Image.network(movie.imageUrl, height: 250, fit: BoxFit.cover)
                  : const Icon(Icons.movie, size: 120),
            ),
            const SizedBox(height: 16),
            Text('Título: ${movie.title}', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            Text('Año: ${movie.year}'),
            const SizedBox(height: 8),
            Text('Director: ${movie.director}'),
            const SizedBox(height: 8),
            Text('Género: ${movie.genre}'),
            const SizedBox(height: 16),
            const Text('Sinopsis:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(movie.synopsis),
          ],
        ),
      ),
    );
  }
}
