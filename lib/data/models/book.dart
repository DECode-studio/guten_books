import 'package:equatable/equatable.dart';

class Book extends Equatable {
  const Book({
    required this.id,
    required this.title,
    this.authors = const [],
    this.subjects = const [],
    this.bookshelves = const [],
    this.languages = const [],
    this.formats = const {},
    this.downloadCount = 0,
  });

  final int id;
  final String title;
  final List<Person> authors;
  final List<String> subjects;
  final List<String> bookshelves;
  final List<String> languages;
  final Map<String, String> formats;
  final int downloadCount;

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String? ?? 'Untitled',
      authors: (json['authors'] as List<dynamic>? ?? [])
          .map((e) => Person.fromJson(e as Map<String, dynamic>))
          .toList(),
      subjects: (json['subjects'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      bookshelves: (json['bookshelves'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      languages: (json['languages'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      formats: (json['formats'] as Map<String, dynamic>? ?? {})
          .map((key, value) => MapEntry(key, value.toString())),
      downloadCount: (json['download_count'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        authors,
        subjects,
        bookshelves,
        languages,
        formats,
        downloadCount,
      ];
}

class Person extends Equatable {
  const Person({
    required this.name,
    this.birthYear,
    this.deathYear,
  });

  final String name;
  final int? birthYear;
  final int? deathYear;

  factory Person.fromJson(Map<String, dynamic> json) {
    return Person(
      name: json['name'] as String? ?? 'Unknown',
      birthYear: (json['birth_year'] as num?)?.toInt(),
      deathYear: (json['death_year'] as num?)?.toInt(),
    );
  }

  @override
  List<Object?> get props => [name, birthYear, deathYear];
}

class BookListResponse extends Equatable {
  const BookListResponse({
    required this.count,
    required this.results,
    this.next,
    this.previous,
  });

  final int count;
  final String? next;
  final String? previous;
  final List<Book> results;

  factory BookListResponse.fromJson(Map<String, dynamic> json) {
    return BookListResponse(
      count: (json['count'] as num?)?.toInt() ?? 0,
      next: json['next'] as String?,
      previous: json['previous'] as String?,
      results: (json['results'] as List<dynamic>? ?? [])
          .map((e) => Book.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  List<Object?> get props => [count, next, previous, results];
}
