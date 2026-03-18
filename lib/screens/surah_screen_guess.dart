import "dart:async";
import "dart:math";

import "package:flame/extensions.dart";
import "package:flutter/material.dart";
import "package:quran_game/models/surah.dart";

class SurahScreenGuess extends StatefulWidget {
  final Surah surah;

  const SurahScreenGuess({super.key, required this.surah});

  @override
  State<SurahScreenGuess> createState() => _SurahScreenGuessState();
}

class _SurahScreenGuessState extends State<SurahScreenGuess> {
  List<String> verses = [];
  List<String> options = [];

  int currentIndex = 0;
  int timeLeft = 10;

  Timer? timer;

  int points = 0;
  int correctAnswers = 0;
  int wrongAnswers = 0;

  @override
  void initState() {
    super.initState();
    loadVerses();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void loadVerses() async {
    final data = await Surah.fetchChapter(widget.surah);

    setState(() {
      verses = data;
    });

    generateQuestion();
    startTimer();
  }

  void generateQuestion() {
    final random = Random();
    int oldIndex = currentIndex;
    setState(() {
      currentIndex = random.nextInt(verses.length - 1);
      while (oldIndex == currentIndex) {
        currentIndex = random.nextInt(verses.length - 1);
      }
      String correct = verses[currentIndex + 1];

      Set<String> opts = {correct};

      while (opts.length < 4) {
        int randomIndex = random.nextInt(verses.length);
        opts.add(verses[randomIndex]);
      }

      options = opts.toList();
      options.shuffle();
    });
  }

  void checkAnswer(String selected) {
    String correct = verses[currentIndex + 1];

    if (selected == correct) {
      setState(() {
        points++;
        correctAnswers++;
      });
    } else {
      points -= points > 0 ? 1 : 0;
      wrongAnswers++;
    }

    generateQuestion();
    startTimer();
  }

  void startTimer() {
    timeLeft = 10;
    timer?.cancel();

    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() {
        timeLeft--;

        if (timeLeft == 0) {
          t.cancel();
          setState(() {
            wrongAnswers++;
            points -= points > 0 ? 1 : 0;
          });
          generateQuestion();
          startTimer();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.surah.surahNameArabic,
          style: const TextStyle(fontFamily: "QuranFont", fontSize: 28),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: verses.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Container(
              width: double.infinity,
              height: double.infinity,
              color: Theme.of(context).scaffoldBackgroundColor,
              child: SafeArea(
                child: Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 800),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildStatsBar(),
                          const SizedBox(height: 32),
                          _buildQuestionCard(),
                          const SizedBox(height: 32),
                          Text(
                            "Select the correct continuation:",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.6),
                            ),
                          ),
                          const SizedBox(height: 16),
                          ...options.map((option) => _buildOptionButton(option)),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildStatsBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(Icons.timer_outlined, "$timeLeft", Theme.of(context).colorScheme.secondary),
          _buildStatItem(Icons.stars_rounded, "$points", Theme.of(context).colorScheme.secondary),
          _buildStatItem(Icons.check_circle_outline, "$correctAnswers", Colors.greenAccent),
          _buildStatItem(Icons.highlight_off, "$wrongAnswers", Theme.of(context).colorScheme.primary),
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String value, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionCard() {
    return Card(
      elevation: 8,
      shadowColor: Colors.black.withOpacity(0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            colors: [Colors.red.shade900, Colors.red.shade800],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                "COMPLETE THE AYAH",
                style: TextStyle(
                  color: Colors.white70,
                  letterSpacing: 1.2,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              verses[currentIndex],
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: "QuranFont",
                fontSize: 32,
                color: Color(0xFFFFD54F),
                height: 1.8,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionButton(String option) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ElevatedButton(
        onPressed: () => checkAnswer(option),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 24),
          backgroundColor: Theme.of(context).colorScheme.surface,
          foregroundColor: Colors.white,
          elevation: 2,
          side: BorderSide(color: Colors.white10, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Text(
          option,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: "QuranFont",
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
