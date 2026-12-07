import 'package:flutter/material.dart';

import '../main.dart';
import '../reprodutor.dart';
import '../simbolo.dart';
import '../tema.dart';
import 'compartido.dart';

class ReprodutorPantalla extends StatelessWidget {
  const ReprodutorPantalla({super.key});

  @override
  Widget build(BuildContext context) {
    final r = context.reprodutor;
    final p = r.actual;
    final seccion = p == null ? null : context.curso.seccionDe(p);
    final corArte = seccion != null ? Cores.desdeHex(seccion.cor) : Cores.bandeira;
    return Scaffold(
      backgroundColor: Cores.atlantico,
      appBar: AppBar(
        backgroundColor: Cores.atlantico,
        foregroundColor: Cores.branco,
        leading: IconButton(
          tooltip: 'Pechar',
          icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 32),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: p == null
            ? const SizedBox.shrink()
            : LayoutBuilder(
                builder: (context, c) => SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AspectRatio(
                        aspectRatio: 1.3,
                        child: Container(
                          decoration: BoxDecoration(color: corArte, borderRadius: BorderRadius.circular(28)),
                          padding: const EdgeInsets.all(22),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              seccion != null
                                  ? Icon(iconasSeccion[seccion.id], size: 52, color: Cores.atlantico)
                                  : const Simbolo(tamano: 64, fondo: Cores.branco, letra: Cores.bandeira),
                              Text(
                                seccion?.nome ?? 'isto é galego',
                                style: TextStyle(
                                    fontFamily: fonteTitulos,
                                    fontSize: 36,
                                    height: 1.05,
                                    color: seccion != null ? Cores.atlantico : Cores.branco),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(p.subtitulo,
                          style: const TextStyle(color: Color(0xFFFFE7A3), fontWeight: FontWeight.w700, fontSize: 16)),
                      Text(p.titulo,
                          style: const TextStyle(fontFamily: fonteTitulos, fontSize: 30, height: 1.15, color: Cores.branco)),
                      if (r.erro != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(r.erro!, style: const TextStyle(color: Color(0xFFFFD3C2), fontSize: 16)),
                        ),
                      const SizedBox(height: 20),
                      _Posicion(reprodutor: r),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Cores.branco,
                              side: const BorderSide(color: Cores.ceo, width: 2),
                              minimumSize: const Size(64, 48),
                              shape: const StadiumBorder(),
                            ),
                            onPressed: r.seguinteVelocidade,
                            child: Text(
                              '${r.velocidade.toString().replaceAll('.0', '').replaceAll('.', ',')}×',
                              semanticsLabel: 'Velocidade ${r.velocidade}',
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                            ),
                          ),
                          _Salto(icona: Icons.fast_rewind_rounded, texto: 'Atrasar 15 segundos', onPressed: () => r.saltar(-15)),
                          const BotonPlay(tamano: 84),
                          _Salto(icona: Icons.fast_forward_rounded, texto: 'Adiantar 15 segundos', onPressed: () => r.saltar(15)),
                          const SizedBox(width: 64),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

class _Salto extends StatelessWidget {
  const _Salto({required this.icona, required this.texto, required this.onPressed});

  final IconData icona;
  final String texto;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton.filled(
        style: IconButton.styleFrom(backgroundColor: Cores.atlantico2, foregroundColor: Cores.branco, minimumSize: const Size(56, 56)),
        tooltip: texto,
        iconSize: 28,
        onPressed: onPressed,
        icon: Icon(icona),
      );
}

class _Posicion extends StatefulWidget {
  const _Posicion({required this.reprodutor});

  final Reprodutor reprodutor;

  @override
  State<_Posicion> createState() => _PosicionState();
}

class _PosicionState extends State<_Posicion> {
  double? arrastre;

  @override
  Widget build(BuildContext context) => StreamBuilder<Duration>(
        stream: widget.reprodutor.posicion,
        builder: (context, snap) {
          final total = widget.reprodutor.duracion;
          final maxMs = total.inMilliseconds.toDouble();
          final pos = (snap.data ?? Duration.zero).inMilliseconds.toDouble().clamp(0.0, maxMs > 0 ? maxMs : 0.0);
          final valor = arrastre ?? pos;
          return Column(
            children: [
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: Cores.millo,
                  inactiveTrackColor: Cores.atlantico3,
                  thumbColor: Cores.millo,
                  trackHeight: 6,
                  overlayColor: Cores.millo.withValues(alpha: 0.2),
                ),
                child: Slider(
                  value: maxMs > 0 ? valor.clamp(0.0, maxMs) : 0,
                  max: maxMs > 0 ? maxMs : 1,
                  semanticFormatterCallback: (v) => formatarTempo(Duration(milliseconds: v.round())),
                  onChanged: maxMs > 0 ? (v) => setState(() => arrastre = v) : null,
                  onChangeEnd: (v) {
                    widget.reprodutor.ir(Duration(milliseconds: v.round()));
                    setState(() => arrastre = null);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(formatarTempo(Duration(milliseconds: valor.round())),
                        style: const TextStyle(color: Cores.ceo, fontSize: 15)),
                    Text(formatarTempo(total), style: const TextStyle(color: Cores.ceo, fontSize: 15)),
                  ],
                ),
              ),
            ],
          );
        },
      );
}
