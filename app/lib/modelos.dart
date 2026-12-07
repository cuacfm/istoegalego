import 'dart:convert';

import 'package:flutter/services.dart';

/// Unha pista de audio: un capítulo enteiro ou unha peza dunha sección.
class Pista {
  Pista({
    required this.clave,
    required this.titulo,
    required this.subtitulo,
    required this.mp3,
    this.pista,
    this.solucion,
  });

  /// "c:3" para capítulos, "s:galegotron:2" para pezas de sección.
  final String clave;
  final String titulo;
  final String subtitulo;
  final String mp3;
  final String? pista;
  final String? solucion;
}

class Capitulo {
  Capitulo({required this.id, required this.numero, required this.titulo, required this.mp3});

  factory Capitulo.desdeJson(Map<String, dynamic> j) =>
      Capitulo(id: j['id'], numero: j['numero'], titulo: j['titulo'], mp3: j['mp3']);

  final String id;
  final int numero;
  final String titulo;
  final String mp3;

  String get etiqueta => id == 'extra' ? '+' : '$numero';
}

class Seccion {
  Seccion({required this.id, required this.nome, required this.descricion, required this.cor, required this.pezas});

  factory Seccion.desdeJson(Map<String, dynamic> j) {
    final nome = j['nome'] as String;
    final id = j['id'] as String;
    return Seccion(
      id: id,
      nome: nome,
      descricion: j['descricion'],
      cor: j['cor'],
      pezas: (j['pezas'] as List)
          .map((p) => Pista(
                clave: 's:$id:${p['id']}',
                titulo: p['titulo'],
                subtitulo: nome,
                mp3: p['mp3'],
                pista: p['pista'],
                solucion: p['solucion'],
              ))
          .toList(),
    );
  }

  final String id;
  final String nome;
  final String descricion;
  final String cor;
  final List<Pista> pezas;
}

/// Onde está publicada a web (e, dentro dela, a carpeta audio/).
const servidorWeb = 'https://istoegalego.org/';

class Curso {
  Curso({required this.audioBase, required this.capitulos, required this.seccions});

  final String audioBase;
  final List<Capitulo> capitulos;
  final List<Seccion> seccions;

  /// Os mesmos datos que usa a web (web/datos/curso.json).
  static Future<Curso> cargar() async {
    final j = jsonDecode(await rootBundle.loadString('assets/datos/curso.json')) as Map<String, dynamic>;
    final base = j['audio_base'] as String;
    return Curso(
      // A web usa rutas relativas (audio/…); a app descárgaos da web publicada.
      audioBase: base.startsWith('http') ? base : '$servidorWeb$base',
      capitulos: (j['capitulos'] as List).map((c) => Capitulo.desdeJson(c)).toList(),
      seccions: (j['seccions'] as List).map((s) => Seccion.desdeJson(s)).toList(),
    );
  }

  Uri url(String ruta) => Uri.parse(audioBase + ruta.split('/').map(Uri.encodeComponent).join('/'));

  Pista pistaCapitulo(Capitulo c) =>
      Pista(clave: 'c:${c.id}', titulo: c.titulo, subtitulo: 'Isto é Galego', mp3: c.mp3);

  Pista? pistaPorClave(String clave) {
    final x = clave.split(':');
    if (x.first == 'c') {
      for (final c in capitulos) {
        if (c.id == x[1]) return pistaCapitulo(c);
      }
      return null;
    }
    for (final s in seccions) {
      if (s.id != x[1]) continue;
      for (final p in s.pezas) {
        if (p.clave == clave) return p;
      }
    }
    return null;
  }

  Seccion? seccionDe(Pista p) {
    for (final s in seccions) {
      if (p.clave.startsWith('s:${s.id}:')) return s;
    }
    return null;
  }
}
