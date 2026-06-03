import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';

// REPOSITORIES
import 'repository/doa_repository.dart';
import 'repository/shalat_repository.dart';
import 'repository/surat_repository.dart';

// VIEWMODELS
import 'viewmodel/doa_view_model.dart';
import 'viewmodel/shalat_view_model.dart';
import 'viewmodel/surat_view_model.dart';

// VIEWS
import 'view/splash_page.dart';
import 'view/home_page.dart';
import 'view/shalat_page.dart';
import 'view/shalat_detail_page.dart';
import 'view/surat_list_page.dart';
import 'view/surat_detail_page.dart';
import 'view/doa_page.dart';
import 'view/doa_detail_page.dart';
import 'view/about_page.dart';
import 'view/kiblat_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Indonesian date formatting symbols
  await initializeDateFormatting('id_ID', null);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        /// ===== DOA =====
        Provider<DoaRepository>(
          create: (_) => DoaRepository(),
        ),
        ChangeNotifierProvider<DoaViewModel>(
          create: (context) => DoaViewModel(),
        ),

        /// ===== SHALAT =====
        Provider<ShalatRepository>(
          create: (_) => ShalatRepository(),
        ),
        ChangeNotifierProvider<ShalatViewModel>(
          create: (context) => ShalatViewModel(
            context.read<ShalatRepository>(),
          ),
        ),

        /// ===== SURAT (AL-QURAN) =====
        Provider<SuratRepository>(
          create: (_) => SuratRepository(),
        ),
        ChangeNotifierProvider<SuratViewModel>(
          create: (context) => SuratViewModel(
            context.read<SuratRepository>(),
          ),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Nur Muslim Companion',
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: const Color(0xFF004D40), // Emerald Green
        ),

        /// ===== NAMED ROUTES =====
        initialRoute: '/',
        routes: {
          '/': (context) => const SplashPage(),
          '/home': (context) => const HomePage(),
          '/shalat': (context) => const ShalatPage(),
          '/shalat-detail': (context) => const ShalatDetailPage(),
          '/quran': (context) => const SuratListPage(),
          '/quran-detail': (context) => const SuratDetailPage(),
          '/doa': (context) => const DoaPage(),
          '/doa-detail': (context) => const DoaDetailPage(),
          '/about': (context) => const AboutPage(),
          '/kiblat': (context) => const KiblatPage(),
        },
      ),
    );
  }
}
