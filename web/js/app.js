/* Isto é Galego · web
   JavaScript sen dependencias. Le datos/curso.json, debuxa as páxinas
   segundo o enderezo (#/capitulo/3, #/seccion/galegotron/2…) e controla o reprodutor. */
(function () {
  "use strict";

  var CURSO = null;
  var main = document.getElementById("contido");
  var audio = document.getElementById("audio");
  var CLAVE_PROGRESO = "ieg.progreso.v1";
  var CLAVE_VELOCIDADE = "ieg.velocidade.v1";
  var VELOCIDADES = [1, 1.25, 1.5, 0.75];

  var ICONAS = {
    "adivina": '<circle cx="12" cy="12" r="9"/><path d="M9.5 9a2.5 2.5 0 1 1 3.5 2.3c-.6.3-1 .9-1 1.6V14"/><path d="M12 17.5h.01"/>',
    "galegotron": '<rect x="5" y="8" width="14" height="11" rx="3"/><path d="M12 8V4"/><circle cx="12" cy="3.5" r="1"/><path d="M9.5 13h.01M14.5 13h.01M10 16.5h4"/>',
    "outra-historia": '<path d="M4 5.5A1.5 1.5 0 0 1 5.5 4H11v16H5.5A1.5 1.5 0 0 1 4 18.5z"/><path d="M20 5.5A1.5 1.5 0 0 0 18.5 4H13v16h5.5a1.5 1.5 0 0 0 1.5-1.5z"/>',
    "infiltrados": '<circle cx="7" cy="14" r="3.5"/><circle cx="17" cy="14" r="3.5"/><path d="M10.5 14h3M3 10l2-4M21 10l-2-4"/>',
    "isto-como-era": '<path d="M3 12a9 9 0 1 0 3-6.7"/><path d="M3 4v4h4"/><path d="M12 8v4l3 2"/>',
    "rebeca-mckenna": '<rect x="9" y="3" width="6" height="11" rx="3"/><path d="M5 11a7 7 0 0 0 14 0M12 18v3"/>'
  };
  var PLAY = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M7 4.5v15l13-7.5z"/></svg>';

  /* ---------- utilidades ---------- */
  function esc(t) {
    return String(t).replace(/[&<>"']/g, function (c) {
      return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c];
    });
  }
  function icona(id, extra) {
    return '<svg viewBox="0 0 24 24" aria-hidden="true"' + (extra || "") + ">" + (ICONAS[id] || "") + "</svg>";
  }
  function url(ruta) { return CURSO.audio_base + ruta.split("/").map(encodeURIComponent).join("/"); }
  function tempo(s) {
    if (!isFinite(s) || s < 0) s = 0;
    s = Math.floor(s);
    var h = Math.floor(s / 3600), m = Math.floor((s % 3600) / 60), x = s % 60;
    return (h ? h + ":" + String(m).padStart(2, "0") : m) + ":" + String(x).padStart(2, "0");
  }
  function ler(clave, def) {
    try { var v = localStorage.getItem(clave); return v ? JSON.parse(v) : def; } catch (e) { return def; }
  }
  function gardar(clave, v) { try { localStorage.setItem(clave, JSON.stringify(v)); } catch (e) { /* modo privado */ } }

  var progreso = ler(CLAVE_PROGRESO, {});
  function capitulo(id) { return CURSO.capitulos.find(function (c) { return c.id === id; }); }
  function seccion(id) { return CURSO.seccions.find(function (s) { return s.id === id; }); }

  /* ---------- páxinas ---------- */
  function tarxetaCapitulo(c) {
    var p = progreso["c:" + c.id];
    var meta = p && p.rematado ? "Escoitado" : p && p.t > 5 ? "Seguir en " + tempo(p.t) : "Capítulo completo";
    var num = c.id === "extra" ? "+" : c.numero;
    return '<li><a class="capitulo' + (p && p.rematado ? " capitulo--escoitado" : "") + '" href="#/capitulo/' + c.id + '">' +
      '<span class="capitulo__num" aria-hidden="true">' + num + "</span>" +
      '<span class="capitulo__texto"><span class="capitulo__titulo">' + esc(c.titulo) + "</span>" +
      '<span class="capitulo__meta">' + meta + "</span></span></a></li>";
  }
  function tarxetaSeccion(s) {
    return '<li><a class="seccion-tarxeta" style="--cor:' + s.cor + '" href="#/seccion/' + s.id + '">' +
      '<span class="seccion-tarxeta__cabeza"><span class="seccion-tarxeta__icona">' + icona(s.id) + "</span>" +
      '<span class="seccion-tarxeta__conta">' + s.pezas.length + " audios</span></span>" +
      '<span class="seccion-tarxeta__nome">' + esc(s.nome) + "</span>" +
      '<span class="seccion-tarxeta__desc">' + esc(s.descricion) + "</span>" +
      '<span class="seccion-tarxeta__ir" aria-hidden="true">Escoitar →</span></a></li>';
  }
  function listaCapitulos() {
    var normais = CURSO.capitulos.filter(function (c) { return c.id !== "extra"; });
    var extra = capitulo("extra");
    return '<ul class="grella">' + normais.map(tarxetaCapitulo).join("") + "</ul>" +
      (extra ? '<ul class="grella-extra">' + tarxetaCapitulo(extra).replace('class="capitulo', 'class="capitulo capitulo--extra') + "</ul>" : "");
  }
  function listaSeccions() { return '<ul class="grella grella--seccions">' + CURSO.seccions.map(tarxetaSeccion).join("") + "</ul>"; }

  var TENDAS = {
    android: { nome: "Android", tenda: "Google Play", url: "https://play.google.com/store/apps/details?id=com.cuacfm.istoegalego.org", esmarfon: "esmárfon" },
    iphone: { nome: "iPhone", tenda: "App Store", url: "https://apps.apple.com/es/app/isto-%C3%A9-galego/id553877905", esmarfon: "esmárfon da manzanita" }
  };
  function distintivo(t) {
    return '<a class="distintivo" href="' + t.url + '" rel="noopener"><span class="distintivo__pre">' +
      (t.tenda === "App Store" ? "Descárgao na" : "Dispoñible en") + '</span><span class="distintivo__tenda">' + t.tenda + "</span></a>";
  }
  function panelApp() {
    return '<aside class="panel-app" id="app" aria-labelledby="titulo-app"><h2 id="titulo-app">Lévao no peto</h2>' +
      "<p>É que estamos xa no século XXI. Agora todo o mundo vai co seu esmárfon polo mundo adiante e, claro, nós non podiamos ser menos.</p>" +
      '<div class="panel-app__botons">' + distintivo(TENDAS.android) + distintivo(TENDAS.iphone) + "</div>" +
      '<p class="panel-app__nota">É totalmente gratuíta, como o curso. <a href="#/app">Máis sobre a app</a></p></aside>';
  }
  function paxApp(foco) {
    var orde = foco === "iphone" ? ["iphone", "android"] : ["android", "iphone"];
    var tarxetas = orde.map(function (k) {
      var t = TENDAS[k];
      return '<article class="app-tarxeta" id="' + k + '"><h2>Dende ' + t.nome + "</h2>" +
        "<p>É que estamos xa no século XXI. Agora todo o mundo vai co seu " + t.esmarfon + " polo mundo adiante e, claro, nós non podiamos ser menos.</p>" +
        "<p>Fai clic no botón e descarga o aplicativo para " + t.nome + ". É totalmente gratuíto, como o curso.</p>" +
        distintivo(t) + "</article>";
    }).join("");
    return '<section class="envoltorio bloque"><div class="bloque__cabeza"><h1>Escoita o curso no móbil</h1>' +
      "<p>Os mesmos capítulos e seccións, no peto e sen custo ningún.</p></div>" +
      '<div class="apps">' + tarxetas + "</div></section>";
  }
  function textoSobre() {
    return '<div class="sobre__texto"><h2>“¿Por qué no hacemos un curso de gallego?”</h2>' +
      "<p>Dixo Borji. E todo comezou.</p>" +
      "<p>O resto das cuestións foron caendo polo seu propio peso: É útil e necesario un curso de galego na Galiza? Seremos capaces de facer a produción? Conseguiremos financiamento para facelo? É o lacón con grelos consubstancial á galeguidade? Por que se lle ocorreu a idea a un de Ibiza e non a un de Monforte? Tedes a resposta á maior parte destas preguntas nesta páxina web (a do lacón non, por evidente).</p>" +
      "<p>Igual semella pouca cousa, pero <strong>Isto é Galego</strong> é un traballo de moitos meses, feito integramente por persoas <strong>voluntarias</strong> de CUAC FM 103.4 que puxeron a súa creatividade, o seu esforzo e a súa ilusión no que pretendemos que sexa unha ferramenta útil para a nosa lingua propia.</p>" +
      "<p>Tamén queremos agradecer á Concellería de Mocidade e Normalización Lingüística do Concello da Coruña o seu interese e a súa colaboración.</p>" +
      "<p>Esperamos que vos divirtades escoitando <strong>Isto é Galego</strong> tanto coma nós facéndoo. De ser así, o esforzo pagou a pena. E se non, pois tamén. Seica.</p>" +
      "<p>Podes descargar calquera capítulo en MP3 desde a súa páxina, ou o curso completo nun ZIP: " +
      '<a href="' + CURSO.descargas.mp3 + '">MP3 (' + CURSO.descargas.mp3_mb + ' MB)</a> ou ' +
      '<a href="' + CURSO.descargas.ogg + '">OGG (' + CURSO.descargas.ogg_mb + ' MB)</a>. A licenza Creative Commons permíteo.</p></div>';
  }

  function paxInicio() {
    var seguir = ultimoEscoitado();
    var accion = seguir
      ? '<a class="boton boton--primario" href="' + seguir.ruta + '">' + PLAY + "Seguir: " + esc(seguir.titulo) + "</a>"
      : '<a class="boton boton--primario" href="#/capitulo/1">' + PLAY + "Escoitar o capítulo 1</a>";
    return '<section class="envoltorio heroe"><div class="heroe__texto">' +
      '<p class="heroe__antetitulo">Un curso de galego en audio de CUAC FM</p>' +
      '<h1>Aprende galego <span class="sen-corte"><span class="heroe__destaque">rindo</span>.</span></h1>' +
      '<p class="heroe__entrada">Doce capítulos e un extra, cheos de adiviñas, robots, historias que non che contaron e unha tal Rebeca McKenna. Escóitao aquí mesmo, sen descargar nada.</p>' +
      '<div class="heroe__accions">' + accion + '<a class="boton boton--contorno" href="#/capitulos">Ver todos</a></div></div>' +
      '<div class="heroe__simbolo"><img src="imaxes/simbolo.svg" alt="" width="300" height="300"></div></section>' +
      '<section class="envoltorio bloque" aria-labelledby="t-cap"><div class="bloque__cabeza"><h2 id="t-cap">Capítulos</h2></div>' + listaCapitulos() + "</section>" +
      '<section class="bloque bloque--branco" aria-labelledby="t-sec"><div class="envoltorio"><div class="bloque__cabeza"><h2 id="t-sec">Seccións</h2>' +
      "<p>Cada capítulo mestura estas seis. Aquí tes cada peza por separado.</p></div>" + listaSeccions() + "</div></section>" +
      '<section class="envoltorio sobre">' + textoSobre() + panelApp() + "</section>";
  }

  function paxCapitulos() {
    return '<section class="envoltorio bloque"><div class="bloque__cabeza"><h1>Capítulos</h1>' +
      "<p>Cada capítulo dura uns 15 minutos e mestura as seis seccións.</p></div>" + listaCapitulos() + "</section>";
  }
  function paxSeccions() {
    return '<section class="envoltorio bloque"><div class="bloque__cabeza"><h1>Seccións</h1>' +
      "<p>Escolle unha sección e vai ao choio.</p></div>" + listaSeccions() + "</section>";
  }
  function paxSobre() { return '<section class="envoltorio sobre">' + textoSobre() + panelApp() + "</section>"; }

  function paxCapitulo(id) {
    var c = capitulo(id);
    if (!c) return null;
    var i = CURSO.capitulos.indexOf(c);
    var ant = CURSO.capitulos[i - 1], seg = CURSO.capitulos[i + 1];
    var num = c.id === "extra" ? "+" : c.numero;
    return '<section class="envoltorio ficha">' +
      '<div class="ficha__arte" style="background:var(--atlantico)" aria-hidden="true"><img src="imaxes/simbolo-sobre-atlantico.svg" alt="" width="72" height="72"><span class="ficha__arte-num">' + num + "</span></div>" +
      '<div class="ficha__corpo"><p class="ficha__migas"><a href="#/capitulos">Capítulos</a> / ' + esc(c.titulo) + "</p>" +
      "<h1>" + esc(c.titulo) + "</h1>" +
      "<p>Un capítulo completo de Isto é Galego, coas seis seccións.</p>" +
      '<div class="ficha__accions"><button class="boton boton--primario" type="button" data-escoitar="c:' + c.id + '">' + PLAY + "Escoitar</button>" +
      '<a class="boton boton--contorno" href="' + url(c.mp3) + '" download>Descargar MP3</a></div>' +
      '<nav class="ficha__nav" aria-label="Outros capítulos">' +
      (ant ? '<a href="#/capitulo/' + ant.id + '">← ' + esc(ant.titulo) + "</a>" : "<span></span>") +
      (seg ? '<a href="#/capitulo/' + seg.id + '">' + esc(seg.titulo) + " →</a>" : "") + "</nav></div></section>";
  }

  function paxSeccion(id, pezaId) {
    var s = seccion(id);
    if (!s) return null;
    var lista = s.pezas.map(function (p) {
      var clave = "s:" + s.id + ":" + p.id;
      var sub = p.pista ? "Pista: " + esc(p.pista) : (progreso[clave] && progreso[clave].rematado ? "Escoitado" : "");
      var sol = p.solucion ? '<details class="solucion"><summary>Ver a solución</summary><p>' + esc(p.solucion) + "</p></details>" : "";
      return '<li id="peza-' + p.id + '"><button class="peza" type="button" data-escoitar="' + clave + '"' + (p.id === pezaId ? ' aria-current="true"' : "") + ">" +
        '<span class="peza__icona">' + PLAY + "</span>" +
        '<span class="peza__texto"><span class="peza__titulo">' + esc(p.titulo) + "</span>" + (sub ? '<span class="peza__sub">' + sub + "</span>" : "") + "</span></button>" +
        sol + "</li>";
    }).join("");
    return '<section class="envoltorio ficha">' +
      '<div class="ficha__arte" style="background:' + s.cor + '" aria-hidden="true">' + icona(s.id) + '<h2 style="font-size:2.4rem">' + esc(s.nome) + "</h2></div>" +
      '<div class="ficha__corpo"><p class="ficha__migas"><a href="#/seccions">Seccións</a> / ' + esc(s.nome) + "</p>" +
      "<h1>" + esc(s.nome) + "</h1><p>" + esc(s.descricion) + "</p>" +
      '<ul class="lista-pezas">' + lista + "</ul></div></section>";
  }

  /* ---------- rutas ---------- */
  function rutaActual() { return (location.hash.indexOf("#/") === 0 ? location.hash.slice(2) : "").split("/").filter(Boolean); }

  function debuxar() {
    if (!CURSO) return;
    var r = rutaActual(), html = null, titulo = "Isto é Galego · Curso de galego con retranca", foco = null;
    if (r.length === 0) html = paxInicio();
    else if (r[0] === "capitulos") { html = paxCapitulos(); titulo = "Capítulos · Isto é Galego"; }
    else if (r[0] === "seccions") { html = paxSeccions(); titulo = "Seccións · Isto é Galego"; }
    else if (r[0] === "sobre") { html = paxSobre(); titulo = "Sobre o curso · Isto é Galego"; }
    else if (r[0] === "app" || r[0] === "android" || r[0] === "iphone") { html = paxApp(r[0]); titulo = "A app · Isto é Galego"; }
    else if (r[0] === "capitulo") { html = paxCapitulo(r[1]); var c = capitulo(r[1]); if (c) titulo = c.titulo + " · Isto é Galego"; }
    else if (r[0] === "seccion") { html = paxSeccion(r[1], r[2]); var s = seccion(r[1]); if (s) titulo = s.nome + " · Isto é Galego"; if (r[2]) foco = "peza-" + r[2]; }
    if (html === null) html = '<section class="envoltorio bloque"><h1>Non atopamos esta páxina</h1><p><a href="#/">Volver ao inicio</a></p></section>';
    main.innerHTML = html;
    document.title = titulo;
    marcarNav(r[0]);
    marcarActual();
    if (foco && document.getElementById(foco)) document.getElementById(foco).scrollIntoView({ block: "center" });
    else window.scrollTo(0, 0);
    if (r.length) main.focus({ preventScroll: true });
  }
  function marcarNav(base) {
    var mapa = { capitulos: "capitulos", capitulo: "capitulos", seccions: "seccions", seccion: "seccions", sobre: "sobre", app: "app", android: "app", iphone: "app" };
    document.querySelectorAll(".nav__ligazons a").forEach(function (a) {
      if (a.getAttribute("href") === "#/" + mapa[base]) a.setAttribute("aria-current", "page");
      else a.removeAttribute("aria-current");
    });
  }

  /* ---------- reprodutor ---------- */
  var R = {
    caixa: document.getElementById("reprodutor"),
    play: document.getElementById("r-play"),
    titulo: document.getElementById("r-titulo"),
    sub: document.getElementById("r-sub"),
    progreso: document.getElementById("r-progreso"),
    t: document.getElementById("r-tempo"),
    d: document.getElementById("r-duracion"),
    vel: document.getElementById("r-velocidade")
  };
  var actual = null; // { clave, titulo, sub, ruta, mp3, ogg }
  var arrastrando = false;

  function pista(clave) {
    var x = clave.split(":");
    if (x[0] === "c") {
      var c = capitulo(x[1]);
      return c && { clave: clave, titulo: c.titulo, sub: "Isto é Galego", ruta: "#/capitulo/" + c.id, mp3: c.mp3, ogg: c.ogg };
    }
    var s = seccion(x[1]);
    var p = s && s.pezas.find(function (q) { return q.id === x[2]; });
    return p && { clave: clave, titulo: p.titulo, sub: s.nome, ruta: "#/seccion/" + s.id + "/" + p.id, mp3: p.mp3, ogg: p.ogg };
  }

  function cargar(clave, reproducir) {
    var p = pista(clave);
    if (!p) return;
    if (actual && actual.clave === clave) { if (reproducir) alternar(true); return; }
    actual = p;
    var podeMp3 = audio.canPlayType("audio/mpeg");
    audio.src = url(podeMp3 ? p.mp3 : p.ogg);
    audio.playbackRate = ler(CLAVE_VELOCIDADE, 1);
    var gardado = progreso[clave];
    if (gardado && !gardado.rematado && gardado.t > 5) {
      audio.addEventListener("loadedmetadata", function f() { audio.currentTime = gardado.t; audio.removeEventListener("loadedmetadata", f); });
    }
    R.titulo.textContent = p.titulo;
    R.titulo.href = p.ruta;
    R.sub.textContent = p.sub;
    R.caixa.hidden = false;
    document.documentElement.style.setProperty("--alto-reprodutor", R.caixa.offsetHeight + "px");
    gardar("ieg.ultimo.v1", clave);
    mediaSession(p);
    marcarActual();
    if (reproducir) alternar(true);
  }
  function alternar(forzar) {
    if (!actual) return;
    if (forzar === true || audio.paused) {
      var pr = audio.play();
      if (pr && pr.catch) pr.catch(function () { /* o navegador pide un xesto */ });
    } else audio.pause();
  }
  function marcarActual() {
    document.querySelectorAll("[data-escoitar]").forEach(function (b) {
      var activo = actual && b.getAttribute("data-escoitar") === actual.clave;
      if (b.classList.contains("peza")) {
        if (activo) b.setAttribute("aria-current", "true");
      } else if (activo) {
        b.innerHTML = audio.paused ? PLAY + "Escoitar" : '<svg viewBox="0 0 24 24" aria-hidden="true"><rect x="6" y="5" width="4" height="14" rx="1"/><rect x="14" y="5" width="4" height="14" rx="1"/></svg>Pausar';
      }
    });
  }
  function gardarProgreso(rematado) {
    if (!actual) return;
    progreso[actual.clave] = { t: Math.floor(audio.currentTime || 0), rematado: !!rematado || (progreso[actual.clave] || {}).rematado || false, cando: Date.now() };
    gardar(CLAVE_PROGRESO, progreso);
  }
  function ultimoEscoitado() {
    var clave = ler("ieg.ultimo.v1", null);
    var p = clave && pista(clave);
    if (!p || (progreso[clave] && progreso[clave].rematado)) return null;
    return p;
  }
  function mediaSession(p) {
    if (!("mediaSession" in navigator)) return;
    navigator.mediaSession.metadata = new MediaMetadata({
      title: p.titulo, artist: p.sub, album: "Isto é Galego · CUAC FM",
      artwork: [{ src: "imaxes/icona-app-512.png", sizes: "512x512", type: "image/png" }]
    });
    var accions = {
      play: function () { alternar(true); }, pause: function () { audio.pause(); },
      seekbackward: function () { audio.currentTime = Math.max(0, audio.currentTime - 15); },
      seekforward: function () { audio.currentTime = Math.min(audio.duration || 0, audio.currentTime + 15); }
    };
    Object.keys(accions).forEach(function (k) { try { navigator.mediaSession.setActionHandler(k, accions[k]); } catch (e) { /* non soportado */ } });
  }

  audio.addEventListener("play", function () { R.caixa.classList.add("sonando"); R.play.setAttribute("aria-label", "Pausar"); marcarActual(); });
  audio.addEventListener("pause", function () { R.caixa.classList.remove("sonando"); R.play.setAttribute("aria-label", "Reproducir"); gardarProgreso(); marcarActual(); });
  audio.addEventListener("ended", function () { gardarProgreso(true); });
  audio.addEventListener("loadedmetadata", function () { R.d.textContent = tempo(audio.duration); });
  var ultimoGardado = 0;
  audio.addEventListener("timeupdate", function () {
    R.t.textContent = tempo(audio.currentTime);
    if (!arrastrando && audio.duration) R.progreso.value = Math.round((audio.currentTime / audio.duration) * 1000);
    if (Date.now() - ultimoGardado > 5000) { ultimoGardado = Date.now(); gardarProgreso(); }
  });
  R.play.addEventListener("click", function () { alternar(); });
  document.getElementById("r-atras").addEventListener("click", function () { audio.currentTime = Math.max(0, audio.currentTime - 15); });
  document.getElementById("r-adiante").addEventListener("click", function () { audio.currentTime = Math.min(audio.duration || 0, audio.currentTime + 15); });
  R.progreso.addEventListener("input", function () {
    arrastrando = true;
    if (audio.duration) R.t.textContent = tempo((R.progreso.value / 1000) * audio.duration);
  });
  R.progreso.addEventListener("change", function () {
    arrastrando = false;
    if (audio.duration) audio.currentTime = (R.progreso.value / 1000) * audio.duration;
  });
  function pintarVelocidade() { R.vel.textContent = String(audio.playbackRate).replace(".", ",") + "×"; }
  R.vel.addEventListener("click", function () {
    var i = VELOCIDADES.indexOf(audio.playbackRate);
    audio.playbackRate = VELOCIDADES[(i + 1) % VELOCIDADES.length];
    gardar(CLAVE_VELOCIDADE, audio.playbackRate);
    pintarVelocidade();
  });
  audio.addEventListener("ratechange", pintarVelocidade);
  window.addEventListener("pagehide", function () { gardarProgreso(); });
  window.addEventListener("resize", function () {
    if (!R.caixa.hidden) document.documentElement.style.setProperty("--alto-reprodutor", R.caixa.offsetHeight + "px");
  });

  main.addEventListener("click", function (ev) {
    var b = ev.target.closest("[data-escoitar]");
    if (!b) return;
    var clave = b.getAttribute("data-escoitar");
    if (actual && actual.clave === clave && !audio.paused) { audio.pause(); return; }
    cargar(clave, true);
    var p = pista(clave);
    if (p && p.ruta !== location.hash && clave.indexOf("s:") === 0) history.replaceState(null, "", p.ruta);
  });

  /* ---------- inicio ---------- */
  window.addEventListener("hashchange", debuxar);
  fetch("datos/curso.json")
    .then(function (r) { if (!r.ok) throw new Error(r.status); return r.json(); })
    .then(function (d) { CURSO = d; debuxar(); })
    .catch(function () {
      main.innerHTML = '<div class="envoltorio aviso"><strong>Non se puideron cargar os datos do curso.</strong> ' +
        "Se abriches o ficheiro directamente desde o disco, sérveo cun servidor (por exemplo <code>python3 -m http.server</code> dentro da carpeta <code>web</code>).</div>";
    });
})();
