import 'package:flutter/material.dart';

class Particle {
  double x, y, vx, vy, size, rotation;
  Color color;

  Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.size,
    required this.color,
    required this.rotation,
  });

  void update() {
    x += vx;
    y += vy;
    vy += 0.001;
    rotation += 2; 
  }
}
