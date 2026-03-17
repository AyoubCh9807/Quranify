import "dart:async";
import "dart:math";

import "package:flame/extensions.dart";
import "package:flutter/material.dart";
import "package:quran_game/models/surah.dart";

class SurahScreen extends StatefulWidget {
  final Surah surah;

  const SurahScreen({super.key, required this.surah});

  @override
  State<SurahScreen> createState() => _SurahScreenState();
}

class _SurahScreenState extends State<SurahScreen> {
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
      backgroundColor: Colors.red,
      appBar: AppBar(
        title: Text(widget.surah.surahNameArabic),
        backgroundColor: Colors.redAccent,
      ),
      body: verses.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text(
                        "Time: $timeLeft",
                        style: const TextStyle(fontSize: 20),
                      ),
                      Text("Points: $points"),
                      Text("correct answers: $correctAnswers"),
                      Text("wrong answers: $wrongAnswers"),
                    ],
                  ),

                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Container(
                          
                          child: const Text(
                            "complete the verse",
                            style: TextStyle(
                              color: Colors.red,
                              fontFamily: "Lexend",
                              letterSpacing: 3
                            ),
                          ),
                          padding: const EdgeInsets.fromLTRB(
                          50, 5, 50, 5
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: Colors.yellowAccent
                          ),
                        ),
                        Text(
                          verses[currentIndex],
                          style: const TextStyle(
                            fontFamily: "QuranFont",
                            fontSize: 50,
                            fontWeight: FontWeight.w600,
                            color: Colors.yellowAccent,
                            shadows: [
                            Shadow(
                              offset: Offset(4, 4),
                              color: Colors.black,
                              blurRadius: 4
                            )
                            ], 
                            height: 2,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      Text("translation")
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  ...options.map((option) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: ElevatedButton(
                        onPressed: () => checkAnswer(option),
                        child: Text(
                          option,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: "QuranFont",
                            fontSize: 18,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
    );
  }
}
