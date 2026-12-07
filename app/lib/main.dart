import 'package:flutter/material.dart';

import 'modelos.dart';
import 'pantallas/inicio.dart';
import 'reprodutor.dart';
import 'tema.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final curso = await Curso.cargar();
  runApp(IstoEGalegoApp(curso: curso));
}

class IstoEGalegoApp extends StatefulWidget {
  const IstoEGalegoApp({super.key, required this.curso});

  final Curso curso;

  @override
  State<IstoEGalegoApp> createState() => _IstoEGalegoAppState();
}

class _IstoEGalegoAppState extends State<IstoEGalegoApp> {
  late final Reprodutor reprodutor = Reprodutor(widget.curso);

  @override
  void dispose() {
    reprodutor.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Contexto(
        curso: widget.curso,
        reprodutor: reprodutor,
        child: MaterialApp(
          title: 'Isto é Galego',
          debugShowCheckedModeBanner: false,
          theme: temaIstoEGalego(),
          home: const Inicio(),
        ),
      );
}

/// Dá acceso ao curso e ao reprodutor desde calquera pantalla, sen paquetes extra.
class Contexto extends InheritedNotifier<Reprodutor> {
  const Contexto({super.key, required this.curso, required Reprodutor reprodutor, required super.child})
      : super(notifier: reprodutor);

  final Curso curso;

  static Contexto of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<Contexto>()!;
}

extension AccesoContexto on BuildContext {
  Curso get curso => Contexto.of(this).curso;
  Reprodutor get reprodutor => Contexto.of(this).notifier!;
}
