import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';

class Equation {
  final String emoji1;
  final String emoji2;
  final String answer;
  final List<String> letterGrid;

  Equation({
    this.emoji1 = '',
    this.emoji2 = '',
    this.answer = '',
    this.letterGrid = const [],
  });

  Equation copyWith({
    String? emoji1,
    String? emoji2,
    String? answer,
    List<String>? letterGrid,
  }) {
    return Equation(
      emoji1: emoji1 ?? this.emoji1,
      emoji2: emoji2 ?? this.emoji2,
      answer: answer ?? this.answer,
      letterGrid: letterGrid ?? this.letterGrid,
    );
  }

  factory Equation.fromJson(Map<String, dynamic> json) {
    return Equation(
      emoji1: json['emoji1'] ?? '',
      emoji2: json['emoji2'] ?? '',
      answer: json['answer'] ?? '',
      letterGrid: List<String>.from(json['letterGrid'] ?? []),
    );
  }

  bool isCorrect(String currentGuess) {
    return answer.toLowerCase() == currentGuess.toLowerCase();
  }
}

class GameProvider extends ChangeNotifier {
  int currentLevelIndex = 0;
  int score = 0;
  List<String> currentGuess = [];
  List<Equation> equations = [];
  bool isGameOver = false;

  void addLetter(String letter) {
    currentGuess.add(letter);
    notifyListeners();
  }

  void removeLetter(int index) {
    currentGuess.removeAt(index);
    notifyListeners();
  }

  void checkAnswer() {
    if (equations.isEmpty) return;

    String guessString = currentGuess.join('');
    if (equations[currentLevelIndex].isCorrect(guessString)) {
      score += 10;
      nextLevel();
    } else {
      currentGuess = [];
      notifyListeners();
    }
  }

  void nextLevel() {
    if (currentLevelIndex < equations.length - 1) {
      currentLevelIndex++;
      currentGuess = [];
    } else {
      isGameOver = true;
    }
    notifyListeners();
  }

  void resetGame() {
    currentLevelIndex = 0;
    score = 0;
    currentGuess = [];
    isGameOver = false;
    notifyListeners();
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, game, child) {
        if (game.isGameOver) {
          return Scaffold(
            backgroundColor: Colors.white,
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Game Over!',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Final Score: ${game.score}',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey,
                    ),
                  ),
                  SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () => game.resetGame(),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    ),
                    child: Text(
                      'Play Again',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (game.equations.isEmpty) {
          return Scaffold(
            body: Center(
              child: Text(
                'No equations available',
                style: TextStyle(fontWeight: FontWeight.w400),
              ),
            ),
          );
        }

        final currentEquation = game.equations[game.currentLevelIndex];

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            title: Text(
              'Emoji Equation',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            actions: [
              Padding(
                padding: EdgeInsets.all(16.0),
                child: Center(
                  child: Text(
                    'Score: ${game.score}',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: Padding(
            padding: EdgeInsets.all(24.0),
            child: Column(
              children: [
                Expanded(
                  flex: 2,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            currentEquation.emoji1,
                            style: TextStyle(fontSize: 64),
                          ),
                          Text(
                            ' + ',
                            style: TextStyle(fontSize: 48, fontWeight: FontWeight.w300),
                          ),
                          Text(
                            currentEquation.emoji2,
                            style: TextStyle(fontSize: 64),
                          ),
                          Text(
                            ' = ',
                            style: TextStyle(fontSize: 48, fontWeight: FontWeight.w300),
                          ),
                        ],
                      ),
                      SizedBox(height: 40),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          ...game.currentGuess.asMap().entries.map((entry) {
                            int idx = entry.key;
                            String char = entry.value;
                            return GestureDetector(
                              onTap: () => game.removeLetter(idx),
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.black, width: 2),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  char,
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                          ...List.generate(
                            currentEquation.answer.length - game.currentGuess.length,
                            (index) => Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey.shade300, width: 2),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Column(
                    children: [
                      GridView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 6,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                        ),
                        itemCount: currentEquation.letterGrid.length,
                        itemBuilder: (context, index) {
                          final letter = currentEquation.letterGrid[index];
                          return InkWell(
                            onTap: () => game.addLetter(letter),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.blue.shade200),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                letter,
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.blue.shade900,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: () => game.checkAnswer(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            'SUBMIT',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, gameProvider, child) {
        if (gameProvider.isGameOver) {
          return Scaffold(
            backgroundColor: Colors.white,
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Game Over!',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Final Score: ${gameProvider.score}',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w400,
                      color: Colors.black54,
                    ),
                  ),
                  SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () => gameProvider.resetGame(),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    ),
                    child: Text(
                      'Play Again',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (gameProvider.equations.isEmpty) {
          return Scaffold(
            body: Center(
              child: Text(
                'No equations available',
                style: TextStyle(fontWeight: FontWeight.w400),
              ),
            ),
          );
        }

        final currentEquation = gameProvider.equations[gameProvider.currentLevelIndex];

        return Scaffold(
          backgroundColor: Colors.grey[100],
          appBar: AppBar(
            title: Text(
              'Score: ${gameProvider.score}',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            centerTitle: true,
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
            elevation: 0,
          ),
          body: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                Expanded(
                  flex: 2,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            currentEquation.emoji1,
                            style: TextStyle(fontSize: 64),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Text(
                              '+',
                              style: TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.w300,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                          Text(
                            currentEquation.emoji2,
                            style: TextStyle(fontSize: 64),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Text(
                              '=',
                              style: TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.w300,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                          Container(
                            width: 120,
                            height: 64,
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey, width: 2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: Text(
                                '?',
                                style: TextStyle(
                                  fontSize: 48,
                                  fontWeight: FontWeight.w300,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Column(
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: List.generate(
                          currentEquation.answer.length,
                          (index) {
                            String letter = '';
                            if (index < gameProvider.currentGuess.length) {
                              letter = gameProvider.currentGuess[index];
                            }
                            return GestureDetector(
                              onTap: () {
                                if (index < gameProvider.currentGuess.length) {
                                  gameProvider.removeLetter(index);
                                }
                              },
                              child: Container(
                                width: 40,
                                height: 45,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: Colors.black12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black12,
                                      offset: Offset(0, 2),
                                      blurRadius: 2,
                                    ),
                                  ],
                                ),
                                child: Text(
                                  letter,
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () => gameProvider.checkAnswer(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blueAccent,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            'SUBMIT',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      alignment: WrapAlignment.center,
                      children: currentEquation.letterGrid.map((letter) {
                        return GestureDetector(
                          onTap: () => gameProvider.addLetter(letter),
                          child: Container(
                            width: 50,
                            height: 50,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.black26),
                            ),
                            child: Text(
                              letter,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w500,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class ScoreScreen extends StatelessWidget {
  const ScoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Game Over',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
      ),
      body: Consumer<GameProvider>(
        builder: (context, gameProvider, child) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Your Final Score',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${gameProvider.score}',
                    style: const TextStyle(
                      fontSize: 80,
                      fontWeight: FontWeight.w900,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      onPressed: () {
                        gameProvider.resetGame();
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Play Again',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => GameProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Emoji Equation Game',
      initialRoute: '/',
      onGenerateRoute: (settings) {
        switch (settings?.name) {
          case '/':
            return MaterialPageRoute(builder: (context) => const HomeScreen());
          case '/game':
            return MaterialPageRoute(builder: (context) => const GameScreen());
          case '/score':
            return MaterialPageRoute(builder: (context) => const ScoreScreen());
          default:
            return null;
        }
      },
    );
  }
}
