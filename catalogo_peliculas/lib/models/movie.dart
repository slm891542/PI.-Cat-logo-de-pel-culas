class Movie {
  final String? id;        // id de Firebase (key del nodo)
  final String title;
  final String year;
  final String director;
  final String genre;
  final String synopsis;
  final String imageUrl;

  Movie({
    this.id,
    required this.title,
    required this.year,
    required this.director,
    required this.genre,
    required this.synopsis,
    required this.imageUrl,
  });

  factory Movie.fromJson(Map<String, dynamic> json, {String? id}) {
    return Movie(
      id: id,
      title: json['title'] ?? '',
      year: json['year'] ?? '',
      director: json['director'] ?? '',
      genre: json['genre'] ?? '',
      synopsis: json['synopsis'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'year': year,
      'director': director,
      'genre': genre,
      'synopsis': synopsis,
      'imageUrl': imageUrl,
    };
  }
}
