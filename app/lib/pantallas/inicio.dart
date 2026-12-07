import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../main.dart';
import '../modelos.dart';
import '../simbolo.dart';
import '../tema.dart';
import 'compartido.dart';
import 'seccion_pantalla.dart';

class Inicio extends StatefulWidget {
  const Inicio({super.key});

  @override
  State<Inicio> createState() => _InicioState();
}

class _InicioState extends State<Inicio> {
  int pestana = 0;

  @override
  Widget build(BuildContext context) {
    final paxinas = [const _Capitulos(), const _Seccions(), const _Sobre()];
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        title: const Row(children: [Simbolo(tamano: 36), SizedBox(width: 10), Logotipo(tamano: 22)]),
      ),
      body: SafeArea(bottom: false, child: paxinas[pestana]),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const MiniReprodutor(),
          NavigationBar(
            selectedIndex: pestana,
            onDestinationSelected: (i) => setState(() => pestana = i),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.format_list_numbered_rounded), label: 'Capítulos'),
              NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Seccións'),
              NavigationDestination(icon: Icon(Icons.info_outline_rounded), label: 'Sobre'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Capitulos extends StatelessWidget {
  const _Capitulos();

  @override
  Widget build(BuildContext context) {
    final curso = context.curso;
    final r = context.reprodutor;
    final seguir = r.ultimaPendente;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        if (seguir != null) ...[
          _Seguir(pista: seguir),
          const SizedBox(height: 20),
        ],
        Text('Capítulos', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 4),
        Text('Uns 15 minutos cada un, coas seis seccións.', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 14),
        for (final c in curso.capitulos) ...[
          TarxetaCapitulo(capitulo: c),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _Seguir extends StatelessWidget {
  const _Seguir({required this.pista});

  final Pista pista;

  @override
  Widget build(BuildContext context) => Material(
        color: Cores.bandeira,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () {
            context.reprodutor.escoitar(pista);
            abrirReprodutor(context);
          },
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Seguir escoitando',
                    style: TextStyle(color: Color(0xFFFFE7A3), fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 6),
                Text(pista.titulo,
                    style: const TextStyle(fontFamily: fonteTitulos, fontSize: 26, color: Cores.branco, height: 1.1)),
                Text(pista.subtitulo, style: const TextStyle(color: Cores.ceo, fontSize: 15)),
              ],
            ),
          ),
        ),
      );
}

class _Seccions extends StatelessWidget {
  const _Seccions();

  @override
  Widget build(BuildContext context) {
    final curso = context.curso;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Text('Seccións', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 4),
        Text('Cada peza por separado, para ir ao choio.', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: MediaQuery.sizeOf(context).width > 600 ? 3 : 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.95,
          children: [
            for (final s in curso.seccions)
              Material(
                color: Cores.desdeHex(s.cor),
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => SeccionPantalla(seccion: s))),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Icon(iconasSeccion[s.id], size: 34, color: Cores.atlantico),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.nome,
                                style: const TextStyle(
                                    fontFamily: fonteTitulos, fontSize: 18, height: 1.15, color: Cores.atlantico)),
                            const SizedBox(height: 4),
                            Text('${s.pezas.length} audios', style: const TextStyle(fontSize: 15)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Sobre extends StatelessWidget {
  const _Sobre();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Text('Por que non facemos un curso de galego?', style: t.headlineMedium),
        const SizedBox(height: 12),
        Text('Dixo Borji. E todo comezou.', style: t.bodyLarge),
        const SizedBox(height: 12),
        Text(
          'Isto é Galego é un traballo de moitos meses feito integramente por persoas voluntarias de CUAC FM 103.4, '
          'que puxeron a súa creatividade, o seu esforzo e a súa ilusión no que pretende ser unha ferramenta útil '
          'para a nosa lingua propia.',
          style: t.bodyLarge,
        ),
        const SizedBox(height: 12),
        Text(
          'Agradecemos á Concellería de Mocidade e Normalización Lingüística do Concello da Coruña o seu interese '
          'e a súa colaboración.',
          style: t.bodyLarge,
        ),
        const SizedBox(height: 12),
        Text('Esperamos que vos divirtades escoitándoo tanto coma nós facéndoo. E se non, pois tamén. Seica.',
            style: t.bodyLarge),
        const SizedBox(height: 20),
        Text('Unha produción de CUAC FM · A Coruña\nLicenza Creative Commons BY-NC-SA 3.0', style: t.bodySmall),
        const SizedBox(height: 12),
        const _Ligazon(texto: 'Política de privacidade', url: 'https://istoegalego.org/privacidade.html'),
        const _Ligazon(texto: 'Aviso legal e condicións de uso', url: 'https://istoegalego.org/aviso-legal.html'),
        const _Ligazon(texto: 'CUAC FM', url: 'https://cuacfm.org'),
      ],
    );
  }
}

class _Ligazon extends StatelessWidget {
  const _Ligazon({required this.texto, required this.url});

  final String texto;
  final String url;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: const Size(48, 48),
            foregroundColor: Cores.bandeira,
            textStyle: const TextStyle(fontFamily: fonteTexto, fontSize: 17, fontWeight: FontWeight.w700),
          ),
          onPressed: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
          icon: const Icon(Icons.open_in_new_rounded, size: 20),
          label: Text(texto),
        ),
      );
}
