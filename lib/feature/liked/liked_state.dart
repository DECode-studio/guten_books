part of 'liked_cubit.dart';

enum LikedBooksStatus { initial, loading, success, failure }

class LikedBooksState extends Equatable {
  const LikedBooksState({
    required this.status,
    required this.books,
    this.message,
  });

  const LikedBooksState.initial()
      : this(
          status: LikedBooksStatus.initial,
          books: const [],
        );

  final LikedBooksStatus status;
  final List<Book> books;
  final String? message;

  bool get isLoading => status == LikedBooksStatus.loading;
  bool get isFailure => status == LikedBooksStatus.failure;

  LikedBooksState copyWith({
    LikedBooksStatus? status,
    List<Book>? books,
    String? message,
    bool resetMessage = false,
  }) {
    return LikedBooksState(
      status: status ?? this.status,
      books: books ?? this.books,
      message: resetMessage ? null : (message ?? this.message),
    );
  }

  @override
  List<Object?> get props => [status, books, message];
}
