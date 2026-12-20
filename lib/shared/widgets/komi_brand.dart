import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Logotipo do Komi: o livro (SVG) + "KOMI" em branco com contorno preto, como
/// no desenho. O texto é desenhado pelo Flutter porque o flutter_svg não
/// renderiza `<text>`.
class KomiLogo extends StatelessWidget {
  const KomiLogo({super.key, this.height = 30});
  final double height;

  @override
  Widget build(BuildContext context) {
    final size = height * 0.66;
    TextStyle style(Paint? foreground) => TextStyle(
      fontSize: size,
      fontWeight: FontWeight.w900,
      letterSpacing: 1,
      foreground: foreground,
      color: foreground == null ? Colors.white : null,
    );
    return Semantics(
      label: 'Komi',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset('assets/icons/logo_komi_mark.svg', height: height),
            SizedBox(width: height * 0.25),
            Stack(
              children: [
                Text(
                  'KOMI',
                  style: style(
                    Paint()
                      ..style = PaintingStyle.stroke
                      ..strokeWidth = size * 0.18
                      ..color = const Color(0xFF111111),
                  ),
                ),
                Text('KOMI', style: style(null)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Selo de capa com o fundo desenhado (SVG) e o texto do Flutter por cima.
class KomiBadge extends StatelessWidget {
  const KomiBadge({
    super.key,
    required this.asset,
    required this.text,
    this.width = 38,
  });
  final String asset;
  final String text;
  final double width;

  @override
  Widget build(BuildContext context) {
    final h = width * 18 / 42;
    return Semantics(
      label: text,
      child: ExcludeSemantics(
        child: SizedBox(
          width: width,
          height: h,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SvgPicture.asset(asset, width: width, height: h),
              Text(
                text,
                style: TextStyle(
                  fontSize: h * 0.5,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
