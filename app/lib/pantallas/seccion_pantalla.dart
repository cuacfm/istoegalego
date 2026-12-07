import 'package:flutter/material.dart';

import '../main.dart';
import '../modelos.dart';
import '../tema.dart';
import 'compartido.dart';

class SeccionPantalla extends StatelessWidget {
  const SeccionPantalla({super.key, required this.seccion});

  final Seccion seccion;

  @override
  Widget build(BuildContext context) {
    final cor = Cores.desdeHex(seccion.cor);
    return Scaffold(
      appBar: AppBar(
          backgroundColor: cor,
          scrolledUnderElevation: 2,
          surfaceTintColor: Colors.transparent,
          title: Text(seccion.nome, style: const TextStyle(fontFamily: fonteTitulos, fontSize: 24))),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            color: cor,
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: Row(
              children: [
                Icon(iconasSeccion[seccion.id], size: 48, color: Cores.atlantico),
                const SizedBox(width: 16),
                Expanded(child: Text(seccion.descricion, style: Theme.of(context).textTheme.bodyLarge)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                for (final p in seccion.pezas) ...[
                  _Peza(pista: p),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: const SafeArea(top: false, child: MiniReprodutor()),
    );
  }
}

class _Peza extends StatefulWidget {
  const _Peza({required this.pista});

  final Pista pista;

  @override
  State<_Peza> createState() => _PezaState();
}

class _PezaState extends State<_Peza> {
  bool verSolucion = false;

  @override
  Widget build(BuildContext context) {
    final r = context.reprodutor;
    final p = widget.pista;
    final actual = r.actual?.clave == p.clave;
    final escoitado = r.progresoDe(p.clave)?.rematado ?? false;
    final sub = p.pista != null ? 'Pista: ${p.pista}' : (escoitado ? 'Escoitado' : null);
    return Material(
      color: Cores.branco,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: actual
            ? BoxDecoration(border: Border.all(color: Cores.atlantico, width: 3), borderRadius: BorderRadius.circular(16))
            : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              minVerticalPadding: 14,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              leading: CircleAvatar(
                backgroundColor: Cores.bretema,
                foregroundColor: Cores.atlantico,
                child: Icon(actual && r.sonando ? Icons.pause_rounded : Icons.play_arrow_rounded),
              ),
              title: Text(p.titulo, style: Theme.of(context).textTheme.titleMedium),
              subtitle: sub == null ? null : Text(sub, style: Theme.of(context).textTheme.bodySmall),
              onTap: () => actual ? r.alternar() : r.escoitar(p),
            ),
            if (p.solucion != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 16, 8),
                child: verSolucion
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(64, 0, 0, 8),
                        child: Text(p.solucion!,
                            style: const TextStyle(fontFamily: fonteTitulos, fontSize: 24, color: Cores.atlantico)),
                      )
                    : Padding(
                        padding: const EdgeInsets.only(left: 56),
                        child: TextButton(
                          onPressed: () => setState(() => verSolucion = true),
                          child: const Text('Ver a solución'),
                        ),
                      ),
              ),
          ],
        ),
      ),
    );
  }
}
