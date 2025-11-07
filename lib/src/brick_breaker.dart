import 'dart:async';
import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flame_audio/flame_audio.dart';

import 'components/components.dart';
import 'components/score_text.dart';
import 'config.dart';

enum PlayState {
  welcome,
  playing,
  gameOver,
  won,
  nameInput,
  leaderboard,
  paused,
}

class BrickBreaker extends FlameGame
    with HasCollisionDetection, KeyboardEvents, TapCallbacks {
  BrickBreaker()
    : super(
        camera: CameraComponent.withFixedResolution(
          width: gameWidth,
          height: gameHeight,
        ),
      );

  final rand = math.Random();
  double get width => size.x;
  double get height => size.y;

  int score = 0;
  late String playerName;
  late PlayState _playState;
  PlayState get playState => _playState;
  bool isMuted = false;

  set playState(PlayState playState) {
    _playState = playState;
    switch (playState) {
      case PlayState.welcome:
        overlays.clear();
        if (score > 0) {
          saveScore();
        }
        overlays.add('welcome');
        break;
      case PlayState.gameOver:
        overlays.clear();
        if (score > 0) {
          saveScore();
        }
        if (!isMuted) {
          FlameAudio.bgm.stop();
          FlameAudio.play('game_over.mp3');
        }
        overlays.add('gameOver');
        break;
      case PlayState.won:
        overlays.clear();
        if (!isMuted) {
          FlameAudio.bgm.stop();
        }
        overlays.add('won');
        break;
      case PlayState.playing:
        overlays.clear();
        if (!isMuted) {
          FlameAudio.bgm.play('background_music.mp3');
        }
        overlays.add('pause');
        overlays.add('mute');
        break;
      case PlayState.paused:
        overlays.clear();
        paused = true;
        if (!isMuted) {
          FlameAudio.bgm.pause();
        }
        overlays.add('resume');
        break;
      case PlayState.nameInput:
      case PlayState.leaderboard:
        overlays.clear();
        overlays.add(playState.name);
        break;
    }
  }

  void resume() {
    paused = false;
    if (!isMuted) {
      FlameAudio.bgm.resume();
    }
    playState = PlayState.playing;
  }

  Future<void> saveScore() async {
    final response = await Supabase.instance.client
        .from('scores')
        .select('score')
        .eq('username', playerName)
        .maybeSingle();

    if (response != null) {
      final existingScore = response['score'] as int;
      if (score > existingScore) {
        await Supabase.instance.client
            .from('scores')
            .update({'score': score})
            .eq('username', playerName);
      }
    } else {
      await Supabase.instance.client.from('scores').insert([
        {'username': playerName, 'score': score},
      ]);
    }
  }

  void startGame() {
    playState = PlayState.playing;
    score = 0;
    world.removeAll(world.children.query<Ball>());
    world.removeAll(world.children.query<Bat>());
    world.removeAll(world.children.query<Brick>());
    world.add(ScoreText());

    world.add(
      Ball(
        difficultyModifier: difficultyModifier,
        radius: ballRadius,
        position: size / 2,
        velocity: Vector2(
          (rand.nextDouble() - 0.5) * width,
          height * 0.2,
        ).normalized()..scale(height / 4),
      ),
    );

    world.add(
      Bat(
        size: Vector2(batWidth, batHeight),
        cornerRadius: const Radius.circular(ballRadius / 2),
        position: Vector2(width / 2, height * 0.95),
      ),
    );

    world.addAll([
      for (var i = 0; i < brickColors.length; i++)
        for (var j = 1; j <= 5; j++)
          Brick(
            position: Vector2(
              (i + 0.5) * brickWidth + (i + 1) * brickGutter,
              (j + 2.0) * brickHeight + j * brickGutter,
            ),
            color: brickColors[i],
            row: j,
          ),
    ]);
  }

  @override
  void onTapDown(TapDownEvent event) {
    super.onTapDown(event);
    if (playState == PlayState.welcome && event.localPosition.y < size.y / 2) {
      playState = PlayState.nameInput;
    }
  }

  @override
  FutureOr<void> onLoad() async {
    super.onLoad();

    camera.viewfinder.anchor = Anchor.topLeft;

    world.add(PlayArea());
    playState = PlayState.welcome;

    await FlameAudio.audioCache.loadAll([
      'background_music.mp3',
      'game_over.mp3',
    ]);
  }

  @override
  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    super.onKeyEvent(event, keysPressed);
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowLeft:
        world.children.query<Bat>().first.moveBy(-batStep);
        break;
      case LogicalKeyboardKey.arrowRight:
        world.children.query<Bat>().first.moveBy(batStep);
        break;
      case LogicalKeyboardKey.space:
      case LogicalKeyboardKey.enter:
        if (playState == PlayState.welcome) {
          playState = PlayState.nameInput;
        }
        break;
    }
    return KeyEventResult.handled;
  }

  @override
  Color backgroundColor() => const Color.fromARGB(255, 36, 5, 65);
}
