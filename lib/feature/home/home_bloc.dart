import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:stream_transform/stream_transform.dart';

import '../../../data/models/book.dart';
import '../../../data/repository/book_repository.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc(this._repo) : super(const HomeState.initial()) {
    on<HomeStarted>(_onStarted);
    on<SearchQueryChanged>(_onQueryChanged, transformer: _debounce());
    on<LoadFirstPage>(_onLoadFirst);
    on<LoadMore>(_onLoadMore);
    on<RefreshList>(_onRefresh);
  }

  final BookRepository _repo;

  EventTransformer<E> _debounce<E>(
      {Duration d = const Duration(milliseconds: 400)}) {
    return (events, mapper) => events.debounce(d).asyncExpand(mapper);
  }

  Future<void> _onStarted(HomeStarted event, Emitter<HomeState> emit) async {
    add(const LoadFirstPage());
  }

  Future<void> _onQueryChanged(
      SearchQueryChanged event, Emitter<HomeState> emit) async {
    if (event.query == state.query && state.items.isNotEmpty) return;
    emit(state.copyWith(
      query: event.query,
      status: HomeStatus.loading,
      items: const [],
      page: 1,
      hasMore: true,
      resetMessage: true,
    ));
    add(const LoadFirstPage());
  }

  Future<void> _onLoadFirst(
      LoadFirstPage event, Emitter<HomeState> emit) async {
    emit(state.copyWith(
      status: HomeStatus.loading,
      resetMessage: true,
    ));
    try {
      final response = await _repo.fetch(
        page: 1,
        query: state.query.isEmpty ? null : state.query,
      );
      emit(state.copyWith(
        items: response.items,
        page: response.nextPage,
        hasMore: response.hasMore,
        status: HomeStatus.success,
        resetMessage: true,
      ));
    } catch (err) {
      emit(state.copyWith(
        status: HomeStatus.failure,
        message: '$err',
      ));
    }
  }

  Future<void> _onLoadMore(LoadMore event, Emitter<HomeState> emit) async {
    if (!state.hasMore || state.status == HomeStatus.loadingMore) return;
    emit(state.copyWith(status: HomeStatus.loadingMore));
    try {
      final response = await _repo.fetch(
        page: state.page,
        query: state.query.isEmpty ? null : state.query,
      );
      emit(state.copyWith(
        items: [...state.items, ...response.items],
        page: response.nextPage,
        hasMore: response.hasMore,
        status: HomeStatus.success,
        resetMessage: true,
      ));
    } catch (err) {
      emit(state.copyWith(
        status: HomeStatus.failure,
        message: '$err',
      ));
    }
  }

  Future<void> _onRefresh(RefreshList event, Emitter<HomeState> emit) async {
    add(const LoadFirstPage());
  }
}
