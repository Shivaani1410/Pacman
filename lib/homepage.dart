import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:pacman/path.dart';
import 'package:pacman/pixel.dart';
import 'package:pacman/player.dart';
import 'package:pacman/ghost.dart'; // Add import for MyGhost

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomepageState();
}

class _HomepageState extends State<HomePage> {
  static int numberInRow = 11;
  int numberOfSquares = numberInRow * 17;
  int player = numberInRow * 15 + 1;
  int score = 0;
  bool gameStarted = false;
  bool gameOver = false;
  Timer? gameTimer;

  List<int> barriers = [
    0,1,2,3,4,5,6,7,8,9,10,11,22,33,44,55,66,77,88,99,110,121,132,143,154,165,176,177,178,179,180,181,182,183,184,185,186,175,164,153,142,131,120,109,98,87,76,65,54,43,32,21,
    78,79,80,100,101,102,84,85,86,106,107,108,24,35,46,57,30,41,52,63,81,70,59,61,72,83,26,28,37,38,39,123,134,145,156,129,140,151,162,103,114,125,105,116,127,147,148,149,158,
    160,
  ];

  List<int> food = [];
  List<int> ghosts = [12, 13, 14]; // Ghost positions
  List<String> ghostDirections = ["left", "down", "right"]; // Ghost movement directions
  String direction = "right";

  @override
  void initState() {
    super.initState();
    getFood();
  }

  @override
  void dispose() {
    gameTimer?.cancel();
    super.dispose();
  }

  void startGame() {
    if (gameStarted) return;

    setState(() {
      gameStarted = true;
      gameOver = false;
      score = 0;
      player = numberInRow * 15 + 1;
      direction = "right";
      // Reset ghosts to initial positions
      ghosts = [12, 13, 14];
      ghostDirections = ["left", "down", "right"];
    });

    getFood();

    gameTimer = Timer.periodic(Duration(milliseconds: 150), (timer) {
      // Check collision with ghosts first
      if (ghosts.contains(player)) {
        timer.cancel();
        setState(() {
          gameStarted = false;
          gameOver = true;
        });
        showGameOverDialog();
        return;
      }

      // Check if food is eaten
      if (food.contains(player)) {
        setState(() {
          food.remove(player);
          score += 1; // Changed to +1 as requested
        });
      }

      // Move ghosts
      moveGhosts();

      // Move player based on direction
      switch (direction) {
        case "left":
          moveLeft();
          break;
        case "right":
          moveRight();
          break;
        case "up":
          moveUp();
          break;
        case "down":
          moveDown();
          break;
      }

      // Check collision after player movement
      if (ghosts.contains(player)) {
        timer.cancel();
        setState(() {
          gameStarted = false;
          gameOver = true;
        });
        showGameOverDialog();
        return;
      }

      // Check win condition
      if (food.isEmpty) {
        timer.cancel();
        setState(() {
          gameStarted = false;
        });
        showWinDialog();
      }
    });
  }

  void showWinDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("🎉 Congratulations!"),
          content: Text("You won!\nFinal Score: $score"),
          actions: [
            TextButton(
              child: Text("Play Again"),
              onPressed: () {
                Navigator.of(context).pop();
                resetGame();
              },
            ),
          ],
        );
      },
    );
  }

  void showGameOverDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("💀 Game Over!"),
          content: Text("You were caught by a ghost!\nFinal Score: $score"),
          actions: [
            TextButton(
              child: Text("Try Again"),
              onPressed: () {
                Navigator.of(context).pop();
                resetGame();
              },
            ),
          ],
        );
      },
    );
  }

  void resetGame() {
    gameTimer?.cancel();
    setState(() {
      gameStarted = false;
      gameOver = false;
      score = 0;
      player = numberInRow * 15 + 1;
      direction = "right";
      ghosts = [12, 13, 14];
      ghostDirections = ["left", "down", "right"];
    });
    getFood();
  }

  void getFood() {
    food.clear();
    for (int i = 0; i < numberOfSquares; i++) {
      if (!barriers.contains(i) && i != player && !ghosts.contains(i)) {
        food.add(i);
      }
    }
  }

  void moveGhosts() {
    List<int> newGhosts = [];
    List<String> newDirections = [];

    for (int i = 0; i < ghosts.length; i++) {
      int ghost = ghosts[i];
      String ghostDir = ghostDirections[i];
      int newPosition = ghost;

      // Try to move in current direction
      switch (ghostDir) {
        case "left":
          newPosition = ghost - 1;
          if (ghost % numberInRow == 0 || barriers.contains(newPosition)) {
            ghostDir = ["up", "down", "right"][Random().nextInt(3)];
          }
          break;
        case "right":
          newPosition = ghost + 1;
          if ((ghost + 1) % numberInRow == 0 || barriers.contains(newPosition)) {
            ghostDir = ["up", "down", "left"][Random().nextInt(3)];
          }
          break;
        case "up":
          newPosition = ghost - numberInRow;
          if (newPosition < 0 || barriers.contains(newPosition)) {
            ghostDir = ["left", "right", "down"][Random().nextInt(3)];
          }
          break;
        case "down":
          newPosition = ghost + numberInRow;
          if (newPosition >= numberOfSquares || barriers.contains(newPosition)) {
            ghostDir = ["left", "right", "up"][Random().nextInt(3)];
          }
          break;
      }

      // Try new direction if blocked
      if (barriers.contains(newPosition)) {
        List<String> possibleDirs = ["left", "right", "up", "down"];
        possibleDirs.shuffle();

        for (String dir in possibleDirs) {
          int testPosition = ghost;
          switch (dir) {
            case "left":
              testPosition = ghost - 1;
              if (ghost % numberInRow != 0 && !barriers.contains(testPosition)) {
                newPosition = testPosition;
                ghostDir = dir;
              }
              break;
            case "right":
              testPosition = ghost + 1;
              if ((ghost + 1) % numberInRow != 0 && !barriers.contains(testPosition)) {
                newPosition = testPosition;
                ghostDir = dir;
              }
              break;
            case "up":
              testPosition = ghost - numberInRow;
              if (testPosition >= 0 && !barriers.contains(testPosition)) {
                newPosition = testPosition;
                ghostDir = dir;
              }
              break;
            case "down":
              testPosition = ghost + numberInRow;
              if (testPosition < numberOfSquares && !barriers.contains(testPosition)) {
                newPosition = testPosition;
                ghostDir = dir;
              }
              break;
          }
          if (!barriers.contains(newPosition)) break;
        }
      }

      newGhosts.add(barriers.contains(newPosition) ? ghost : newPosition);
      newDirections.add(ghostDir);
    }

    setState(() {
      ghosts = newGhosts;
      ghostDirections = newDirections;
    });
  }

  void moveLeft() {
    int newPosition = player - 1;

    // Handle edge wrapping - if at left edge, wrap to right edge of same row
    if (player % numberInRow == 0) {
      newPosition = player + numberInRow - 1;
    }

    if (!barriers.contains(newPosition)) {
      setState(() {
        player = newPosition;
      });
    }
  }

  void moveRight() {
    int newPosition = player + 1;

    // Handle edge wrapping - if at right edge, wrap to left edge of same row
    if ((player + 1) % numberInRow == 0) {
      newPosition = player - numberInRow + 1;
    }

    if (!barriers.contains(newPosition)) {
      setState(() {
        player = newPosition;
      });
    }
  }

  void moveUp() {
    int newPosition = player - numberInRow;

    // Don't move if it would go out of bounds
    if (newPosition < 0) return;

    if (!barriers.contains(newPosition)) {
      setState(() {
        player = newPosition;
      });
    }
  }

  void moveDown() {
    int newPosition = player + numberInRow;

    // Don't move if it would go out of bounds
    if (newPosition >= numberOfSquares) return;

    if (!barriers.contains(newPosition)) {
      setState(() {
        player = newPosition;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        children: [
          Expanded(
            flex: 5,
            child: GestureDetector(
              onVerticalDragUpdate: (details) {
                if (!gameStarted) return;
                if (details.delta.dy > 0) {
                  direction = "down";
                } else if (details.delta.dy < 0) {
                  direction = "up";
                }
              },
              onHorizontalDragUpdate: (details) {
                if (!gameStarted) return;
                if (details.delta.dx > 0) {
                  direction = "right";
                } else if (details.delta.dx < 0) {
                  direction = "left";
                }
                print(direction);
              },
              child: Container(
                child: GridView.builder(
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: numberOfSquares,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: numberInRow,
                  ),
                  itemBuilder: (BuildContext context, int index) {
                    if (player == index) {
                      // Display player (Pacman) with rotation based on direction
                      switch (direction) {
                        case "left":
                          return Transform.rotate(
                            angle: pi,
                            child: MyPlayer(),
                          );
                        case "right":
                          return MyPlayer();
                        case "up":
                          return Transform.rotate(
                            angle: 3 * pi / 2,
                            child: MyPlayer(),
                          );
                        case "down":
                          return Transform.rotate(
                            angle: pi / 2,
                            child: MyPlayer(),
                          );
                        default:
                          return MyPlayer();
                      }
                    } else if (ghosts.contains(index)) {
                      // Display ghosts using MyGhost widget
                      return MyGhost();
                    } else if (barriers.contains(index)) {
                      // Display barriers (walls)
                      return MyPixel(
                        innerColor: Colors.blue[800],
                        outerColor: Colors.blue[900],
                      );
                    } else if (food.contains(index)) {
                      // Display food dots
                      return MyPath(
                        innerColor: Colors.yellow,
                        outerColor: Colors.black,
                      );
                    } else {
                      // Display empty path
                      return Container(
                        margin: EdgeInsets.all(1),
                        decoration: BoxDecoration(
                          color: Colors.black,
                          border: Border.all(color: Colors.grey[900]!),
                        ),
                      );
                    }
                  },
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Score display
                  Text(
                    "Score: $score",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 10),
                  // Buttons row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Play button
                      Flexible(
                        child: GestureDetector(
                          onTap: gameStarted ? null : startGame,
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: gameStarted ? Colors.grey : Colors.yellow,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              gameStarted ? "PLAYING" : "PLAY",
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Reset button (only show when game is started)
                      if (gameStarted) ...[
                        SizedBox(width: 10),
                        Flexible(
                          child: GestureDetector(
                            onTap: () {
                              gameTimer?.cancel();
                              resetGame();
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                "RESET",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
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