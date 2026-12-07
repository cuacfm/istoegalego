import 'package:flutter/material.dart';

import 'tema.dart';

/// O símbolo de Isto é Galego (bocadillo coa "é"), debuxado sen SVG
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
    final trazo = Paint()
      ..color = letra
      ..style = PaintingStyle.stroke
      ..strokeWidth = 11
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final e = Path()
      ..moveTo(37, 66)
      ..lineTo(83, 66)
      ..arcToPoint(const Offset(76, 82), radius: const Radius.circular(23), largeArc: true, clockwise: false);
    canvas.drawPath(e, trazo);
    canvas.drawLine(const Offset(55, 30), const Offset(68, 16), trazo..color = acento..strokeWidth = 10);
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
