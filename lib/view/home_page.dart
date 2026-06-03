import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../viewmodel/shalat_view_model.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    // Load default schedule (Cianjur, Jan 2025 as in test API)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<ShalatViewModel>();
      if (vm.schedules.isEmpty) {
        vm.fetchMonthlySchedule(cityId: 1206, year: 2025, month: 1);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final shalatVm = context.watch<ShalatViewModel>();
    final today = DateTime.now();
    final dateStr = DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(today);

    // Get today's schedule if available
    final todaySchedule = shalatVm.getTodaySchedule(today.day) ?? 
        (shalatVm.schedules.isNotEmpty ? shalatVm.schedules.first : null);

    return Scaffold(
      body: Container(
        color: const Color(0xFFF4F6F8),
        child: CustomScrollView(
          slivers: [
            // Custom Header with Mosque background design using container decoration
            SliverAppBar(
              expandedHeight: 240.0,
              floating: false,
              pinned: true,
              backgroundColor: const Color(0xFF004D40),
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Gradient Background
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF003D33),
                            Color(0xFF00695C),
                          ],
                        ),
                      ),
                    ),
                    // Decorative patterns (mosque icon watermark)
                    Positioned(
                      right: -30,
                      bottom: -20,
                      child: Icon(
                        Icons.mosque,
                        size: 220,
                        color: Colors.white.withValues(alpha: 0.06),
                      ),
                    ),
                    // Header Content
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              'Assalamualaikum,',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Teman Muslim',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 12),
                            // Quick Prayer Schedule Info Card
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.15),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.location_on,
                                    color: Color(0xFFD4AF37), // Gold
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          shalatVm.selectedCityName,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                        Text(
                                          dateStr,
                                          style: TextStyle(
                                            color: Colors.white.withValues(alpha: 0.7),
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (todaySchedule != null) ...[
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFD4AF37),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Column(
                                        children: [
                                          const Text(
                                            'Dzuhur',
                                            style: TextStyle(
                                              color: Color(0xFF003D33),
                                              fontWeight: FontWeight.bold,
                                              fontSize: 10,
                                            ),
                                          ),
                                          Text(
                                            todaySchedule.dzuhur,
                                            style: const TextStyle(
                                              color: Color(0xFF003D33),
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  ]
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Content List
            SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 24),
                // Section Title: Menu Utama
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'MENU UTAMA',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                      color: Colors.grey,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Grid Menu Items
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 1.25,
                    children: [
                      _menuCard(
                        context,
                        title: 'Jadwal Shalat',
                        subtitle: 'Waktu shalat bulanan',
                        icon: Icons.access_time_filled,
                        color: const Color(0xFF004D40), // Emerald Green
                        accentColor: const Color(0xFF00796B),
                        route: '/shalat',
                      ),
                      _menuCard(
                        context,
                        title: 'Al-Quran',
                        subtitle: '114 Surat & Audio',
                        icon: Icons.menu_book_rounded,
                        color: const Color(0xFF006064), // Teal
                        accentColor: const Color(0xFF00838F),
                        route: '/quran',
                      ),
                      _menuCard(
                        context,
                        title: 'Doa Harian',
                        subtitle: 'Kumpulan doa sahih',
                        icon: Icons.volunteer_activism,
                        color: const Color(0xFF0D47A1), // Deep Blue
                        accentColor: const Color(0xFF1565C0),
                        route: '/doa',
                      ),
                      _menuCard(
                        context,
                        title: 'Arah Kiblat',
                        subtitle: 'Temukan Kakbah',
                        icon: Icons.explore_rounded,
                        color: const Color(0xFFB58D14), // Dark Gold
                        accentColor: const Color(0xFFD4AF37),
                        route: '/kiblat',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Other Actions (Tentang Aplikasi)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                    color: Colors.white,
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFFE0F2F1),
                        child: Icon(Icons.info_outline, color: Color(0xFF004D40)),
                      ),
                      title: const Text(
                        'Tentang Aplikasi',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2C3E50),
                        ),
                      ),
                      subtitle: const Text('Informasi detail pengembang'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                      onTap: () {
                        Navigator.of(context).pushNamed('/about');
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Daily Verse Card (Quran Verse Quote)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF1E3A34),
                          Color(0xFF0F1E1A),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.format_quote, color: Color(0xFFD4AF37), size: 28),
                            const SizedBox(width: 8),
                            Text(
                              'AYAT HARI INI',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.6),
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'فَاِنَّ مَعَ الْعُسْرِ يُسْرًاۙ',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'serif',
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          '"Maka sesungguhnya beserta kesulitan ada kemudahan."',
                          style: TextStyle(
                            color: Color(0xFFD4AF37),
                            fontSize: 14,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'QS. Al-Insyirah: 5',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.5),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Color accentColor,
    required String route,
  }) {
    return InkWell(
      onTap: () {
        Navigator.of(context).pushNamed(route);
      },
      borderRadius: BorderRadius.circular(20),
      child: Ink(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.25),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color, accentColor],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(
              icon,
              size: 32,
              color: const Color(0xFFD4AF37), // Gold accent
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 10,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
