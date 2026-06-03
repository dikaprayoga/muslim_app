import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodel/surat_view_model.dart';
import '../model/surat_model.dart';

class SuratDetailPage extends StatelessWidget {
  const SuratDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SuratViewModel>();
    final surat = vm.currentSuratDetail;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: Text(
          surat != null ? '${surat.nomor}. ${surat.namaLatin}' : 'Detail Surat',
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF004D40),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (surat != null && surat.audioFull.containsKey('05')) ...[
            IconButton(
              tooltip: vm.isFullAudioPlaying ? 'Jeda Audio Surat' : 'Putar Audio Surat',
              icon: Icon(
                vm.isFullAudioPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
                color: const Color(0xFFD4AF37), // Gold
                size: 28,
              ),
              onPressed: () {
                vm.toggleFullSurahAudio(surat.audioFull['05'].toString());
              },
            ),
          ]
        ],
      ),
      body: Builder(
        builder: (_) {
          if (vm.isLoadingDetail) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text('Mengunduh ayat-ayat...', style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          if (vm.errorDetail != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.wifi_off, size: 64, color: Colors.grey),
                    const SizedBox(height: 12),
                    Text(
                      'Gagal memuat detail surat:\n${vm.errorDetail}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF004D40),
                      ),
                      onPressed: () {
                        // We would retry if we had the ID. Just go back or retry fetching.
                        Navigator.pop(context);
                      },
                      child: const Text('Kembali'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (surat == null) {
            return const Center(child: Text('Data surat kosong'));
          }

          return Column(
            children: [
              // Scrollable Verses List
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: surat.ayat.length + 1, // +1 for Header card
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      // Top Card Header
                      return _buildSurahHeaderCard(context, surat, vm);
                    }

                    final ayatIndex = index - 1;
                    final ayat = surat.ayat[ayatIndex];

                    return _buildVerseCard(context, ayat, vm);
                  },
                ),
              ),

              // Persistent Bottom Audio Player Overlay (Shows when audio is playing)
              if (vm.currentAudioUrl != null) ...[
                _buildAudioPlayerOverlay(context, vm, surat)
              ]
            ],
          );
        },
      ),
    );
  }

  Widget _buildSurahHeaderCard(BuildContext context, SuratDetailModel surat, SuratViewModel vm) {
    // Check if we should display Bismillah (not Al-Fatihah 1, nor At-Taubah 9)
    final showBismillah = surat.nomor != 1 && surat.nomor != 9;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF004D40),
              Color(0xFF00695C),
            ],
          ),
        ),
        child: Column(
          children: [
            Text(
              surat.namaLatin,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              surat.arti,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 14,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 12),
            const Divider(color: Colors.white24, height: 1),
            const SizedBox(height: 12),
            Text(
              '${surat.tempatTurun} • ${surat.jumlahAyat} Ayat',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (showBismillah) ...[
              const SizedBox(height: 20),
              const Text(
                'بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيْمِ',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFFD4AF37), // Gold
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'serif',
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildVerseCard(BuildContext context, AyatModel ayat, SuratViewModel vm) {
    final isPlaying = vm.playingVerseNomor == ayat.nomorAyat;

    return Card(
      elevation: 0,
      color: isPlaying ? const Color(0xFFE0F2F1) : Colors.white,
      margin: const EdgeInsets.only(top: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: isPlaying 
            ? const BorderSide(color: Color(0xFF80CBC4), width: 1.5)
            : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Verse Header Controls
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Verse Index Badge
                Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF4F6F8),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      ayat.nomorAyat.toString(),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF004D40),
                      ),
                    ),
                  ),
                ),
                // Audio / Actions
                Row(
                  children: [
                    if (ayat.audio.containsKey('05')) ...[
                      IconButton(
                        icon: Icon(
                          isPlaying ? Icons.pause_circle_outline : Icons.play_circle_outline,
                          color: const Color(0xFF00796B),
                        ),
                        onPressed: () {
                          vm.toggleVerseAudio(ayat.nomorAyat, ayat.audio['05'].toString());
                        },
                      ),
                    ]
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Arabic Text
            Text(
              ayat.teksArab,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                height: 1.6,
                color: Color(0xFF2C3E50),
                fontFamily: 'serif',
              ),
            ),
            const SizedBox(height: 12),
            // Latin Transliteration
            Text(
              ayat.teksLatin,
              style: TextStyle(
                fontSize: 13,
                fontStyle: FontStyle.italic,
                color: const Color(0xFF00796B).withValues(alpha: 0.9),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 8),
            // Indonesian Translation
            Text(
              ayat.teksIndonesia,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF555555),
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAudioPlayerOverlay(BuildContext context, SuratViewModel vm, SuratDetailModel surat) {
    final title = vm.isFullAudioPlaying
        ? 'Memutar Full Surat - Misyari Rasyid'
        : 'Memutar Ayat ${vm.playingVerseNomor}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF004D40),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, -2),
          )
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            const CircleAvatar(
              backgroundColor: Color(0xFFD4AF37),
              child: Icon(Icons.music_note, color: Color(0xFF004D40)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    surat.namaLatin,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            // Stop button
            IconButton(
              icon: const Icon(Icons.stop, color: Colors.white),
              onPressed: () {
                vm.stopAudio();
              },
            ),
          ],
        ),
      ),
    );
  }
}
