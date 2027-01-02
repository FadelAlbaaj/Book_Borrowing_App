import 'package:book_borrowing_app/app.dart';
import 'package:book_borrowing_app/core/providers/shared_prefs_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// // بعد flutterfire configure فعّل هذين:
import 'package:firebase_core/firebase_core.dart';
import 'package:book_borrowing_app/firebase_options.dart';

// // معالج الرسائل في الخلفية — يجب أن يكون دالة عليا
// @pragma('vm:entry-point')
// Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
//   await Firebase.initializeApp(
//     options: DefaultFirebaseOptions.currentPlatform,
//   );
//   // لا تتنقل هنا — خزّن deep link فقط
// }
import 'package:book_borrowing_app/core/services/fcm_service.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

await FcmService.listenForMessages();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => const BookBorrowingApp();
}
