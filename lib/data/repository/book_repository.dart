import 'package:collection/collection.dart';
import '../models/book.dart';
import '../remote/gutendex_api.dart';

class BookRepository {
  BookRepository(this._api);
  final GutendexApi _api;

  Future<({List<Book> items, bool hasMore, int nextPage})> fetch({
    required int page,
    String? query,
  }) async {
    final res = await _api.getBooks(page: page, search: query);
    final nextUri = res.next == null ? null : Uri.tryParse(res.next!);
    final nextPage = int.tryParse(nextUri?.queryParameters['page'] ?? '');
    return (
      items: res.results,
      hasMore: nextPage != null,
      nextPage: nextPage ?? page + 1,
    );
  }

  Future<Book> detail(int id) => _api.getBookDetail(id);

  String? coverOf(Book b) {
    final key =
        b.formats.keys.firstWhereOrNull((k) => k.contains('image/jpeg'));
    return key == null ? null : b.formats[key];
  }
}
