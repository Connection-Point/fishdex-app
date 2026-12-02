import 'dart:math' as math;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// The FishDex logo, assembled from layer SVGs drawn on one 1190×512 canvas
/// (assets/logo/*.svg, generated from branding/fishdex-logo).
///
/// [progress] 0 → 1 plays the intro: cards fly in, scan corners snap on, the scan line
/// sweeps, the fish appears, the sparkle pops, then "FishDex" slides in. At 1 it is the
/// finished logo, so `FishDexLogo()` is also the static logo.
class FishDexLogo extends StatelessWidget {
  const FishDexLogo({super.key, this.progress = 1, this.width = 320});

  final double progress;
  final double width;

  static const _w = 1190.0;
  static const _h = 512.0;

  /// Pivots in canvas units.
  static const _cardPivot = Offset(256, 246);

  @override
  Widget build(BuildContext context) {
    final t = progress.clamp(0.0, 1.0);
    final s = width / _w; // canvas → logical pixels

    double seg(double a, double b, [Curve curve = Curves.easeOut]) => curve.transform(((t - a) / (b - a)).clamp(0.0, 1.0));
    double lerp(double a, double b, double x) => a + (b - a) * x;

    // Timeline (fractions of the whole intro).
    final cardIn = seg(0.0, 0.28, Curves.easeOutBack);
    final backIn = seg(0.0, 0.30, Curves.easeOutBack);
    final cardFade = seg(0.0, 0.12);
    final backFade = seg(0.0, 0.18);
    final brackets = seg(0.26, 0.36, Curves.easeOutCubic);
    final scan = seg(0.36, 0.54, Curves.easeInOut);
    final scanOpacity = t < 0.36 ? 0.0 : (t < 0.40 ? seg(0.36, 0.40) : 1 - seg(0.50, 0.58));
    final fishIn = seg(0.44, 0.58);
    final fishScale = t < 0.58 ? lerp(0.85, 1.06, fishIn) : lerp(1.06, 1.0, seg(0.58, 0.66));
    final sparkleIn = seg(0.62, 0.72, Curves.easeOutBack);
    final sparkleScale = t < 0.72 ? lerp(0, 1.3, sparkleIn) : lerp(1.3, 1.0, seg(0.72, 0.80));
    final halo = t < 0.70 ? seg(0.55, 0.70) : lerp(1, 0.6, seg(0.70, 1.0));
    final word = seg(0.66, 0.82, Curves.easeOutCubic);
    final dex = seg(0.69, 0.85, Curves.easeOutCubic);
    // Emblem starts centred (canvas centre 595 vs emblem centre 256), slides left as the name arrives.
    final centre = (1 - seg(0.60, 0.80, Curves.easeInOutCubic)) * (_w / 2 - 256);

    Widget layer(
      String name, {
      double opacity = 1,
      Offset pivot = Offset.zero,
      double scale = 1,
      double rotate = 0,
      Offset shift = Offset.zero,
    }) {
      if (opacity <= 0.001) return const SizedBox.shrink();
      return Positioned.fill(
        child: Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: Transform(
            // Pivot is in canvas units; convert to this widget's pixels.
            origin: pivot * s,
            transform: Matrix4.identity()
              ..translateByDouble(shift.dx * s, shift.dy * s, 0, 1)
              ..rotateZ(rotate * math.pi / 180)
              ..scaleByDouble(scale, scale, 1, 1),
            child: SvgPicture.asset('assets/logo/$name.svg', width: width, height: width * _h / _w, fit: BoxFit.fill),
          ),
        ),
      );
    }

    Widget bracket(String name, Offset corner) => layer(name, opacity: brackets, pivot: corner, scale: lerp(1.8, 1, brackets));

    return Semantics(
      label: 'FishDex',
      image: true,
      child: SizedBox(
        width: width,
        height: width * _h / _w,
        child: Transform.translate(
          offset: Offset(centre * s, 0),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              layer('halo', opacity: halo),
              layer('card_back', opacity: backFade, pivot: _cardPivot, scale: lerp(0.6, 1, backIn), rotate: lerp(0, 9, backIn)),
              // Everything on the main card turns with it.
              Positioned.fill(
                child: Opacity(
                  opacity: cardFade,
                  child: Transform(
                    origin: _cardPivot * s,
                    transform: Matrix4.identity()
                      ..rotateZ(lerp(0, -7, cardIn) * math.pi / 180)
                      ..scaleByDouble(lerp(0.6, 1, cardIn), lerp(0.6, 1, cardIn), 1, 1),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        layer('card_face'),
                        bracket('bracket_tl', const Offset(182, 150)),
                        bracket('bracket_tr', const Offset(330, 150)),
                        bracket('bracket_bl', const Offset(182, 338)),
                        bracket('bracket_br', const Offset(330, 338)),
                        layer('fish', opacity: fishIn, pivot: const Offset(256, 244), scale: fishScale),
                        layer('scan_line', opacity: scanOpacity, shift: Offset(0, lerp(-80, 80, scan))),
                        layer(
                          'sparkle',
                          opacity: sparkleIn,
                          pivot: const Offset(330, 120),
                          scale: sparkleScale,
                          rotate: lerp(-90, 0, sparkleIn),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              layer('word_fish', opacity: word, shift: Offset(lerp(-24, 0, word), 0)),
              layer('word_dex', opacity: dex, shift: Offset(lerp(-24, 0, dex), 0)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Plays the logo intro once, then calls [onFinished]. Tap to skip.
/// With the OS "reduce motion" setting on, shows the finished logo straight away.
class LogoIntro extends StatefulWidget {
  const LogoIntro({super.key, required this.onFinished, this.duration = const Duration(milliseconds: 2700)});

  final VoidCallback onFinished;
  final Duration duration;

  @override
  State<LogoIntro> createState() => _LogoIntroState();
}

class _LogoIntroState extends State<LogoIntro> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.duration);
  bool _started = false;
  bool _finished = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) {
      _c.value = 1;
      Future.delayed(const Duration(milliseconds: 400), _finish);
    } else {
      _c.forward().whenComplete(() => Future.delayed(const Duration(milliseconds: 250), _finish));
    }
  }

  void _finish() {
    if (_finished || !mounted) return;
    _finished = true;
    widget.onFinished();
  }

  void _skip() {
    _c.value = 1;
    _finish();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    key: const Key('intro.skip'),
    behavior: HitTestBehavior.opaque,
    onTap: _skip,
    child: Center(
      child: LayoutBuilder(
        builder: (context, box) => AnimatedBuilder(
          animation: _c,
          builder: (_, _) => FishDexLogo(progress: _c.value, width: math.min(box.maxWidth * 0.86, 520)),
        ),
      ),
    ),
  );
}
