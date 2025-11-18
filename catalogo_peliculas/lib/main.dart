import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

/// 🔗 URL de tu Realtime Database
const String baseUrl =
    'https://catalogo-peliculas-flutter-default-rtdb.firebaseio.com';

void main() {
  runApp(const MyApp());
}

/// Modelo película
class Movie {
  final String id;
  final String title;
  final String year;
  final String director;
  final String genre;
  final String synopsis;
  final String imageUrl;

  Movie({
    required this.id,
    required this.title,
    required this.year,
    required this.director,
    required this.genre,
    required this.synopsis,
    required this.imageUrl,
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Catálogo de Películas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
      ),
      home: const HomeScreen(),
    );
  }
}

///  PANTALLA DE INICIO 
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _goToRegister(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const RegisterScreen()),
    );
  }

  void _goToCatalog(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const CatalogScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bienvenido'),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          
          Image.network(
            'https://images.pexels.com/photos/7991374/pexels-photo-7991374.jpeg?auto=compress&cs=tinysrgb&w=1200',
            fit: BoxFit.cover,
          ),
          
          Container(
            color: Colors.black.withOpacity(0.5),
          ),
          Center(
            child: SingleChildScrollView(
              child: Card(
                color: Colors.white.withOpacity(0.9),
                elevation: 8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Catálogo de Películas',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Bienvenido a la aplicación.\n'
                        'Regístrate o ingresa para ver el catálogo.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => _goToRegister(context),
                          child: const Text('Registrarse'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () => _goToCatalog(context),
                          child: const Text('Ingresar'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// PANTALLA DE REGISTRO
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _registerUser() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    final newUser = {
      'name': _nameCtrl.text.trim(),
      'email': _emailCtrl.text.trim(),
      'createdAt': DateTime.now().toIso8601String(),
    };

    try {
      final url = Uri.parse('$baseUrl/users.json');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(newUser),
      );

      if (response.statusCode == 200) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Usuario registrado correctamente')),
        );
        // Ir al catálogo después de registrarse
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const CatalogScreen()),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al registrar usuario')),
        );
      }
    } catch (e) {
      debugPrint('Error registrando usuario: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error de conexión')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registro de usuario'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Nombre'),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Ingresa tu nombre' : null,
              ),
              TextFormField(
                controller: _emailCtrl,
                decoration: const InputDecoration(labelText: 'Correo'),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ingresa tu correo';
                  }
                  if (!value.contains('@')) {
                    return 'Correo no válido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _registerUser,
                  child: _isSaving
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : const Text('Registrar y continuar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// PANTALLA DE CATÁLOGO
class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  bool _isLoading = false;
  List<Movie> _movies = [];

  @override
  void initState() {
    super.initState();
    _fetchMovies();
  }

  Future<void> _fetchMovies() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final url = Uri.parse('$baseUrl/movies.json');
      final response = await http.get(url);

      if (response.statusCode == 200 && response.body != 'null') {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final List<Movie> loaded = [];
        data.forEach((id, movieData) {
          loaded.add(
            Movie(
              id: id,
              title: movieData['title'] ?? '',
              year: movieData['year'] ?? '',
              director: movieData['director'] ?? '',
              genre: movieData['genre'] ?? '',
              synopsis: movieData['synopsis'] ?? '',
              imageUrl: movieData['imageUrl'] ??
                  'https://via.placeholder.com/150x220.png?text=Sin+Imagen',
            ),
          );
        });
        setState(() {
          _movies = loaded;
        });
      } else {
        setState(() {
          _movies = [];
        });
      }
    } catch (e) {
      debugPrint('Error al obtener películas: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _goToAdmin() {
    Navigator.of(context)
        .push(
          MaterialPageRoute(builder: (_) => const AdminScreen()),
        )
        .then((_) {
      _fetchMovies();
    });
  }

  void _goToDetails(Movie movie) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => MovieDetailScreen(movie: movie)),
    );
  }

  void _goToHome() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catálogo de Películas'),
        actions: [
          TextButton(
            onPressed: _goToHome,
            child: const Text(
              'Inicio',
              style: TextStyle(color: Colors.white),
            ),
          ),
          TextButton(
            onPressed: () {},
            child: const Text(
              'Catálogo',
              style: TextStyle(color: Colors.white),
            ),
          ),
          IconButton(
            onPressed: _goToAdmin,
            icon: const Icon(Icons.admin_panel_settings),
            tooltip: 'Administrar',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _movies.isEmpty
              ? const Center(
                  child: Text('No hay películas registradas.'),
                )
              : RefreshIndicator(
                  onRefresh: _fetchMovies,
                  child: ListView.builder(
                    itemCount: _movies.length,
                    itemBuilder: (ctx, i) {
                      final movie = _movies[i];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        child: ListTile(
                          leading: Image.network(
                            movie.imageUrl,
                            width: 50,
                            fit: BoxFit.cover,
                          ),
                          title: Text(movie.title),
                          subtitle: Text('${movie.year} • ${movie.genre}'),
                          onTap: () => _goToDetails(movie),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}

///  DESCRIPCIÓN DE LA PELÍCULA
class MovieDetailScreen extends StatelessWidget {
  final Movie movie;

  const MovieDetailScreen({super.key, required this.movie});

  void _goToCatalog(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const CatalogScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(movie.title),
        actions: [
          TextButton(
            onPressed: () => _goToCatalog(context),
            child: const Text(
              'Catálogo',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Image.network(
                movie.imageUrl,
                height: 220,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              movie.title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text('Año: ${movie.year}'),
            Text('Director: ${movie.director}'),
            Text('Género: ${movie.genre}'),
            const SizedBox(height: 16),
            const Text(
              'Sinopsis',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            Text(movie.synopsis),
          ],
        ),
      ),
    );
  }
}

///(alta y baja en Firebase)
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

  bool _isSaving = false;
  bool _isLoadingList = false;
  List<Movie> _movies = [];

  @override
  void initState() {
    super.initState();
    _loadMovies();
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

  Future<void> _loadMovies() async {
    setState(() {
      _isLoadingList = true;
    });
    try {
      final url = Uri.parse('$baseUrl/movies.json');
      final response = await http.get(url);
      if (response.statusCode == 200 && response.body != 'null') {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final List<Movie> loaded = [];
        data.forEach((id, movieData) {
          loaded.add(
            Movie(
              id: id,
              title: movieData['title'] ?? '',
              year: movieData['year'] ?? '',
              director: movieData['director'] ?? '',
              genre: movieData['genre'] ?? '',
              synopsis: movieData['synopsis'] ?? '',
              imageUrl: movieData['imageUrl'] ??
                  'https://via.placeholder.com/150x220.png?text=Sin+Imagen',
            ),
          );
        });
        setState(() {
          _movies = loaded;
        });
      } else {
        setState(() {
          _movies = [];
        });
      }
    } catch (e) {
      debugPrint('Error cargando películas en Admin: $e');
    } finally {
      setState(() {
        _isLoadingList = false;
      });
    }
  }

  Future<void> _saveMovie() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    final newMovie = {
      'title': _titleCtrl.text.trim(),
      'year': _yearCtrl.text.trim(),
      'director': _directorCtrl.text.trim(),
      'genre': _genreCtrl.text.trim(),
      'synopsis': _synopsisCtrl.text.trim(),
      'imageUrl': _imageUrlCtrl.text.trim().isEmpty
          ? 'https://via.placeholder.com/150x220.png?text=Sin+Imagen'
          : _imageUrlCtrl.text.trim(),
    };

    try {
      final url = Uri.parse('$baseUrl/movies.json');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(newMovie),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Película guardada en Firebase')),
        );
        _titleCtrl.clear();
        _yearCtrl.clear();
        _directorCtrl.clear();
        _genreCtrl.clear();
        _synopsisCtrl.clear();
        _imageUrlCtrl.clear();
        await _loadMovies();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al guardar la película')),
        );
      }
    } catch (e) {
      debugPrint('Error guardando película: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error de conexión')),
      );
    } finally {
      setState(() {
        _isSaving = false;
      });
    }
  }

  Future<void> _deleteMovie(String id) async {
    try {
      final url = Uri.parse('$baseUrl/movies/$id.json');
      final response = await http.delete(url);
      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Película eliminada')),
        );
        await _loadMovies();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al eliminar la película')),
        );
      }
    } catch (e) {
      debugPrint('Error eliminando película: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error de conexión')),
      );
    }
  }

  void _goToCatalog() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const CatalogScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Administrar Películas'),
        actions: [
          TextButton(
            onPressed: _goToCatalog,
            child: const Text(
              'Catálogo',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              /// FORMULARIO 
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _titleCtrl,
                      decoration: const InputDecoration(labelText: 'Título'),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Ingresa el título' : null,
                    ),
                    TextFormField(
                      controller: _yearCtrl,
                      decoration: const InputDecoration(labelText: 'Año'),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Ingresa el año' : null,
                    ),
                    TextFormField(
                      controller: _directorCtrl,
                      decoration: const InputDecoration(labelText: 'Director'),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Ingresa el director' : null,
                    ),
                    TextFormField(
                      controller: _genreCtrl,
                      decoration: const InputDecoration(labelText: 'Género'),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Ingresa el género' : null,
                    ),
                    TextFormField(
                      controller: _synopsisCtrl,
                      decoration: const InputDecoration(labelText: 'Sinopsis'),
                      maxLines: 3,
                      validator: (value) => value == null || value.isEmpty
                          ? 'Ingresa la sinopsis'
                          : null,
                    ),
                    TextFormField(
                      controller: _imageUrlCtrl,
                      decoration: const InputDecoration(
                          labelText: 'URL de la imagen (opcional)'),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _saveMovie,
                        child: _isSaving
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text('Guardar película'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 8),
              const Text(
                'Películas registradas',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              _isLoadingList
                  ? const Center(child: CircularProgressIndicator())
                  : _movies.isEmpty
                      ? const Text('No hay películas registradas.')
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _movies.length,
                          itemBuilder: (ctx, i) {
                            final movie = _movies[i];
                            return ListTile(
                              title: Text(movie.title),
                              subtitle: Text('${movie.year} • ${movie.genre}'),
                              trailing: IconButton(
                                icon:
                                    const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _deleteMovie(movie.id),
                              ),
                            );
                          },
                        ),
            ],
          ),
        ),
      ),
    );
  }
}
