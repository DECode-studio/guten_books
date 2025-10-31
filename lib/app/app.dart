import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';

import '../feature/shared/liked_bloc.dart';
import 'router.dart';

class GutenBooksApp extends StatelessWidget {
  const GutenBooksApp({super.key});

  static Future<void> configureHydrated() async {
    final dir = await getApplicationDocumentsDirectory();
    HydratedBloc.storage = await HydratedStorage.build(
      storageDirectory: HydratedStorageDirectory(dir.path),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => LikedBloc()),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.system,
        theme: ThemeData(
          textTheme: GoogleFonts.nunitoTextTheme(),
          useMaterial3: true,
          colorSchemeSeed: const Color(0xFF6750A4),
          scaffoldBackgroundColor: const Color(0xFFF5F5FA),
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
          ),
        ),
        darkTheme: ThemeData(
          textTheme: GoogleFonts.nunitoTextTheme(ThemeData.dark().textTheme),
          useMaterial3: true,
          colorSchemeSeed: const Color(0xFF8E99F3),
          brightness: Brightness.dark,
        ),
        routerConfig: router,
      ),
    );
  }
}
