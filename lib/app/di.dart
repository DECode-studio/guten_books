import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import '../data/remote/gutendex_api.dart';
import '../data/repository/book_repository.dart';

final sl = GetIt.instance;

Future<void> setupLocator() async {
  sl.registerLazySingleton<Dio>(() {
    final dio = Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
    ));
    return dio;
  });
  sl.registerLazySingleton(() => GutendexApi(sl()));
  sl.registerLazySingleton(() => BookRepository(sl()));
}
