import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'modelos.dart';

class Progreso {
  const Progreso({required this.segundos, required this.rematado});

  final int segundos;
  final bool rematado;

  Map<String, dynamic> aJson() => {'t': segundos, 'rematado': rematado};
  static Progreso desdeJson(Map<String, dynamic> j) =>
      Progreso(segundos: (j['t'] ?? 0) as int, rematado: (j['rematado'] ?? false) as bool);
}

/// Controla o audio e lembra por onde ía cada pista.
class Reprodutor extends ChangeNotifier {
  Reprodutor(this.curso) {
    _subs.add(_player.playerStateStream.listen((s) {
      if (s.processingState == ProcessingState.completed) {
        _gardar(rematado: true);
        _player.pause();
        _player.seek(Duration.zero);
      }
      notifyListeners();
    }));
    _subs.add(_player.positionStream.listen((_) {
      if (DateTime.now().difference(_ultimoGardado).inSeconds >= 5) _gardar();
    }));
    _subs.add(_player.durationStream.listen((_) => notifyListeners()));
    _cargarPreferencias();
  }

  static const _claveProgreso = 'ieg.progreso.v1';
  static const _claveUltimo = 'ieg.ultimo.v1';
  static const _claveVelocidade = 'ieg.velocidade.v1';
  static const velocidades = [1.0, 1.25, 1.5, 0.75];

  final Curso curso;
  final AudioPlayer _player = AudioPlayer();
  final List<StreamSubscription> _subs = [];
  SharedPreferences? _prefs;
  Map<String, Progreso> _progreso = {};
  DateTime _ultimoGardado = DateTime.fromMillisecondsSinceEpoch(0);

  Pista? actual;
  String? erro;

  bool get sonando => _player.playing;
  bool get cargando =>
      _player.processingState == ProcessingState.loading || _player.processingState == ProcessingState.buffering;
  double get velocidade => _player.speed;
  Stream<Duration> get posicion => _player.positionStream;
  Duration get duracion => _player.duration ?? Duration.zero;

  Progreso? progresoDe(String clave) => _progreso[clave];

  /// A última pista que quedou a medias, para "Seguir escoitando".
  Pista? get ultimaPendente {
    final clave = _prefs?.getString(_claveUltimo);
    if (clave == null) return null;
    final p = _progreso[clave];
    if (p != null && p.rematado) return null;
    return curso.pistaPorClave(clave);
  }

  Future<void> _cargarPreferencias() async {
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs!.getString(_claveProgreso);
    if (raw != null) {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      _progreso = m.map((k, v) => MapEntry(k, Progreso.desdeJson(v as Map<String, dynamic>)));
    }
    final v = _prefs!.getDouble(_claveVelocidade);
    if (v != null) await _player.setSpeed(v);
    notifyListeners();
  }

  Future<void> escoitar(Pista p) async {
    if (actual?.clave == p.clave) {
      if (!sonando) _player.play();
      return;
    }
    await _gardar();
    actual = p;
    erro = null;
    notifyListeners();
    try {
      await _player.setUrl(curso.url(p.mp3).toString());
      final gardado = _progreso[p.clave];
      if (gardado != null && !gardado.rematado && gardado.segundos > 5) {
        await _player.seek(Duration(seconds: gardado.segundos));
      }
      await _prefs?.setString(_claveUltimo, p.clave);
      _player.play();
    } catch (e) {
      erro = 'Non se puido cargar o audio. Comproba a conexión.';
      notifyListeners();
    }
  }

  void alternar() => sonando ? _player.pause().then((_) => _gardar()) : _player.play();

  Future<void> saltar(int segundos) async {
    final nova = _player.position + Duration(seconds: segundos);
    final max = duracion;
    await _player.seek(nova < Duration.zero ? Duration.zero : (max > Duration.zero && nova > max ? max : nova));
  }

  Future<void> ir(Duration d) => _player.seek(d);

  Future<void> seguinteVelocidade() async {
    final i = velocidades.indexOf(_player.speed);
    final v = velocidades[(i + 1) % velocidades.length];
    await _player.setSpeed(v);
    await _prefs?.setDouble(_claveVelocidade, v);
    notifyListeners();
  }

  Future<void> _gardar({bool rematado = false}) async {
    final p = actual;
    if (p == null) return;
    _ultimoGardado = DateTime.now();
    final antes = _progreso[p.clave];
    _progreso[p.clave] = Progreso(
      segundos: _player.position.inSeconds,
      rematado: rematado || (antes?.rematado ?? false),
    );
    await _prefs?.setString(_claveProgreso, jsonEncode(_progreso.map((k, v) => MapEntry(k, v.aJson()))));
    if (rematado) notifyListeners();
  }

  @override
  void dispose() {
    _gardar();
    for (final s in _subs) {
      s.cancel();
    }
    _player.dispose();
    super.dispose();
  }
}

String formatarTempo(Duration d) {
  final s = d.inSeconds;
  final h = s ~/ 3600, m = (s % 3600) ~/ 60, x = s % 60;
  final mm = h > 0 ? m.toString().padLeft(2, '0') : '$m';
  return '${h > 0 ? '$h:' : ''}$mm:${x.toString().padLeft(2, '0')}';
}
