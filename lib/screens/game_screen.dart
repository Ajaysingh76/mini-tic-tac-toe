import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import 'dart:async';

import 'package:tic_tac/model/gamemode.dart';
import 'package:tic_tac/model/particle_model.dart';
import 'package:tic_tac/model/particle_painter.dart';
import 'package:tic_tac/widget/game_mode_selecter.dart';

class GameScreen extends StatefulWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  const GameScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  List<String> board = List.generate(9, (_) => '');
  String currentPlayer = 'X';
  String? winner;
  bool isDraw = false;
  int xScore = 0;
  int oScore = 0;
  List<String> moveHistory = [];

  GameMode _gameMode = GameMode.none;
  bool _isCpuThinking = false;

  List<Particle> particles = [];
  late AnimationController _particleController;
  late AnimationController _winAnimationController;
  late Animation<double> _winAnimation;

  @override
  void initState() {
    super.initState();
    _winAnimationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _winAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _winAnimationController, curve: Curves.easeInOut),
    );

    _particleController =
        AnimationController(vsync: this, duration: const Duration(seconds: 2))
          ..addListener(() {
            for (var particle in particles) {
              particle.update();
            }
            if (mounted) setState(() {});
          });

    _winAnimationController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _particleController.dispose();
    _winAnimationController.dispose();
    super.dispose();
  }

  void _makeMove(int index) {
    if (board[index] != '' || winner != null || isDraw) return;

    HapticFeedback.lightImpact();

    setState(() {
      board[index] = currentPlayer;
      moveHistory.add('$index-$currentPlayer');
    });

    String? newWinner = _checkWinner();
    if (newWinner != null) {
      setState(() {
        winner = newWinner;
      });
      _handleWin(newWinner);
    } else if (board.every((cell) => cell != '')) {
      setState(() {
        isDraw = true;
      });
      HapticFeedback.mediumImpact();
    } else {
      setState(() {
        currentPlayer = currentPlayer == 'X' ? 'O' : 'X';
      });

      if (_gameMode == GameMode.vsCPU &&
          currentPlayer == 'O' &&
          winner == null &&
          !isDraw) {
        setState(() {
          _isCpuThinking = true;
        });
        Timer(const Duration(milliseconds: 700), _cpuMove);
      }
    }
  }

  void _cpuMove() {
    if (winner != null || isDraw) return;

    int? bestMove;
    List<String> tempBoard = List.from(board);

    for (int i = 0; i < tempBoard.length; i++) {
      if (tempBoard[i] == '') {
        tempBoard[i] = 'O';
        if (_checkWinnerOnBoard(tempBoard) == 'O') {
          bestMove = i;
          break;
        }
        tempBoard[i] = '';
      }
    }

    if (bestMove == null) {
      for (int i = 0; i < tempBoard.length; i++) {
        if (tempBoard[i] == '') {
          tempBoard[i] = 'X';
          if (_checkWinnerOnBoard(tempBoard) == 'X') {
            bestMove = i;
            break;
          }
          tempBoard[i] = '';
        }
      }
    }

    if (bestMove == null && tempBoard[4] == '') {
      bestMove = 4;
    }

    if (bestMove == null) {
      List<int> corners = [0, 2, 6, 8];
      corners.shuffle();
      for (var corner in corners) {
        if (tempBoard[corner] == '') {
          bestMove = corner;
          break;
        }
      }
    }

    if (bestMove == null) {
      List<int> availableSpots = [];
      for (int i = 0; i < tempBoard.length; i++) {
        if (tempBoard[i] == '') {
          availableSpots.add(i);
        }
      }
      if (availableSpots.isNotEmpty) {
        availableSpots.shuffle();
        bestMove = availableSpots.first;
      }
    }

    if (bestMove != null) {
      _makeMove(bestMove);
    }

    setState(() {
      _isCpuThinking = false;
    });
  }

  String? _checkWinnerOnBoard(List<String> boardToCheck) {
    for (int i = 0; i < 9; i += 3) {
      if (boardToCheck[i] != '' &&
          boardToCheck[i] == boardToCheck[i + 1] &&
          boardToCheck[i] == boardToCheck[i + 2])
        return boardToCheck[i];
    }
    for (int i = 0; i < 3; i++) {
      if (boardToCheck[i] != '' &&
          boardToCheck[i] == boardToCheck[i + 3] &&
          boardToCheck[i] == boardToCheck[i + 6])
        return boardToCheck[i];
    }
    if (boardToCheck[0] != '' &&
        boardToCheck[0] == boardToCheck[4] &&
        boardToCheck[0] == boardToCheck[8])
      return boardToCheck[0];
    if (boardToCheck[2] != '' &&
        boardToCheck[2] == boardToCheck[4] &&
        boardToCheck[2] == boardToCheck[6])
      return boardToCheck[2];
    return null;
  }

  String? _checkWinner() {
    return _checkWinnerOnBoard(board);
  }

  void _handleWin(String player) {
    HapticFeedback.heavyImpact();
    if (player == 'X')
      xScore++;
    else
      oScore++;

    final random = Random();
    particles = List.generate(30, (index) {
      return Particle(
        x: 0.5,
        y: 0,
        vx: (random.nextDouble() * 8 - 4) / 100,
        vy: random.nextDouble() * 4 / 100 + 0.02,
        size: random.nextDouble() * 10 + 5,
        color: Colors.primaries[random.nextInt(Colors.primaries.length)],
        rotation: random.nextDouble() * 360,
      );
    });

    _particleController.forward(from: 0);
    _winAnimationController.forward().then(
      (_) => _winAnimationController.reverse(),
    );
  }

  void _restart() {
    setState(() {
      board = List.generate(9, (_) => '');
      currentPlayer = 'X';
      winner = null;
      isDraw = false;
      moveHistory.clear();
      particles.clear();
      _isCpuThinking = false;
    });
    _particleController.reset();
    _winAnimationController.reset();
  }

  void _selectGameMode(GameMode mode) {
    setState(() {
      _gameMode = mode;
      _restart();
      xScore = 0;
      oScore = 0;
    });
  }

  void _changeGameMode() {
    setState(() {
      _gameMode = GameMode.none;
    });
  }

  void _undo() {
    if (moveHistory.isEmpty || winner != null || isDraw) return;

    setState(() {
      int movesToUndo = (_gameMode == GameMode.vsCPU && moveHistory.length > 1)
          ? 2
          : 1;

      for (int i = 0; i < movesToUndo; i++) {
        String lastMove = moveHistory.removeLast();
        int index = int.parse(lastMove.split('-')[0]);
        board[index] = '';
      }

      if (movesToUndo > 0) {
        currentPlayer = 'X';
      }
    });
  }

  List<int> _getWinningIndices() {
    if (winner == null) return [];
    for (int i = 0; i < 9; i += 3) {
      if (board[i] == winner &&
          board[i + 1] == winner &&
          board[i + 2] == winner)
        return [i, i + 1, i + 2];
    }
    for (int i = 0; i < 3; i++) {
      if (board[i] == winner &&
          board[i + 3] == winner &&
          board[i + 6] == winner)
        return [i, i + 3, i + 6];
    }
    if (board[0] == winner && board[4] == winner && board[8] == winner)
      return [0, 4, 8];
    if (board[2] == winner && board[4] == winner && board[6] == winner)
      return [2, 4, 6];
    return [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tic-Tac-Toe'),
        actions: [
          IconButton(
            icon: Icon(widget.isDarkMode ? Icons.nights_stay : Icons.wb_sunny),
            tooltip: 'Toggle Theme',
            onPressed: () => widget.onThemeChanged(!widget.isDarkMode),
          ),
          if (_gameMode != GameMode.none)
            IconButton(
              icon: const Icon(Icons.swap_horiz),
              tooltip: 'Change Mode',
              onPressed: _changeGameMode,
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: _gameMode == GameMode.none
          ? GameModeSelector(onSelectMode: _selectGameMode)
          : _buildGameView(),
      floatingActionButton: _gameMode != GameMode.none
          ? FloatingActionButton(
              onPressed: _restart,
              child: const Icon(Icons.refresh),
            )
          : null,
    );
  }

  Widget _buildGameView() {
    final winningIndices = _getWinningIndices();
    final isGameOver = winner != null || isDraw;

    final xColor = Theme.of(context).colorScheme.secondary;
    final oColor = Colors.redAccent;
    final winColor = Colors.green.shade400;

    return AbsorbPointer(
      absorbing: _isCpuThinking,
      child: Stack(
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Column(
                      children: [
                        Text(
                          'X Wins',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          '$xScore',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        Text(
                          'O Wins',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          '$oScore',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Text(
                isGameOver
                    ? (isDraw ? 'It\'s a Draw!' : 'Player $winner Wins!')
                    : 'Player ${currentPlayer}\'s Turn',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: isGameOver ? winColor : null,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: 300,
                height: 300,
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 1,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: 9,
                  itemBuilder: (context, index) {
                    final isWinningCell = winningIndices.contains(index);
                    return GestureDetector(
                      onTap: isGameOver || _isCpuThinking
                          ? null
                          : () => _makeMove(index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        transform: Matrix4.identity()
                          ..scale(isWinningCell ? _winAnimation.value : 1.0),
                        decoration: BoxDecoration(
                          color: isWinningCell
                              ? winColor.withOpacity(0.3)
                              : Theme.of(context).colorScheme.surfaceVariant,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: isWinningCell
                              ? [
                                  BoxShadow(
                                    color: winColor.withOpacity(0.5),
                                    blurRadius: 8,
                                    spreadRadius: 2,
                                  ),
                                ]
                              : [
                                  BoxShadow(
                                    color: Theme.of(
                                      context,
                                    ).shadowColor.withOpacity(0.1),
                                    blurRadius: 4,
                                    offset: const Offset(2, 2),
                                  ),
                                ],
                        ),
                        child: Center(
                          child: Text(
                            board[index],
                            style: TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: board[index] == 'X' ? xColor : oColor,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              if (!isGameOver && moveHistory.isNotEmpty)
                ElevatedButton.icon(
                  onPressed: _undo,
                  icon: const Icon(Icons.undo),
                  label: const Text('Undo Last Move'),
                ),
            ],
          ),
          if (winner != null)
            IgnorePointer(
              ignoring:
                  !_winAnimationController.isAnimating &&
                  _winAnimationController.value == 0,
              child: FadeTransition(
                opacity: _winAnimationController,
                child: Container(
                  color: Colors.black.withOpacity(0.3),
                  child: Center(
                    child: Text(
                      winner != null ? 'Player $winner Wins!' : '',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (_particleController.isAnimating)
            CustomPaint(
              painter: ParticlePainter(particles),
              size: Size.infinite,
            ),
          if (_isCpuThinking)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text(
                      'Computer is thinking...',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
