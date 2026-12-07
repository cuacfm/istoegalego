import 'package:flutter/material.dart';

import 'tema.dart';

/// O símbolo de Isto é Galego (bocadillo coa "é" de Vila Morena), debuxado sen SVG
/// para non engadir dependencias. Coordenadas do viewBox 0 0 120 120.
class Simbolo extends StatelessWidget {
  const Simbolo({
    super.key,
    this.tamano = 40,
    this.fondo = Cores.bandeira,
    this.letra = Cores.branco,
    this.acento = Cores.millo,
    this.conBocadillo = true,
  });

  final double tamano;
  final Color fondo;
  final Color letra;
  final Color acento;
  final bool conBocadillo;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: tamano,
        child: CustomPaint(painter: _PintorSimbolo(fondo, letra, acento, conBocadillo)),
      );
}

class _PintorSimbolo extends CustomPainter {
  _PintorSimbolo(this.fondo, this.letra, this.acento, this.conBocadillo);

  final Color fondo, letra, acento;
  final bool conBocadillo;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 120, size.height / 120);
    if (conBocadillo) {
      final f = Paint()..color = fondo;
      canvas.drawRRect(RRect.fromLTRBR(6, 4, 114, 104, const Radius.circular(30)), f);
      canvas.drawPath(Path()..moveTo(26, 96)..lineTo(18, 118)..lineTo(50, 100)..close(), f);
    }
    canvas.drawPath(_corpo, Paint()..color = letra);
    canvas.drawPath(_acento, Paint()..color = acento);
  }

  @override
  bool shouldRepaint(_PintorSimbolo o) => o.fondo != fondo || o.letra != letra || o.acento != acento;
}

/// O logotipo con Vila Morena, a letra do rótulo orixinal.
class Logotipo extends StatelessWidget {
  const Logotipo({super.key, this.tamano = 24, this.cor = Cores.atlantico, this.corE = Cores.bandeira});

  final double tamano;
  final Color cor;
  final Color corE;

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Isto é Galego',
        excludeSemantics: true,
        child: Text.rich(
          TextSpan(
            style: TextStyle(fontFamily: fonteTitulos, fontSize: tamano, color: cor, height: 1),
            children: [
              const TextSpan(text: 'isto '),
              TextSpan(text: 'é', style: TextStyle(color: corE)),
              const TextSpan(text: ' galego'),
            ],
          ),
        ),
      );
}

// Contornos da "é" de Vila Morena, xerados coa fonte (viewBox 0 0 120 120).
final _corpo = Path()
      ..moveTo(77.51, 82.82)
      ..lineTo(77.51, 92.00)
      ..lineTo(42.79, 92.00)
      ..lineTo(42.79, 82.82)
      ..close()
      ..moveTo(76.61, 49.98)
      ..lineTo(76.61, 49.98)
      ..lineTo(76.60, 49.98)
      ..quadraticBezierTo(76.08, 48.64, 75.41, 47.49)
      ..quadraticBezierTo(74.73, 46.38, 73.80, 45.25)
      ..quadraticBezierTo(68.69, 39.38, 60.78, 39.38)
      ..lineTo(60.78, 39.38)
      ..quadraticBezierTo(53.79, 39.38, 48.87, 44.15)
      ..quadraticBezierTo(45.86, 47.10, 44.69, 50.93)
      ..lineTo(67.74, 50.93)
      ..lineTo(67.74, 60.12)
      ..lineTo(44.69, 60.12)
      ..quadraticBezierTo(45.84, 63.97, 48.87, 66.91)
      ..quadraticBezierTo(53.79, 71.68, 60.78, 71.68)
      ..lineTo(60.78, 71.68)
      ..lineTo(60.78, 71.68)
      ..quadraticBezierTo(63.77, 71.68, 66.61, 70.66)
      ..quadraticBezierTo(67.56, 70.32, 68.78, 69.73)
      ..quadraticBezierTo(74.46, 66.75, 76.60, 61.07)
      ..lineTo(85.19, 64.24)
      ..quadraticBezierTo(81.85, 73.28, 73.01, 77.85)
      ..quadraticBezierTo(71.50, 78.66, 69.69, 79.30)
      ..quadraticBezierTo(65.35, 80.85, 60.78, 80.85)
      ..lineTo(60.78, 80.85)
      ..lineTo(60.78, 80.85)
      ..quadraticBezierTo(55.44, 80.85, 50.72, 78.87)
      ..quadraticBezierTo(46.00, 76.90, 42.49, 73.46)
      ..quadraticBezierTo(38.94, 70.01, 36.88, 65.40)
      ..quadraticBezierTo(34.81, 60.78, 34.81, 55.52)
      ..lineTo(34.81, 55.52)
      ..lineTo(34.81, 55.52)
      ..quadraticBezierTo(34.81, 50.29, 36.88, 45.67)
      ..quadraticBezierTo(38.94, 41.05, 42.49, 37.61)
      ..quadraticBezierTo(46.00, 34.17, 50.72, 32.18)
      ..quadraticBezierTo(55.44, 30.20, 60.78, 30.20)
      ..lineTo(60.78, 30.20)
      ..quadraticBezierTo(66.59, 30.20, 71.83, 32.64)
      ..quadraticBezierTo(77.06, 35.08, 80.70, 39.28)
      ..quadraticBezierTo(82.14, 40.94, 83.27, 42.81)
      ..quadraticBezierTo(84.42, 44.75, 85.19, 46.79)
      ..lineTo(81.51, 48.17)
      ..close();
final _acento = Path()
      ..moveTo(60.73, 27.17)
      ..lineTo(51.54, 27.17)
      ..lineTo(58.50, 16.00)
      ..lineTo(67.68, 16.00)
      ..close();
