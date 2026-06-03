import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodel/shalat_view_model.dart';

class ShalatDetailPage extends StatelessWidget {
  const ShalatDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ShalatViewModel>();
    final schedule = vm.selectedDaySchedule;

    if (schedule == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Jadwal')),
        body: const Center(child: Text('Data jadwal tidak ditemukan')),
      );
    }

    // List of times to map
    final prayerTimes = [
      _PrayerTimeItem('Imsak', schedule.imsak, Icons.alarm, const Color(0xFF5C6BC0)),
      _PrayerTimeItem('Subuh', schedule.subuh, Icons.wb_twilight_rounded, const Color(0xFF3F51B5)),
      _PrayerTimeItem('Terbit', schedule.terbit, Icons.wb_sunny_outlined, const Color(0xFF00ACC1)),
      _PrayerTimeItem('Dhuha', schedule.dhuha, Icons.wb_sunny, const Color(0xFFFFA000)),
      _PrayerTimeItem('Dzuhur', schedule.dzuhur, Icons.sunny, const Color(0xFFF57C00)),
      _PrayerTimeItem('Ashar', schedule.ashar, Icons.wb_cloudy_rounded, const Color(0xFF795548)),
      _PrayerTimeItem('Maghrib', schedule.maghrib, Icons.nights_stay_outlined, const Color(0xFFE64A19)),
      _PrayerTimeItem('Isya', schedule.isya, Icons.nights_stay, const Color(0xFF37474F)),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text(
          'Detail Jadwal Shalat',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF004D40),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Top Date Header Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF004D40),
                    Color(0xFF00796B),
                  ],
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.calendar_month,
                    color: Color(0xFFD4AF37),
                    size: 40,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    schedule.tanggal,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.location_on, color: Color(0xFFD4AF37), size: 14),
                      const SizedBox(width: 4),
                      Text(
                        '${vm.selectedCityName}, ${vm.selectedDaerahName}',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Grid of prayer times
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: prayerTimes.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 1.4,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemBuilder: (context, index) {
                  final item = prayerTimes[index];
                  return Card(
                    elevation: 0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                item.name,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2C3E50),
                                ),
                              ),
                              CircleAvatar(
                                radius: 16,
                                backgroundColor: item.color.withValues(alpha: 0.1),
                                child: Icon(item.icon, size: 16, color: item.color),
                              ),
                            ],
                          ),
                          Text(
                            item.time.isEmpty ? '-' : item.time,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: item.color,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _PrayerTimeItem {
  final String name;
  final String time;
  final IconData icon;
  final Color color;

  _PrayerTimeItem(this.name, this.time, this.icon, this.color);
}
