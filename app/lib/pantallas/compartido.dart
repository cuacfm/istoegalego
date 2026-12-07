import 'package:flutter/material.dart';

import '../main.dart';
import '../modelos.dart';
import '../reprodutor.dart';
import '../tema.dart';
import 'reprodutor_pantalla.dart';

const iconasSeccion = <String, IconData>{
  'adivina': Icons.help_outline_rounded,
  'galegotron': Icons.smart_toy_outlined,
  'outra-historia': Icons.menu_book_outlined,
  'infiltrados': Icons.theater_comedy_outlined,
  'isto-como-era': Icons.history_rounded,
  'rebeca-mckenna': Icons.mic_none_rounded,
};

/// Barra pequena do reprodutor que aparece enriba da navegación.
class MiniReprodutor extends StatelessWidget {
  const MiniReprodutor({super.key});

  @override
  Widget build(BuildContext context) {
    final r = context.reprodutor;
    final p = r.actual;
    if (p == null) return const SizedBox.shrink();
    return Material(
      color: Cores.atlantico,
      child: InkWell(
        onTap: () => abrirReprodutor(context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(p.titulo,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Cores.branco, fontWeight: FontWeight.w700, fontSize: 17)),
                    Text(r.erro ?? p.subtitulo,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Cores.ceo, fontSize: 15)),
                    const SizedBox(height: 6),
                    BarraProgreso(reprodutor: r, alto: 4),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              BotonPlay(tamano: 52),
            ],
          ),
        ),
      ),
    );
  }
}

class BarraProgreso extends StatelessWidget {
  const BarraProgreso({super.key, required this.reprodutor, this.alto = 6});

  final Reprodutor reprodutor;
  final double alto;

  @override
  Widget build(BuildContext context) => StreamBuilder<Duration>(
        stream: reprodutor.posicion,
        builder: (context, snap) {
          final d = reprodutor.duracion.inMilliseconds;
          final v = d == 0 ? 0.0 : ((snap.data ?? Duration.zero).inMilliseconds / d).clamp(0.0, 1.0);
          return ClipRRect(
            borderRadius: BorderRadius.circular(alto),
            child: LinearProgressIndicator(
              value: v,
              minHeight: alto,
              backgroundColor: Cores.atlantico3,
              valueColor: const AlwaysStoppedAnimation(Cores.millo),
            ),
          );
        },
      );
}

class BotonPlay extends StatelessWidget {
  const BotonPlay({super.key, this.tamano = 80});

  final double tamano;

  @override
  Widget build(BuildContext context) {
    final r = context.reprodutor;
    return SizedBox.square(
      dimension: tamano,
      child: IconButton.filled(
        style: IconButton.styleFrom(backgroundColor: Cores.millo, foregroundColor: Cores.atlantico),
        tooltip: r.sonando ? 'Pausar' : 'Reproducir',
        iconSize: tamano * 0.45,
        onPressed: r.actual == null ? null : r.alternar,
        icon: r.cargando && !r.sonando
            ? SizedBox.square(
                dimension: tamano * 0.35,
                child: const CircularProgressIndicator(strokeWidth: 3, color: Cores.atlantico))
            : Icon(r.sonando ? Icons.pause_rounded : Icons.play_arrow_rounded),
      ),
    );
  }
}

class TarxetaCapitulo extends StatelessWidget {
  const TarxetaCapitulo({super.key, required this.capitulo});

  final Capitulo capitulo;

  @override
  Widget build(BuildContext context) {
    final r = context.reprodutor;
    final pista = context.curso.pistaCapitulo(capitulo);
    final prog = r.progresoDe(pista.clave);
    final escoitado = prog?.rematado ?? false;
    final actual = r.actual?.clave == pista.clave;
    final meta = escoitado
        ? 'Escoitado'
        : (prog != null && prog.segundos > 5)
            ? 'Seguir en ${formatarTempo(Duration(seconds: prog.segundos))}'
            : 'Capítulo completo';
    return Material(
      color: Cores.branco,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          r.escoitar(pista);
          abrirReprodutor(context);
        },
        child: Container(
          constraints: const BoxConstraints(minHeight: 76),
          padding: const EdgeInsets.all(14),
          decoration: actual
              ? BoxDecoration(border: Border.all(color: Cores.bandeira, width: 3), borderRadius: BorderRadius.circular(18))
              : null,
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: escoitado ? Cores.bandeira : Cores.atlantico,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(capitulo.etiqueta,
                    style: TextStyle(
                        fontFamily: fonteTitulos, fontSize: 24, color: escoitado ? Cores.branco : Cores.millo)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(capitulo.titulo, style: Theme.of(context).textTheme.titleMedium),
                    Text(meta, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              Icon(actual && r.sonando ? Icons.graphic_eq_rounded : Icons.play_circle_outline_rounded,
                  color: Cores.atlantico, semanticLabel: 'Escoitar'),
            ],
          ),
        ),
      ),
    );
  }
}

void abrirReprodutor(BuildContext context) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ReprodutorPantalla(), fullscreenDialog: true));
}
