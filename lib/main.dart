import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'islami/halqa/halqa_screens.dart';
import 'islami/islami_app.dart';
import 'islami/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ThemeController.load(); // الثيم فقط قبل أول شاشة (سريع)
  HalqaBackend.init(DefaultFirebaseOptions.android); // Firebase في الخلفية بدون انتظار
  runApp(const IslamiApp()); // نرسم أول شاشة فورًا
}
