import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/book.dart';
import '../../data/repository/book_repository.dart';

part 'liked_state.dart';

class LikedBooksCubit extends Cubit<LikedBooksState> {
  LikedBooksCubit(this._repository) : super(const LikedBooksState.initial());

  final BookRepository _repository;
  final Map<int, Book> _cache = {};

  Future<void> load(List<int> ids) async {
    if (ids.isEmpty) {
      emit(state.copyWith(
        status: LikedBooksStatus.success,
        books: const [],
        resetMessage: true,
      ));
      return;
    }

    emit(state.copyWith(
      status: LikedBooksStatus.loading,
      resetMessage: true,
    ));

    try {
      final books = <Book>[];
      for (final id in ids) {
        if (_cache.containsKey(id)) {
          books.add(_cache[id]!);
          continue;
        }
        final book = await _repository.detail(id);
        _cache[id] = book;
        books.add(book);
      }
      emit(state.copyWith(
        status: LikedBooksStatus.success,
        books: books,
      ));
    } catch (err) {
      emit(state.copyWith(
        status: LikedBooksStatus.failure,
        message: '$err',
      ));
    }
  }
}
