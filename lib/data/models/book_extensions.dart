import 'package:collection/collection.dart';

import 'book.dart';

extension BookPresentationX on Book {
  String get authorLine {
    if (authors.isEmpty) return 'Unknown author';
    return authors.map((a) => a.name).join(', ');
  }

  String? get coverImage {
    final key = formats.keys.firstWhereOrNull((k) => k.contains('image/jpeg'));
    return key == null ? null : formats[key];
  }
}
