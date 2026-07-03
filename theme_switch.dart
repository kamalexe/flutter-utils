import 'dart:math';
import 'dart:ui';

class ThemeSwitch extends StatefulWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const ThemeSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  State<ThemeSwitch> createState() => _ThemeSwitchState();
}

class _ThemeSwitchState extends State<ThemeSwitch>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
      value: widget.value ? 1 : 0,
    );
  }

  @override
  void didUpdateWidget(covariant ThemeSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.value) {
      controller.forward();
    } else {
      controller.reverse();
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => widget.onChanged(!widget.value),
      child: AnimatedBuilder(
        animation: controller,
        builder: (_, __) {
          final t = Curves.easeInOut.transform(controller.value);

          return Container(
            width: 92,
            height: 42,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Color.lerp(
                const Color(0xff3D7EAE),
                const Color(0xff1D1F2C),
                t,
              ),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Stack(
              children: [

                /// Stars
                Positioned.fill(
                  child: Opacity(
                    opacity: t,
                    child: const _Stars(),
                  ),
                ),

                /// Clouds
                Positioned(
                  left: -10,
                  bottom: lerpDouble(0, -45, t)!,
                  child: const _Clouds(),
                ),

                /// Thumb
                Align(
                  alignment:
                  Alignment.lerp(Alignment.centerLeft,
                      Alignment.centerRight, t)!,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color.lerp(
                        const Color(0xffECCA2F),
                        const Color(0xffC4C9D1),
                        t,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          blurRadius: 8,
                          color: Colors.black26,
                          offset: Offset(0, 3),
                        )
                      ],
                    ),
                    child: Stack(
                      children: [

                        /// Moon mask
                        Positioned.fill(
                          child: Transform.translate(
                            offset: Offset(20 * (1 - t), 0),
                            child: Opacity(
                              opacity: t,
                              child: Container(
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xffC4C9D1),
                                ),
                                child: Stack(
                                  children: const [
                                    _MoonSpot(10, 12, 7),
                                    _MoonSpot(20, 8, 4),
                                    _MoonSpot(17, 22, 3),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MoonSpot extends StatelessWidget {
  final double left;
  final double top;
  final double size;

  const _MoonSpot(this.left, this.top, this.size);

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      top: top,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: const Color(0xff959DB1),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class _Stars extends StatelessWidget {
  const _Stars();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _StarsPainter(),
    );
  }
}

class _StarsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white;

    final random = Random(1);

    for (int i = 0; i < 15; i++) {
      canvas.drawCircle(
        Offset(
          random.nextDouble() * size.width,
          random.nextDouble() * size.height,
        ),
        random.nextDouble() * 1.8 + 0.6,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Clouds extends StatelessWidget {
  const _Clouds();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(90, 35),
      painter: _CloudPainter(),
    );
  }
}

class _CloudPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xffF3FDFF);

    void circle(double x, double y, double r) {
      canvas.drawCircle(Offset(x, y), r, paint);
    }

    circle(20, 20, 12);
    circle(35, 15, 14);
    circle(52, 22, 11);
    circle(70, 18, 13);

    canvas.drawRRect(
      RRect.fromLTRBR(
        12,
        20,
        78,
        33,
        const Radius.circular(20),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
