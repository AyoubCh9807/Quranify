import 'package:flutter/material.dart';
import 'surah_screen_guess.dart';
import 'package:quran_game/models/surah.dart';
import "surah_screen_finish.dart";

class SurahSelectionScreen extends StatefulWidget {
  final String mode;
  const SurahSelectionScreen({super.key, required this.mode});

  @override
  State<SurahSelectionScreen> createState() => _SurahSelectionScreenState();
}

class _SurahSelectionScreenState extends State<SurahSelectionScreen> {
  List<Surah> surahs = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  void loadData() async {
    final loadedSurahs = await Surah.fetchSurahs();
    if (!mounted) return;
    setState(() {
      surahs = loadedSurahs;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.mode == "guess" ? "Guess the Verse" : "Finish the Surah",
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),
              child: Column(
                children: [
                  const Text(
                    "Select a Surah",
                    style: TextStyle(
                      fontFamily: "Lexend",
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFFD54F),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Choose a chapter to start your challenge",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: surahs.isEmpty
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth > 900) {
                          return _buildGrid(context, 4);
                        } else if (constraints.maxWidth > 600) {
                          return _buildGrid(context, 2);
                        } else {
                          return _buildList(context);
                        }
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: surahs.length,
      itemBuilder: (context, index) {
        return _buildSurahCard(context, surahs[index], index);
      },
    );
  }

  Widget _buildGrid(BuildContext context, int crossAxisCount) {
    return GridView.builder(
      padding: const EdgeInsets.all(24),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 2.5,
      ),
      itemCount: surahs.length,
      itemBuilder: (context, index) {
        return _buildSurahCard(context, surahs[index], index);
      },
    );
  }

  Widget _buildSurahCard(BuildContext context, Surah surah, int index) {
    surah.surahNo = index + 1;
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              "${surah.surahNo}",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),
          ),
        ),
        title: Text(
          surah.surahNameArabic,
          style: const TextStyle(
            fontFamily: "QuranFont",
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          "Surah ${surah.surahNameArabic}", // Assuming surahNameArabic or another field holds English if preferred, but keeping Arabic as per original logic mostly.
          style: const TextStyle(fontSize: 14),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => widget.mode == "guess"
                  ? SurahScreenGuess(surah: surah)
                  : SurahScreenFinish(surah: surah),
            ),
          );
        },
      ),
    );
  }
}
