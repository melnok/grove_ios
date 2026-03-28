abstract final class AppDurations {
  // ── Micro-interactions ────────────────────────────────────────────────
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 400);

  // ── Page transitions ──────────────────────────────────────────────────
  static const Duration pageTransition = Duration(milliseconds: 350);
  static const Duration tabSwitch = Duration(milliseconds: 300);

  // ── Animations ────────────────────────────────────────────────────────
  static const Duration particleBurst = Duration(milliseconds: 900);
  static const Duration counterTween = Duration(milliseconds: 600);
  static const Duration staggerItem = Duration(milliseconds: 80);
  static const Duration cardEntrance = Duration(milliseconds: 400);
  static const Duration shimmer = Duration(milliseconds: 1200);

  // ── Feedback ──────────────────────────────────────────────────────────
  static const Duration snackBar = Duration(seconds: 3);
  static const Duration pressScale = Duration(milliseconds: 100);
  static const Duration pressRelease = Duration(milliseconds: 200);
}
