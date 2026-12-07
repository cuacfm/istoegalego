# Isto é Galego

Curso de galego en audio, con humor, de CUAC FM 103.4 (A Coruña). Nova versión 2026: web e apps para Android e iOS coa mesma identidade.

## Capturas

### Web

<p>
  <img src="docs/capturas/web-escritorio.png" width="49%" alt="Web: portada con capítulos">
  <img src="docs/capturas/web-seccion.png" width="49%" alt="Web: sección Galegotrón">
</p>
<p>
  <img src="docs/capturas/web-movil.png" width="24%" alt="Web no móbil: portada">
</p>

### Android

<p>
  <img src="docs/capturas/android-inicio.png" width="24%" alt="Android: capítulos">
  <img src="docs/capturas/android-seccions.png" width="24%" alt="Android: seccións">
  <img src="docs/capturas/android-adivina.png" width="24%" alt="Android: sección Adiviña">
  <img src="docs/capturas/android-reprodutor.png" width="24%" alt="Android: reprodutor co capítulo 1">
</p>

### iOS

<p>
  <img src="docs/capturas/ios-inicio.png" width="24%" alt="iOS: capítulos">
  <img src="docs/capturas/ios-seccions.png" width="24%" alt="iOS: seccións">
  <img src="docs/capturas/ios-adivina.png" width="24%" alt="iOS: sección Adiviña">
  <img src="docs/capturas/ios-reprodutor.png" width="24%" alt="iOS: reprodutor co capítulo 1">
</p>

## Estrutura

```
web/            Web estática: só HTML, CSS e JavaScript, sen dependencias nin compilación
  index.html
  css/estilos.css
  js/app.js
  datos/curso.json   ← contido do curso (capítulos e seccións). Fonte única de verdade
  fontes/            Atkinson Hyperlegible Next (texto) e Vila Morena (logotipo e títulos)
  imaxes/            Símbolo, logotipo e icona
app/            App Flutter (Android e iOS)
  lib/               Código Dart
  assets/datos/curso.json   ← copia de web/datos/curso.json
  assets/fontes/
```

Os audios (MP3) están en `web/audio/`, coa mesma estrutura de rutas que tiña o servidor antigo (`audio/mp3/1.mp3`, `audio/secciones/…`). A web lese con rutas relativas; a app descárgaos de `https://istoegalego.org/audio/` (constante `servidorWeb` en `app/lib/modelos.dart`), así que funciona tanto co servidor antigo coma coa web nova publicada alí.

## Web

Non hai nada que instalar. Para probala en local abonda con calquera servidor estático, porque o navegador non deixa ler `curso.json` desde `file://`:

```sh
cd web
python3 -m http.server 8000
# abre http://localhost:8000
```

Para publicala, sobe o contido de `web/` tal cal (GitHub Pages, o servidor de CUAC FM…).

Cada capítulo e cada peza teñen o seu propio enderezo para compartir:
`#/capitulo/3`, `#/seccion/galegotron`, `#/seccion/galegotron/2`.

O reprodutor lembra por onde ía cada audio (en `localStorage`), permite cambiar a velocidade e saltar 15 segundos, e funciona cos controis multimedia do sistema.

## App (Flutter)

```sh
cd app
flutter create --platforms=android,ios --org com.cuacfm .   # só a primeira vez, xera android/ e ios/
flutter pub get
flutter run
```

Dependencias: `just_audio` (reprodución) e `shared_preferences` (lembrar o progreso).

Despois do `flutter create`:

- Android: engade `<uses-permission android:name="android.permission.INTERNET"/>` en `android/app/src/main/AndroidManifest.xml`. Para que actualice a app antiga en Google Play, o `applicationId` ten que ser `com.cuacfm.istoegalego.org`.
- iOS: o audio vai por HTTPS, así que non fai falta tocar `Info.plist`.

## Privacidade e aviso legal

`web/privacidade.html` e `web/aviso-legal.html`, enlazadas desde o pé da web e desde a pestana «Sobre» da app. As tendas piden a URL `https://istoegalego.org/privacidade.html`.

## Tendas

Todo o necesario para Google Play e App Store está en [`stores/`](stores/README.md).

## Actualizar o contido

Edita `web/datos/curso.json` e copia o ficheiro a `app/assets/datos/curso.json`.

## Identidade

- Cores: Atlántico `#0E2A47`, Bandeira `#0B63CE`, Millo `#FFC93C`, Brétema `#EEF3F8`, Lousa `#4A5B6E`, e unha cor clara por sección.
- Logotipo e títulos: Vila Morena (Rubén Prol / Ipanema Gráfica), a letra do rótulo orixinal. Non ten ¿ ¡ nin &.
- Texto: Atkinson Hyperlegible Next (SIL Open Font License), mínimo 18 px na web e 17 pt na app.

## Licenza

Os audios de Isto é Galego son unha produción de CUAC FM baixo licenza Creative Commons BY-NC-SA 3.0. O código está baixo a licenza que figura en `LICENSE`.
