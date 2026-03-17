import "package:flutter/material.dart";
import "package:quran_game/screens/surah_selection_screen.dart";

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text("This is the surahs app")),
      body: Builder(
        builder: (context) {
          return Container(
           child: ListTile(
              title: const Text("GO to selection screen"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SurahSelectionScreen()
                  )
                );
              }
           ) 
          );
        },
      ),
      ),
      
    );
  }
}
