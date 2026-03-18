import "dart:async";
import "dart:math";

import "package:flame/extensions.dart";
import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:quran_game/models/surah.dart";

class SurahScreenFinish extends StatefulWidget {
  final Surah surah;

  const SurahScreenFinish({super.key, required this.surah});

  @override
  State<SurahScreenFinish> createState() => _SurahScreenFinishState();
}

class _SurahScreenFinishState extends State<SurahScreenFinish> {
  List<String> verses = [];
  final answerController = TextEditingController();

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
    answerController.dispose();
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
      while (oldIndex == currentIndex || currentIndex == 0) {
        currentIndex = random.nextInt(verses.length - 1);
      }
    });
  }

  void checkAnswer(String selected) {
    String correct = verses[currentIndex];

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
    timeLeft = 30;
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

  void handleAnswer() {
    final String answer = answerController.text;
    checkAnswer(answer);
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
                          _buildAnswerSection(),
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
              child: Text(
                "COMPLETE THE MISSING PART",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  letterSpacing: 1.2,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              "${currentIndex > 0 ? verses[currentIndex - 1] : ''} ... ${currentIndex < verses.length - 1 ? verses[currentIndex + 1] : ''}",
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: "QuranFont",
                fontSize: 28,
                color: Color(0xFFFFD54F),
                height: 1.8,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnswerSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          "Type the missing ayah:",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white70,
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: answerController,
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          style: const TextStyle(
            fontFamily: "QuranFont",
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          decoration: InputDecoration(
            hintText: "ٱلْحَمْدُ لِلَّهِ رَبِّ ٱلْعَـٰلَمِينَ",
            hintStyle: TextStyle(color: Colors.white24, fontSize: 18),
            filled: true,
            fillColor: Theme.of(context).colorScheme.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.red.shade900),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.white10),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFFFFC107), width: 2),
            ),
          ),
        ),
        const SizedBox(height: 24),
        ElevatedButton.icon(
          onPressed: handleAnswer,
          icon: const Icon(Icons.check_circle_rounded),
          label: const Text("Verify Ayah"),
        ),
      ],
    );
  }
}
