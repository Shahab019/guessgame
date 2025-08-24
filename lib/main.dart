import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Guess Numbers',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        fontFamily: 'Roboto',
      ),
      home: const GuessNumberGame(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class GuessNumberGame extends StatefulWidget {
  const GuessNumberGame({super.key});

  @override
  State<GuessNumberGame> createState() => _GuessNumberGameState();
}

class _GuessNumberGameState extends State<GuessNumberGame>
    with SingleTickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  final TextEditingController _minController =
      TextEditingController(text: '1');
  final TextEditingController _maxController =
      TextEditingController(text: '100');

  late int _target;
  String _message = '';
  int _attempts = 0;
  final int _maxAttempts = 7;
  List<int> _guessHistory = [];
  bool _gameOver = false;
  bool _rangeSet = false;
  int _min = 1;
  int _max = 100;
  late AnimationController _chipAnimController;

  @override
  void initState() {
    super.initState();
    _message = 'Set the range and start the game!';
    _chipAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _minController.dispose();
    _maxController.dispose();
    _chipAnimController.dispose();
    super.dispose();
  }

  void _setRangeAndStart() {
    final min = int.tryParse(_minController.text);
    final max = int.tryParse(_maxController.text);

    if (min == null || max == null || min >= max) {
      setState(() {
        _message = 'Please enter a valid range (min < max).';
      });
      return;
    }

    _min = min;
    _max = max;
    _target = Random().nextInt(_max - _min + 1) + _min;

    _message = 'Guess a number between $_min and $_max!';
    _attempts = 0;
    _guessHistory.clear();
    _gameOver = false;
    _rangeSet = true;
    _controller.clear();

    setState(() {});
  }

  void _resetGame() {
    _rangeSet = false;
    _message = 'Set the range and start the game!';
    _attempts = 0;
    _guessHistory.clear();
    _gameOver = false;
    _controller.clear();
    setState(() {});
  }

  void _showEndDialog(String title, String content, IconData icon, Color color,
      {bool intelligent = false}) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 48, color: color),
              const SizedBox(height: 12),
              Text(title,
                  style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: color)),
              if (intelligent)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'You are so intelligent!',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple),
                  ),
                ),
              const SizedBox(height: 12),
              Text(content,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                icon: const Icon(Icons.restart_alt),
                label: const Text('Restart'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  Navigator.of(ctx).pop();
                  _resetGame();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _checkGuess() {
    if (_gameOver || !_rangeSet) return;

    final guess = int.tryParse(_controller.text);
    if (guess == null || guess < _min || guess > _max) {
      setState(() {
        _message = 'Please enter a valid number between $_min and $_max.';
      });
      return;
    }

    _attempts++;
    _guessHistory.add(guess);
    _chipAnimController.forward(from: 0);

    if (guess < _target) {
      setState(() {
        _message = '🔻 Too low! Try again.';
      });
    } else if (guess > _target) {
      setState(() {
        _message = '🔺 Too high! Try again.';
      });
    } else {
      setState(() {
        _message = '🎉 Correct! You guessed in $_attempts attempts.';
        _gameOver = true;
      });
      _showEndDialog(
        'Congratulations!',
        'You guessed the number $_target in $_attempts attempts.\n\nGuesses: ${_guessHistory.join(', ')}',
        Icons.emoji_events,
        Colors.green,
        intelligent: true,
      );
      return;
    }

    if (_attempts >= _maxAttempts) {
      setState(() {
        _message = '💀 Game Over! The number was $_target.';
        _gameOver = true;
      });
      _showEndDialog(
        'Game Over',
        'You have used all $_maxAttempts attempts.\nThe number was $_target.\n\nGuesses: ${_guessHistory.join(', ')}',
        Icons.sentiment_very_dissatisfied,
        Colors.redAccent,
      );
    }

    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFB993D6), Color(0xFF8CA6DB)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Center(
            child: LayoutBuilder(
              builder: (context, constraints) {
                double contentWidth = constraints.maxWidth > 600
                    ? 500
                    : constraints.maxWidth * 0.9;

                return SingleChildScrollView(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom + 16,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: contentWidth),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Show your abilities!',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepPurple,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 18),

                        // --- Range Setup ---
                        !_rangeSet
                            ? Card(
                                elevation: 12,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(24)),
                                child: Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: const [
                                          Icon(Icons.settings,
                                              color: Colors.deepPurple,
                                              size: 28),
                                          SizedBox(width: 8),
                                          Text('Set Range',
                                              style: TextStyle(
                                                  fontSize: 22,
                                                  fontWeight: FontWeight.bold)),
                                        ],
                                      ),
                                      const SizedBox(height: 16),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: TextField(
                                              controller: _minController,
                                              keyboardType:
                                                  TextInputType.number,
                                              decoration: InputDecoration(
                                                labelText: 'Min',
                                                border: OutlineInputBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12)),
                                                filled: true,
                                                fillColor:
                                                    Colors.deepPurple.shade50,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                          Expanded(
                                            child: TextField(
                                              controller: _maxController,
                                              keyboardType:
                                                  TextInputType.number,
                                              decoration: InputDecoration(
                                                labelText: 'Max',
                                                border: OutlineInputBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12)),
                                                filled: true,
                                                fillColor:
                                                    Colors.deepPurple.shade50,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 16),
                                      ElevatedButton.icon(
                                        icon: const Icon(Icons.play_arrow),
                                        onPressed: _setRangeAndStart,
                                        label: const Text('Start Game'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.deepPurple,
                                          foregroundColor: Colors.white,
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12)),
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 32, vertical: 12),
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      Text(_message,
                                          textAlign: TextAlign.center,
                                          style:
                                              const TextStyle(fontSize: 16)),
                                    ],
                                  ),
                                ),
                              )

                            // --- Guessing Screen ---
                            : Card(
                                elevation: 16,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(32)),
                                color: Colors.white.withOpacity(0.95),
                                child: Padding(
                                  padding: const EdgeInsets.all(28),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.casino,
                                              color:
                                                  Colors.deepPurple.shade400,
                                              size: 28),
                                          const SizedBox(width: 8),
                                          Text(
                                            'Guess the Number ($_min - $_max)',
                                            style: const TextStyle(
                                                fontSize: 22,
                                                fontWeight: FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 16),
                                      Text(_message,
                                          textAlign: TextAlign.center,
                                          style:
                                              const TextStyle(fontSize: 18)),
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.history,
                                              color:
                                                  Colors.deepPurple.shade200),
                                          const SizedBox(width: 4),
                                          Text(
                                            'Attempts: $_attempts / $_maxAttempts',
                                            style:
                                                const TextStyle(fontSize: 16),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),

                                      if (_guessHistory.isNotEmpty)
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text('Your guesses:',
                                                style: TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold)),
                                            const SizedBox(height: 4),
                                            AnimatedBuilder(
                                              animation: _chipAnimController,
                                              builder: (context, child) {
                                                return Wrap(
                                                  children: _guessHistory
                                                      .asMap()
                                                      .entries
                                                      .map((entry) {
                                                    final idx = entry.key;
                                                    final g = entry.value;
                                                    return Transform.scale(
                                                      scale: idx ==
                                                              _guessHistory
                                                                      .length -
                                                                  1
                                                          ? 1 +
                                                              _chipAnimController
                                                                      .value *
                                                                  0.2
                                                          : 1,
                                                      child: Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                    .symmetric(
                                                                horizontal: 4),
                                                        child: Chip(
                                                          label: Text('$g'),
                                                          backgroundColor: idx ==
                                                                  _guessHistory
                                                                          .length -
                                                                      1
                                                              ? Colors
                                                                  .deepPurple
                                                                  .shade100
                                                              : Colors
                                                                  .deepPurple
                                                                  .shade50,
                                                          labelStyle: TextStyle(
                                                            color: Colors
                                                                .deepPurple
                                                                .shade700,
                                                            fontWeight: idx ==
                                                                    _guessHistory
                                                                            .length -
                                                                        1
                                                                ? FontWeight
                                                                    .bold
                                                                : FontWeight
                                                                    .normal,
                                                          ),
                                                          elevation: idx ==
                                                                  _guessHistory
                                                                          .length -
                                                                      1
                                                              ? 6
                                                              : 2,
                                                        ),
                                                      ),
                                                    );
                                                  }).toList(),
                                                );
                                              },
                                            ),
                                          ],
                                        ),

                                      // Last guess
                                      if (_guessHistory.isNotEmpty)
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 8),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              const Icon(Icons.numbers,
                                                  color: Colors.deepPurple),
                                              const SizedBox(width: 6),
                                              Text(
                                                'Last guess: ${_guessHistory.last}',
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w500,
                                                  color: Colors.deepPurple,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),

                                      const SizedBox(height: 16),
                                      TextField(
                                        controller: _controller,
                                        keyboardType: TextInputType.number,
                                        enabled: !_gameOver,
                                        decoration: InputDecoration(
                                          labelText: 'Your guess',
                                          border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12)),
                                          filled: true,
                                          fillColor:
                                              Colors.deepPurple.shade50,
                                          prefixIcon:
                                              const Icon(Icons.question_mark),
                                        ),
                                        style:
                                            const TextStyle(fontSize: 18),
                                        onSubmitted: (_) => _checkGuess(),
                                      ),
                                      const SizedBox(height: 16),

                                      // Buttons
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          if (!_gameOver)
                                            ElevatedButton.icon(
                                              icon: const Icon(Icons.check),
                                              onPressed:
                                                  _gameOver ? null : _checkGuess,
                                              label: const Text('Guess'),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    Colors.deepPurple,
                                                foregroundColor: Colors.white,
                                                shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12)),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 24,
                                                        vertical: 10),
                                              ),
                                            ),
                                          if (!_gameOver)
                                            const SizedBox(width: 16),
                                          ElevatedButton.icon(
                                            icon: const Icon(Icons.restart_alt),
                                            onPressed: _resetGame,
                                            label: const Text('Restart'),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  Colors.grey.shade400,
                                              foregroundColor: Colors.white,
                                              shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          12)),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 20,
                                                      vertical: 10),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
