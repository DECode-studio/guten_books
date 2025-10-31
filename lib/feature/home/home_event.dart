part of 'home_bloc.dart';

sealed class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

class HomeStarted extends HomeEvent {
  const HomeStarted();
}

class SearchQueryChanged extends HomeEvent {
  const SearchQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

class LoadFirstPage extends HomeEvent {
  const LoadFirstPage();
}

class LoadMore extends HomeEvent {
  const LoadMore();
}

class RefreshList extends HomeEvent {
  const RefreshList();
}
