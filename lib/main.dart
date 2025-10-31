import 'package:flutter/widgets.dart';
import 'app/app.dart';
import 'app/di.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupLocator();
  await GutenBooksApp.configureHydrated();
  runApp(const GutenBooksApp());
}
