import 'package:flutter/material.dart';

/// Wavy header shown on the public screens.
class HeaderWidget extends StatelessWidget {
  final double height;

  const HeaderWidget({super.key, this.height = 180});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipPath(
            clipper: const _WaveClipper(0),
            child: ColoredBox(color: scheme.primary.withAlpha(80)),
          ),
          ClipPath(
            clipper: const _WaveClipper(30),
            child: ColoredBox(color: scheme.primary),
          ),
        ],
      ),
    );
  }
}

class _WaveClipper extends CustomClipper<Path> {
  final double lift;

  const _WaveClipper(this.lift);

  @override
  Path getClip(Size size) {
    final bottom = size.height - lift;
    return Path()
      ..lineTo(0, bottom - 30)
      ..quadraticBezierTo(
        size.width * 0.25,
        bottom,
        size.width * 0.5,
        bottom - 30,
      )
      ..quadraticBezierTo(
        size.width * 0.75,
        bottom - 60,
        size.width,
        bottom - 20,
      )
      ..lineTo(size.width, 0)
      ..close();
  }

  @override
  bool shouldReclip(_WaveClipper oldClipper) => oldClipper.lift != lift;
}
