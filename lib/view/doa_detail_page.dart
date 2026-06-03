import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../model/doa_model.dart';

class DoaDetailPage extends StatelessWidget {
  const DoaDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final DoaModel? doa = ModalRoute.of(context)?.settings.arguments as DoaModel?;

    if (doa == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Doa')),
        body: const Center(child: Text('Data doa tidak ditemukan')),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text(
          'Detail Doa Harian',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF004D40),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Doa Card Header
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                color: const Color(0xFF004D40),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.volunteer_activism,
                        color: Color(0xFFD4AF37), // Gold
                        size: 36,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        doa.doa,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Arabic, Latin, and Indonesian Translation Content Card
              Card(
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Arabic
                      const Text(
                        'Lafadz Doa',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        doa.ayat,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2C3E50),
                          height: 1.8,
                          fontFamily: 'serif',
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Divider(color: Color(0xFFE0E0E0), height: 1),
                      const SizedBox(height: 20),

                      // Latin Transliteration
                      const Text(
                        'Latin',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        doa.latin,
                        style: const TextStyle(
                          fontSize: 15,
                          fontStyle: FontStyle.italic,
                          color: Color(0xFF00796B),
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Divider(color: Color(0xFFE0E0E0), height: 1),
                      const SizedBox(height: 20),

                      // Translation
                      const Text(
                        'Artinya',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        doa.artinya,
                        style: const TextStyle(
                          fontSize: 15,
                          color: Color(0xFF555555),
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Copy Action Button
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF004D40),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () {
                  final messenger = ScaffoldMessenger.of(context);
                  final textToCopy = '${doa.doa}\n\n${doa.ayat}\n\n${doa.latin}\n\nArtinya: ${doa.artinya}';
                  Clipboard.setData(ClipboardData(text: textToCopy)).then((_) {
                    messenger.showSnackBar(
                      const SnackBar(
                        content: Text('Teks doa berhasil disalin ke papan klip!'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  });
                },
                icon: const Icon(Icons.copy, color: Colors.white),
                label: const Text(
                  'Salin Teks Doa',
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
