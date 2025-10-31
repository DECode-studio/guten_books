import 'package:go_router/go_router.dart';
import '../data/models/book.dart';
import '../feature/detail/detail_page.dart';
import '../feature/home/home_page.dart';
import '../feature/liked/liked_page.dart';

final router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (_, __) => const HomePage(),
      routes: [
        GoRoute(
          path: 'detail/:id',
          builder: (_, st) {
            final id = int.parse(st.pathParameters['id']!);
            final extra = st.extra;
            return DetailPage(
              id: id,
              initialBook: extra is Book ? extra : null,
            );
          },
        ),
        GoRoute(
          path: 'liked',
          builder: (_, __) => const LikedPage(),
        ),
      ],
    ),
  ],
);
