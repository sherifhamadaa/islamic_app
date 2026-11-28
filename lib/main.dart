import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'islami/halqa/halqa_screens.dart';
import 'islami/islami_app.dart';
import 'islami/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([
    ThemeController.load(),
    HalqaBackend.init(DefaultFirebaseOptions.android),
  ]);
  runApp(const IslamiApp());
}
