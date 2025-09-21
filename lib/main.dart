import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tic Tac Toe',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const TicTacToePage(),
    );
  }
}

class TicTacToePage extends StatefulWidget {
  const TicTacToePage({super.key});
  @override
  State<TicTacToePage> createState() => _TicTacToePageState();
}

class _TicTacToePageState extends State<TicTacToePage>
    with SingleTickerProviderStateMixin {
  final List<String> _moves = List.filled(9, '');
  String _currentMove = 'X';
  bool _gameOver = false;
  List<int> _winningPositions = [];
  int _xScore = 0;
  int _oScore = 0;
  int _draws = 0;

  void _resetGame() {
    setState(() {
      for (int i = 0; i < 9; i++) {
        _moves[i] = '';
      }
      _gameOver = false;
      _winningPositions = [];
      _currentMove = 'X';
    });
  }

  void _resetScoreboard() {
    _resetGame();
    setState(() {
      _xScore = 0;
      _oScore = 0;
      _draws = 0;
    });
  }

  bool _checkWinner() {
    List<List<int>> winPositions = [
      [0, 1, 2],
      [3, 4, 5],
      [6, 7, 8],
      [0, 3, 6],
      [1, 4, 7],
      [2, 5, 8],
      [0, 4, 8],
      [2, 4, 6],
    ];

    for (var positions in winPositions) {
      String first = _moves[positions[0]];
      if (first != '' &&
          first == _moves[positions[1]] &&
          first == _moves[positions[2]]) {
        _winningPositions = positions;
        return true;
      }
    }
    return false;
  }

  void _makeMove(int index) {
    if (_gameOver || _moves[index] != '') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid Move! Please choose an empty tile.'),
          duration: Duration(seconds: 1),
        ),
      );
      return;
    }

    setState(() {
      _moves[index] = _currentMove;

      if (_checkWinner()) {
        _gameOver = true;
        if (_currentMove == 'X') {
          _xScore++;
        } else {
          _oScore++;
        }
        _showResultDialog('Winner', 'Player $_currentMove has won!');
      } else if (!_moves.contains('')) {
        _gameOver = true;
        _draws++;
        _showResultDialog('Draw', 'The game ended in a draw!');
      } else {
        // Switch player
        _currentMove = _currentMove == 'X' ? 'O' : 'X';
      }
    });
  }

  Future<void> _showResultDialog(String title, String message) async {
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Text(message),
        actions: [
          TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _resetGame();
              },
              child: const Text('Play Again'))
        ],
      ),
    );
  }

  Color _getTileColor(int index) {
    if (_winningPositions.contains(index)) {
      return Colors.greenAccent.shade400;
    } else {
      return Colors.white;
    }
  }

  Widget _buildPlayerIndicator(String player) {
    bool isActive = _currentMove == player && !_gameOver;
    return Column(
      children: [
        Text(
          player,
          style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: player == 'X' ? Colors.blue : Colors.red),
        ),
        const SizedBox(height: 4),
        CircleAvatar(
          radius: 8,
          backgroundColor: isActive ? (player == 'X' ? Colors.blue : Colors.red) : Colors.grey.shade300,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tic Tac Toe', style: TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Reset Scores and Game',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _resetScoreboard,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildPlayerIndicator('X'),
                _buildPlayerIndicator('O'),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              _gameOver ? 'Game Over' : 'Current Player Turn: $_currentMove',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: _currentMove == 'X' ? Colors.blue : Colors.red,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                itemCount: 9,
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3),
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () => _makeMove(index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: _getTileColor(index),
                        border: Border.all(color: Colors.deepPurple.shade200, width: 2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          _moves[index],
                          style: TextStyle(
                            fontSize: 56,
                            fontWeight: FontWeight.bold,
                            color: _moves[index] == 'X' ? Colors.blue : Colors.red,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
              decoration: BoxDecoration(
                color: Colors.deepPurple.shade50,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _scoreBox('X Wins', _xScore, Colors.blue),
                  _scoreBox('O Wins', _oScore, Colors.red),
                  _scoreBox('Draws', _draws, Colors.grey.shade700),
                ],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.restart_alt),
              label: const Text('Restart Game'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              onPressed: _resetGame,
            ),
          ],
        ),
      ),
    );
  }

  Widget _scoreBox(String label, int value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
              fontWeight: FontWeight.w600, color: color, fontSize: 18),
        ),
        const SizedBox(height: 6),
        Text(
          value.toString(),
          style: TextStyle(
              fontWeight: FontWeight.bold, color: color, fontSize: 25),
        ),
      ],
    );
  }
}
