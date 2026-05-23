import 'package:flutter/material.dart';

/// Paper palette. Black-and-white but never harsh #000/#FFF — both ends
/// are softened so the eye doesn't strain. One desaturated sage carries
/// the online-presence signal so it stays functional without color noise.
class AppPalette {
  AppPalette._();

  // Backgrounds: paper, not pure white
  static const paper = Color(0xFFF7F6F2);
  static const surface = Color(0xFFFFFFFF);
  static const paperDark = Color(0xFF15161A);
  static const surfaceDark = Color(0xFF1D1E22);

  // Ink: soft black, never #000
  static const ink = Color(0xFF1C1B1A);
  static const inkMuted = Color(0xFF6F6C68);
  static const inkLight = Color(0xFFA5A29D);

  // Ink on dark surfaces
  static const inkOnDark = Color(0xFFEDEAE3);
  static const inkOnDarkMuted = Color(0xFFB0ACA5);

  // Edges
  static const hairline = Color(0xFFE6E4DF);
  static const hairlineDark = Color(0xFF2C2D31);

  // Bubbles
  static const bubbleSelf = Color(0xFF1C1B1A); // dark ink, white text
  static const bubbleSelfText = Color(0xFFFFFFFF);
  static const bubbleOther = Color(0xFFF0EEE8); // paper card
  static const bubbleOtherDark = Color(0xFF26272B);

  // Functional micro-pops. All highly desaturated so they read as meaning,
  // not decoration.
  static const presence = Color(0xFF7DA88F); // online
  static const presenceIdle = Color(0xFFC9B98A); // idle
  static const ai = Color(0xFF6F7BA8); // anything from Pulse / AI
  static const aiSoft = Color(0xFFE8EAF3); // tinted fill for AI surfaces
  static const aiSoftDark = Color(0xFF2A2D38);
  static const decision = Color(0xFFB58A40); // pinned / "kept"
  static const decisionSoft = Color(0xFFF3EBD8);
  static const decisionSoftDark = Color(0xFF3A3325);

  // Soft shadow — short, gentle, never punchy
  static const softShadow = [
    BoxShadow(
      color: Color(0x0F1C1B1A),
      blurRadius: 18,
      offset: Offset(0, 6),
    ),
  ];
}
