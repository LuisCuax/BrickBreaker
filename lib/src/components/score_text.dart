import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../brick_breaker.dart';
import '../config.dart';

class ScoreText extends TextComponent with HasGameReference<BrickBreaker> {
  ScoreText()
    : super(
        text: 'Score: 0',
        anchor: Anchor.topCenter,
        position: Vector2(gameWidth / 2, 30),
        textRenderer: TextPaint(
          style: GoogleFonts.pressStart2p(
            fontSize: 24,
            color: const Color(0xff184e77),
          ),
        ),
      );

  @override
  void update(double dt) {
    super.update(dt);
    text = 'Score: ${game.score}';
  }
}
