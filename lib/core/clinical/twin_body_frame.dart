import 'package:flutter/material.dart';

/// Normalized 0–1 anchors across the full twin viewport (full-body framing).
abstract final class TwinBodyFrame {
  static Offset anchor(double vx, double vy, Size size) {
    return Offset(
      vx.clamp(0.0, 1.0) * size.width,
      vy.clamp(0.0, 1.0) * size.height,
    );
  }
}
