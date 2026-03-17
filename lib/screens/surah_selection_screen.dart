import "package:flutter/material.dart";
import "dart:math";

import "../models/surah.dart";
import "surah_screen.dart";

Surah getRandomSurah(List<Surah> surahs) {
  Random random = Random();
  int index = random.nextInt(surahs.length);
  return surahs[index];
}

class SurahSelectionScreen extends StatefulWidget {
  const SurahSelectionScreen({super.key});

  @override
  State<SurahSelectionScreen> createState() => _SurahSelectionScreenState();
}

class _SurahSelectionScreenState extends State<SurahSelectionScreen> {
  List<Surah> surahs = [];
  List<dynamic> currentChapter = [];

  void loadData() async {
    final loadedSurahs = await Surah.fetchSurahs();
    setState(() {
      surahs = loadedSurahs;
    });
    await Surah.fetchChapter(surahs[1]);
  }

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: ListView.builder(
          itemCount: surahs.length,
          itemBuilder: (context, index) {
            Surah surah = surahs[index];
            String name = surah.surahNameArabic;
            surah.surahNo = index + 1;
            return ListTile(
              title: Text("This is surah $name"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SurahScreen(surah: surah)
                  )
                );
             },
            );
          },
        ),
      ),
    );
  }
}

