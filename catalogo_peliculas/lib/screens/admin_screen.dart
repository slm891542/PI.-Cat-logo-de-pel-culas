import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/movie_service.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleCtrl = TextEditingController();
  final _yearCtrl = TextEditingController();
  final _directorCtrl = TextEditingController();
  final _genreCtrl = TextEditingController();
  final _synopsisCtrl = TextEditingController();
  final _imageUrlCtrl = TextEditingController();

  late Future<List<Movie>> _futureMovies;

  @override
  void initState() {
    super.initState();
    _futureMovies = MovieService.fetchMovies();
  }

  void _refresh() {
    setState(() {
      _futureMovies = MovieService.fetchMovies();
    });
  }

  Future<void> _addMovie() async {
    if (!_formKey.currentState!.validate()) return;

    final movie = Movie(
      title: _titleCtrl.text,
      year: _yearCtrl.text,
      director: _directorCtrl.text,
      genre: _genreCtrl.text,
      synopsis: _synopsisCtrl.text,
      imageUrl: _imageUrlCtrl.text,
    );

    await MovieService.addMovie(movie);

    _titleCtrl.clear();
    _yearCtrl.clear();
    _directorCtrl.clear();
    _genreCtrl.clear();
    _synopsisCtrl.clear();
    _imageUrlCtrl.clear();

    _refresh();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Película agregada')),
    );
  }

  Future<void> _deleteMovie(Movie movie) async {
    if (movie.id == null) return;

    await MovieService.deleteMovie(movie.id!);
    _refresh();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _yearCtrl.dispose();
    _directorCtrl.dispose();
    _genreCtrl.dispose();
    _synopsisCtrl.dispose();
    _imageUrlCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Administrar catálogo'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // FORMULARIO DE ALTA
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _titleCtrl,
                    decoration: const InputDecoration(labelText: 'Título'),
                    validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
                  ),
                  TextFormField(
                    controller: _yearCtrl,
                    decoration: const InputDecoration(labelText: 'Año'),
                  ),
                  TextFormField(
                    controller: _directorCtrl,
                    decoration: const InputDecoration(labelText: 'Director'),
                  ),
                  TextFormField(
                    controller: _genreCtrl,
                    decoration: const InputDecoration(labelText: 'Género'),
                  ),
                  TextFormField(
                    controller: _synopsisCtrl,
                    decoration: const InputDecoration(labelText: 'Sinopsis'),
                    maxLines: 3,
                  ),
                  TextFormField(
                    controller: _imageUrlCtrl,
                    decoration: const InputDecoration(labelText: 'URL de la imagen'),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _addMovie,
                    child: const Text('Agregar película'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 8),
            const Text(
              'Películas registradas',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 300,
              child: FutureBuilder<List<Movie>>(
                future: _futureMovies,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }
                  final movies = snapshot.data ?? [];
                  if (movies.isEmpty) {
                    return const Center(child: Text('No hay películas.'));
                  }
                  return ListView.builder(
                    itemCount: movies.length,
                    itemBuilder: (context, index) {
                      final movie = movies[index];
                      return ListTile(
                        title: Text(movie.title),
                        subtitle: Text('${movie.year} • ${movie.genre}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteMovie(movie),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
