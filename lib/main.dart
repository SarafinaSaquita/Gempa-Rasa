import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'controllers.dart';
import 'data.dart';
import 'pages.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init(); // penyimpanan lokal untuk device_id
  runApp(const GempaRasaApp());
}

class GempaRasaApp extends StatelessWidget {
  const GempaRasaApp({super.key});

  @override
  Widget build(BuildContext context) {
    // GetMaterialApp = MaterialApp versi GetX (mendukung route bernama & snackbar/dialog tanpa context).
    return GetMaterialApp(
      title: 'GempaRasa',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      initialBinding: InitialBinding(), // daftar controller
      initialRoute: Routes.splash,
      getPages: [
        GetPage(
          name: Routes.splash,
          page: () => const SplashPage(),
          binding: BindingsBuilder(() {
            Get.put(SplashController());
          }),
          transition: Transition.fadeIn,
        ),
        GetPage(name: Routes.main, page: () => const MainPage()),
        GetPage(name: Routes.detail, page: () => const DetailGempaPage()),
        GetPage(name: Routes.form, page: () => const FormLaporanPage()),
      ],
    );
  }
}

/// Mendaftarkan controller sekali di awal; halaman lain tinggal Get.find().
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(NavController(), permanent: true);
    Get.put(GempaController(), permanent: true);
    Get.put(LaporanController(), permanent: true);
  }
}

class AppTheme {
  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.bg,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.orange,
          surface: AppColors.card,
          error: AppColors.red,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.bg,
          elevation: 0,
          scrolledUnderElevation: 0,
          titleTextStyle: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Color(0xFF181818),
          selectedItemColor: AppColors.orange,
          unselectedItemColor: AppColors.muted,
          type: BottomNavigationBarType.fixed,
          selectedLabelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          unselectedLabelStyle: TextStyle(fontSize: 11),
        ),
      );
}