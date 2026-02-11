import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
      ),
      home: const GameScreen(),
    );
  }
}

class Word {
  final String value;
  final String hint;

  Word(this.value, this.hint);
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final words = [
    Word("BONJOU", "Se yon mo pou salye moun"),
    Word("FLUTTER", "Framework Google pou mobile"),
    Word("DART", "Langaj Flutter itilize"),
    Word("KIYE", "Ou itilize m pou manje"),
  ];

  late Word selectedWord;
  late List<String> hiddenWord;
  int chances = 5;
  final Set<String> usedLetters = {};

  @override
  void initState() {
    super.initState();
    _startGame();
  }

  void _startGame() {
    final random = Random();
    selectedWord = words[random.nextInt(words.length)];
    hiddenWord = List.generate(
      selectedWord.value.length,
      (_) => "*",
    );
    chances = 5;
    usedLetters.clear();
  }

  void _checkLetter(String letter) {
    if (usedLetters.contains(letter)) return;

    setState(() {
      usedLetters.add(letter);
      if (selectedWord.value.contains(letter)) {
        for (int i = 0; i < selectedWord.value.length; i++) {
          if (selectedWord.value[i] == letter) {
            hiddenWord[i] = letter;
          }
        }
      } else {
        chances--;
      }

      if (!hiddenWord.contains("*")) {
        _goToResult(true);
      } else if (chances == 0) {
        _goToResult(false);
      }
    });
  }

  void _goToResult(bool win) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ResultScreen(win: win),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        elevation: 8,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Hangman",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
            Text(
              "Chans: $chances",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            hiddenWord.join(" "),
            style: const TextStyle(fontSize: 32, letterSpacing: 4),
          ),
          const SizedBox(height: 20),
          Text(
            "Endis : ${selectedWord.hint}",
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 30),
          _buildKeyboard(),
        ],
      ),
    );
  }

  Widget _buildKeyboard() {
    const letters = [
      "Q","W","E","R","T","Y","U","I","O","P",
      "A","S","D","F","G","H","J","K","L",
      "Z","X","C","V","B","N","M"
    ];

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: GridView.builder(
          itemCount: letters.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemBuilder: (context, index) {
            final letter = letters[index];
            final isUsed = usedLetters.contains(letter);

            return ElevatedButton(
              onPressed: isUsed ? null : () => _checkLetter(letter),
              style: ElevatedButton.styleFrom(
                backgroundColor: isUsed ? Colors.grey[400] : Colors.deepPurple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                elevation: 6,
              ),
              child: Text(
                letter,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class ResultScreen extends StatelessWidget {
  final bool win;

  const ResultScreen({super.key, required this.win});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              win ? "🎉 OU GENYEN 🎉" : "❌ OU PÈDI ❌",
              style: const TextStyle(fontSize: 32),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const GameScreen(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
              ),
              child: const Text("Rejwe"),
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: const Text(" Kite"),
            ),
          ],
        ),
      ),
    );
  }
}
