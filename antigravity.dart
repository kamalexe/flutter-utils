import 'dart:math';
import 'package:flutter/material.dart';

class GravityParticle {
  GravityParticle({
    required this.position,
    required this.original,
    required this.z,
    required this.speed,
    required this.time,
    required this.radiusOffset,
    required this.size,
  });

  Offset position;
  Offset original;

  double z;
  double speed;
  double time;

  double radiusOffset;
  double size;
}

enum ParticleShape { circle, square, capsule, diamond }

class Antigravity extends StatefulWidget {
  const Antigravity({
    super.key,
    this.count = 300,
    this.magnetRadius = 150,
    this.ringRadius = 120,
    this.waveSpeed = .4,
    this.waveAmplitude = 15,
    this.particleSize = 3,
    this.lerpSpeed = .08,
    this.color = const Color(0xffFF9FFC),
    this.autoAnimate = true,
    this.particleVariance = 1,
    this.rotationSpeed = 0,
    this.depthFactor = 1,
    this.pulseSpeed = 3,
    this.fieldStrength = 10,
    this.shape = ParticleShape.capsule,
  });

  final int count;
  final double magnetRadius;
  final double ringRadius;
  final double waveSpeed;
  final double waveAmplitude;
  final double particleSize;
  final double lerpSpeed;
  final Color color;
  final bool autoAnimate;
  final double particleVariance;
  final double rotationSpeed;
  final double depthFactor;
  final double pulseSpeed;
  final double fieldStrength;
  final ParticleShape shape;

  @override
  State<Antigravity> createState() => _AntigravityState();
}

class _AntigravityState extends State<Antigravity>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;

  final random = Random();

  final particles = <GravityParticle>[];

  Offset pointer = Offset.zero;
  Offset virtualPointer = Offset.zero;

  DateTime lastMove = DateTime.now();

  Size size = Size.zero;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(days: 1),
    )..addListener(update);

    controller.repeat();
  }

  void generateParticles(Size s) {
    if (particles.isNotEmpty) return;

    size = s;

    for (int i = 0; i < widget.count; i++) {
      final pos = Offset(
        random.nextDouble() * s.width,
        random.nextDouble() * s.height,
      );

      particles.add(
        GravityParticle(
          position: pos,
          original: pos,
          z: random.nextDouble() * 50 - 25,
          speed: .01 + random.nextDouble() * .01,
          time: random.nextDouble() * 100,
          radiusOffset: (random.nextDouble() - .5) * 10,
          size: .5 + random.nextDouble(),
        ),
      );
    }
  }

  void update() {
    final t = controller.lastElapsedDuration!.inMilliseconds / 1000;

    if (widget.autoAnimate &&
        DateTime.now().difference(lastMove).inSeconds > 2) {
      pointer = Offset(
        size.width / 2 + cos(t * .5) * size.width * .25,
        size.height / 2 + sin(t) * size.height * .25,
      );
    }

    virtualPointer += (pointer - virtualPointer) * .05;

    for (final p in particles) {
      p.time += p.speed;

      final dx = p.original.dx - virtualPointer.dx;
      final dy = p.original.dy - virtualPointer.dy;

      final dist = sqrt(dx * dx + dy * dy);

      Offset target = p.original;

      if (dist < widget.magnetRadius) {
        final angle = atan2(dy, dx) + t * widget.rotationSpeed;

        final wave =
            sin(p.time * widget.waveSpeed + angle) * widget.waveAmplitude;

        final radius = widget.ringRadius + wave + p.radiusOffset;

        target = Offset(
          virtualPointer.dx + radius * cos(angle),
          virtualPointer.dy + radius * sin(angle),
        );
      }

      p.position += (target - p.position) * widget.lerpSpeed;
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, c) {
        generateParticles(Size(c.maxWidth, c.maxHeight));

        return MouseRegion(
          onHover: (e) {
            lastMove = DateTime.now();

            pointer = e.localPosition;
          },
          child: GestureDetector(
            onPanUpdate: (d) {
              lastMove = DateTime.now();

              pointer = d.localPosition;
            },
            child: CustomPaint(
              painter: AntigravityPainter(
                particles: particles,
                color: widget.color,
                shape: widget.shape,
                particleSize: widget.particleSize,
                variance: widget.particleVariance,
                pulseSpeed: widget.pulseSpeed,
                time: controller.lastElapsedDuration!.inMilliseconds / 1000,
              ),
              size: Size.infinite,
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}

class AntigravityPainter extends CustomPainter {
  AntigravityPainter({
    required this.particles,
    required this.color,
    required this.shape,
    required this.particleSize,
    required this.variance,
    required this.pulseSpeed,
    required this.time,
  });

  final List<GravityParticle> particles;

  final Color color;

  final ParticleShape shape;

  final double particleSize;

  final double variance;

  final double pulseSpeed;

  final double time;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    for (final p in particles) {
      final pulse = 1 + sin(p.time * pulseSpeed) * .2 * variance;

      final s = p.size * particleSize * pulse;

      switch (shape) {
        case ParticleShape.circle:
          canvas.drawCircle(p.position, s, paint);

          break;

        case ParticleShape.square:
          canvas.drawRect(
            Rect.fromCenter(center: p.position, width: s * 2, height: s * 2),
            paint,
          );

          break;

        case ParticleShape.capsule:
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: p.position,
                width: s * 1.2,
                height: s * 3,
              ),
              Radius.circular(s),
            ),
            paint,
          );

          break;

        case ParticleShape.diamond:
          final path = Path();

          path.moveTo(p.position.dx, p.position.dy - s);

          path.lineTo(p.position.dx + s, p.position.dy);

          path.lineTo(p.position.dx, p.position.dy + s);

          path.lineTo(p.position.dx - s, p.position.dy);

          path.close();

          canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/*
 use Case

   SizedBox(
                    height: 500,
                    child: Antigravity(
                      count: 350,
                      magnetRadius: 170,
                      ringRadius: 130,
                      waveAmplitude: 12,
                      waveSpeed: .5,
                      particleSize: 2.5,
                      particleVariance: 1,
                      rotationSpeed: .3,
                      pulseSpeed: 3,
                      color: context.colorScheme.primary,
                      autoAnimate: true,
                      shape: ParticleShape.circle,
                    ),
                  ),
 */
