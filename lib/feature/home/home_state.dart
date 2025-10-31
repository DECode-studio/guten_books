part of 'home_bloc.dart';

enum HomeStatus { initial, loading, success, loadingMore, failure }

class HomeState extends Equatable {
  const HomeState({
    required this.status,
    required this.items,
    required this.page,
    required this.hasMore,
    required this.query,
    this.message,
  });

  const HomeState.initial()
      : this(
          status: HomeStatus.initial,
          items: const [],
          page: 1,
          hasMore: true,
          query: '',
          message: null,
        );

  final HomeStatus status;
  final List<Book> items;
  final int page;
  final bool hasMore;
  final String query;
  final String? message;

  bool get isLoading => status == HomeStatus.loading;
  bool get isLoadingMore => status == HomeStatus.loadingMore;
  bool get isFailure => status == HomeStatus.failure;

  HomeState copyWith({
    HomeStatus? status,
    List<Book>? items,
    int? page,
    bool? hasMore,
    String? query,
    String? message,
    bool resetMessage = false,
  }) {
    return HomeState(
      status: status ?? this.status,
      items: items ?? this.items,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      query: query ?? this.query,
      message: resetMessage ? null : (message ?? this.message),
    );
  }

  @override
  List<Object?> get props => [status, items, page, hasMore, query, message];
}
