import 'package:dio/dio.dart';
import '../models/book.dart';

class GutendexApi {
  final Dio _dio;
  GutendexApi(this._dio);

  Future<BookListResponse> getBooks({
    int page = 1,
    String? search,
    String languages = 'en',
  }) async {
    final res = await _dio.get(
      'https://gutendex.com/books/',
      queryParameters: {
        'page': page,
        if (search != null && search.trim().isNotEmpty) 'search': search,
        'languages': languages,
      },
    ).timeout(const Duration(minutes: 10));

    return BookListResponse.fromJson(res.data as Map<String, dynamic>);
  }

  Future<Book> getBookDetail(int id) async {
    final res = await _dio
        .get('https://gutendex.com/books/$id')
        .timeout(const Duration(minutes: 10));

    return Book.fromJson(res.data as Map<String, dynamic>);
  }
}
