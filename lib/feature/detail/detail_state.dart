part of 'detail_cubit.dart';

enum DetailStatus { initial, loading, success, failure }

class DetailState extends Equatable {
  const DetailState({
    required this.status,
    this.book,
    this.message,
  });

  const DetailState.initial()
      : this(
          status: DetailStatus.initial,
          book: null,
          message: null,
        );

  final DetailStatus status;
  final Book? book;
  final String? message;

  bool get isLoading => status == DetailStatus.loading;
  bool get isFailure => status == DetailStatus.failure;

  DetailState copyWith({
    DetailStatus? status,
    Book? book,
    String? message,
    bool resetMessage = false,
  }) {
    return DetailState(
      status: status ?? this.status,
      book: book ?? this.book,
      message: resetMessage ? null : (message ?? this.message),
    );
  }

  @override
  List<Object?> get props => [status, book, message];
}
