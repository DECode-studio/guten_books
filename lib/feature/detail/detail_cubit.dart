import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/book.dart';
import '../../data/repository/book_repository.dart';

part 'detail_state.dart';

class DetailCubit extends Cubit<DetailState> {
  DetailCubit(this._repository, {Book? seed})
      : super(seed == null
            ? const DetailState.initial()
            : DetailState(
                status: DetailStatus.loading,
                book: seed,
              ));

  final BookRepository _repository;

  Future<void> fetch(int id) async {
    if (isClosed) return;
    emit(state.copyWith(
      status: DetailStatus.loading,
      resetMessage: true,
    ));

    try {
      final book = await _repository.detail(id);
      if (isClosed) return;
      emit(state.copyWith(
        status: DetailStatus.success,
        book: book,
      ));
    } catch (err) {
      if (isClosed) return;
      emit(state.copyWith(
        status: DetailStatus.failure,
        message: '$err',
      ));
    }
  }
}
