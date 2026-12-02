import 'dart:math' as math;

typedef Lab = ({double l, double a, double b});

double _linear(int channel) {
  final value = channel / 255;
  return value <= 0.04045
      ? value / 12.92
      : math.pow((value + 0.055) / 1.055, 2.4).toDouble();
}

double _curve(double value) => value > 216 / 24389
    ? math.pow(value, 1 / 3).toDouble()
    : (24389 / 27 * value + 16) / 116;

Lab rgbToLab(int red, int green, int blue) {
  final r = _linear(red);
  final g = _linear(green);
  final b = _linear(blue);
  final x = _curve((0.4124564 * r + 0.3575761 * g + 0.1804375 * b) / 0.95047);
  final y = _curve(0.2126729 * r + 0.7151522 * g + 0.0721750 * b);
  final z = _curve((0.0193339 * r + 0.1191920 * g + 0.9503041 * b) / 1.08883);
  return (l: 116 * y - 16, a: 500 * (x - y), b: 200 * (y - z));
}

double deltaE76Squared(Lab first, Lab second) {
  final dl = first.l - second.l;
  final da = first.a - second.a;
  final db = first.b - second.b;
  return dl * dl + da * da + db * db;
}

double deltaE76(Lab first, Lab second) =>
    math.sqrt(deltaE76Squared(first, second));
