import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

class LikedBloc extends HydratedBloc<LikedEvent, LikedState> {
  LikedBloc() : super(const LikedState({})) {
    on<ToggleLike>((e, emit) {
      final s = Map<int, String>.from(state.map);
      if (s.containsKey(e.id)) {
        s.remove(e.id);
      } else {
        s[e.id] = e.title ?? '';
      }
      emit(LikedState(s));
    });
  }

  bool isLiked(int id) => state.map.containsKey(id);
  List<int> ids() => state.map.keys.toList();

  @override
  LikedState? fromJson(Map<String, dynamic> json) {
    final raw = json['map'];
    if (raw is Map) {
      final parsed = <int, String>{};
      raw.forEach((key, value) {
        final k = int.tryParse('$key');
        if (k != null) parsed[k] = (value ?? '') as String;
      });
      return LikedState(parsed);
    }
    return const LikedState({});
  }

  @override
  Map<String, dynamic>? toJson(LikedState state) => {
        'map': state.map.map((key, value) => MapEntry(key.toString(), value)),
      };
}

sealed class LikedEvent {}

class ToggleLike extends LikedEvent {
  ToggleLike(this.id, {this.title});
  final int id;
  final String? title;
}

class LikedState extends Equatable {
  final Map<int, String> map;
  const LikedState(this.map);
  @override
  List<Object?> get props => [map];
}
