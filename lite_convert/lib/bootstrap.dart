import 'package:shared_preferences/shared_preferences.dart';

/// App bootstrap hooks.
Future<void> bootstrap() async {
  await SharedPreferences.getInstance();
}