import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flame_audio/flame_audio.dart';

import '../brick_breaker.dart';
import 'name_input_dialog.dart';
import 'leaderboard.dart';

class GameApp extends StatelessWidget {
  const GameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        textTheme: GoogleFonts.pressStart2pTextTheme().apply(
          bodyColor: const Color(0xff184e77),
          displayColor: const Color(0xff184e77),
        ),
      ),
      home: Scaffold(
        body: GameWidget.controlled(
          gameFactory: BrickBreaker.new,
          overlayBuilderMap: {
            'pause': (context, game) => Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: IconButton(
                  icon: const Icon(Icons.pause, color: Colors.white, size: 48.0),
                  onPressed: () {
                    (game as BrickBreaker).playState = PlayState.paused;
                  },
                ),
              ),
            ),
            'mute': (context, game) => Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: IconButton(
                  icon: Icon(
                    (game as BrickBreaker).isMuted ? Icons.volume_off : Icons.volume_up,
                    color: Colors.white,
                    size: 48.0,
                  ),
                  onPressed: () {
                    (game as BrickBreaker).isMuted = !(game as BrickBreaker).isMuted;
                    if ((game as BrickBreaker).isMuted) {
                      FlameAudio.bgm.pause();
                    } else {
                      FlameAudio.bgm.resume();
                    }
                  },
                ),
              ),
            ),
            'resume': (context, game) => Center(
              child: ElevatedButton(
                onPressed: () {
                  (game as BrickBreaker).resume();
                },
                child: const Text('Resume'),
              ),
            ),
            PlayState.welcome.name: (context, game) => Center(
              child: Text(
                'TAP TO START',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            PlayState.gameOver.name: (context, game) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'GAME OVER',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      final gameAsBrickBreaker = game! as BrickBreaker;
                      gameAsBrickBreaker.playState = PlayState.welcome;
                    },
                    child: const Text('Play Again'),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      final gameAsBrickBreaker = game! as BrickBreaker;
                      gameAsBrickBreaker.playState = PlayState.leaderboard;
                    },
                    child: const Text('Leaderboard'),
                  ),
                ],
              ),
            ),
            PlayState.leaderboard.name: (context, game) => Leaderboard(game: game as BrickBreaker),
            PlayState.won.name: (context, game) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'YOU WON!!!',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      (game as BrickBreaker).playState = PlayState.welcome;
                    },
                    child: const Text('Play Again'),
                  ),
                ],
              ),
            ),
            PlayState.nameInput.name: (context, game) => NameInputDialog(
              onNameSubmitted: (name) {
                (game as BrickBreaker).playerName = name;
                game.startGame();
              },
            ),
          },
        ),
      ),
    );
  }
}