/* RelicDeck - Copyright 2026 David Esteban Álvarez Rodríguez - Apache 2.0 */
/* Escrito en JavaScript antiguo (ES5) a propósito: tiene que funcionar en Android 4.4 e iOS 9. */
(function () {
  'use strict';
  var TEMAS = {
    retro: { fondo: '#2b1a4a', marco: '#120a22', pantalla: '#b9ea68', tinta: '#1a2f0c', boton: '#56398c', texto: '#f1eaff', acento: '#c9f27b' },
    azul: { fondo: '#0e1f3d', marco: '#081429', pantalla: '#a9d2f5', tinta: '#0b2545', boton: '#1f4a8a', texto: '#eaf4ff', acento: '#a9d2f5' },
    claro: { fondo: '#dfe5ec', marco: '#8493a6', pantalla: '#ffffff', tinta: '#1d2733', boton: '#ffffff', texto: '#1d2733', acento: '#24599f' }
  };
  var DIAS = ['domingo', 'lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado'];
  var MESES = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];
  var SVG = 'http://www.w3.org/2000/svg';
  var enPC = location.hostname === 'localhost' || location.hostname === '127.0.0.1';
  var vista = location.hash === '#vista'; // vista previa dentro de los ajustes: no manda órdenes
  var panel = null, estado = null, aviso = null, clave = null, desfase = 0, fallos = 0, cargando = false;
  var piezas = [], fin = 0, tocado = 0, sonido = null, espera = 0;

  function $(id) { return document.getElementById(id); }
  function ahora() { return new Date().getTime(); }
  function dos(n) { return (n < 10 ? '0' : '') + n; }
  function pon(e, t) { t = String(t); if (e.textContent !== t) { e.textContent = t; } }
  function crea(tipo, clase, dentro) { var e = document.createElement(tipo); if (clase) { e.className = clase; } if (dentro) { dentro.appendChild(e); } return e; }
  function guarda(n, v) { try { if (v === null) { localStorage.removeItem(n); } else { localStorage.setItem(n, v); } } catch (e) { } }
  function lee(n) { try { return localStorage.getItem(n); } catch (e) { return null; } }
  function di(titulo, texto, ms) { aviso = { titulo: titulo, texto: texto || '', hasta: ahora() + (ms || 4000) }; pinta(); }
  function icono(nombre, dentro) {
    var s = document.createElementNS(SVG, 'svg'), p = document.createElementNS(SVG, 'path');
    s.setAttribute('viewBox', '0 0 16 16'); s.setAttribute('aria-hidden', 'true');
    p.setAttribute('fill-rule', 'evenodd'); p.setAttribute('d', ICONOS[nombre] || ICONOS.app);
    s.appendChild(p); dentro.appendChild(s);
    return p;
  }

  // ---- Colores ----
  function rgb(c) { return [parseInt(c.substr(1, 2), 16), parseInt(c.substr(3, 2), 16), parseInt(c.substr(5, 2), 16)]; }
  function oscurece(c, f) { var x = rgb(c); return 'rgb(' + Math.round(x[0] * f) + ',' + Math.round(x[1] * f) + ',' + Math.round(x[2] * f) + ')'; }
  function luz(c) {
    var x = rgb(c), i;
    for (i = 0; i < 3; i++) { x[i] /= 255; x[i] = x[i] <= 0.03928 ? x[i] / 12.92 : Math.pow((x[i] + 0.055) / 1.055, 2.4); }
    return 0.2126 * x[0] + 0.7152 * x[1] + 0.0722 * x[2];
  }
  function legible(c) { return luz(c) > 0.18 ? '#101010' : '#ffffff'; }
  function colores() {
    var t = panel.tema || {}, base = TEMAS[t.base] || TEMAS.retro, r = {}, n;
    for (n in base) { if (base.hasOwnProperty(n)) { r[n] = t[n] || base[n]; } }
    return r;
  }
  function pintaTema() {
    var c = colores();
    $('tema').textContent =
      'html,body,#panel{background:' + c.fondo + ';color:' + c.texto + '}' +
      '#marco{background:' + c.marco + '}' +
      '#lcd{background:' + c.pantalla + ';color:' + c.tinta + '}' +
      '#raya,#barras i{background:' + c.tinta + '}' +
      '.b{background:' + c.boton + ';box-shadow:0 .8rem 0 ' + oscurece(c.fondo, 0.55) + '}' +
      '.b:active{box-shadow:0 .3rem 0 ' + oscurece(c.fondo, 0.55) + '}' +
      '.v:active{box-shadow:0 .8rem 0 ' + oscurece(c.fondo, 0.55) + '}' +
      '.d svg{color:' + c.acento + '}.propio .d svg{color:inherit}' +
      '.principal{background:' + c.acento + '}.principal .d svg{color:' + legible(c.acento) + '}' +
      '.si::after{background:' + c.acento + '}.propio.si::after{background:#fff}' +
      'input[type=range]::-webkit-slider-thumb{background:' + c.acento + '}' +
      'input[type=range]::-moz-range-thumb{background:' + c.acento + '}';
  }

  // ---- Dibujo: calcula cada posición a mano, porque los navegadores viejos fallan con lo moderno ----
  function pieza(b, alto, x, y, w, h) {
    var musica = b.tipo === 'anterior' || b.tipo === 'pausa' || b.tipo === 'siguiente';
    var volumen = b.tipo === 'volumen';
    var luzita = b.tipo === 'pomodoro' || b.tipo === 'microfono' || b.tipo === 'obs';
    var e = crea(volumen ? 'div' : 'button', 'b ' + (volumen ? 'v' : musica ? 'm' : alto) + (luzita ? ' luz' : '') + (b.tipo === 'pausa' && !b.color ? ' principal' : ''), $('filas'));
    var p = { b: b, e: e };
    e.style.left = x + 'px'; e.style.top = y + 'px'; e.style.width = w + 'px'; e.style.height = h + 'px';
    if (b.color) { e.className += ' propio'; e.style.background = b.color; e.style.color = legible(b.color); }
    if (volumen) {
      var t = crea('div', 't', e);
      pon(crea('span', 'n', t), b.nombre); p.n = crea('span', '', t); pon(p.n, '--');
      p.r = crea('input', '', e); p.r.type = 'range'; p.r.min = 0; p.r.max = 100; p.r.value = 50; p.r.setAttribute('aria-label', b.nombre);
      var mueve = function () { tocado = ahora(); pon(p.n, p.r.value); volumenA(b, Number(p.r.value)); };
      p.r.addEventListener('input', mueve, false); p.r.addEventListener('change', mueve, false);
      return p;
    }
    e.type = 'button';
    var d = crea('span', 'd', e);
    if (musica) { p.i = icono(b.icono, d); e.setAttribute('aria-label', b.nombre); }
    else if (alto === 'grande') {
      var c = crea('span', 'c', d); p.i = icono(b.icono, c); pon(crea('span', 'n', c), b.nombre);
      if (b.detalle) { var l = crea('span', 'lista', d), i; for (i = 0; i < b.detalle.length; i++) { pon(crea('span', '', l), b.detalle[i]); } }
    } else { p.i = icono(b.icono, d); pon(crea('span', 'n', d), b.nombre); }
    e.addEventListener('click', function () { pulsa(p); }, false);
    return p;
  }
  function dibuja() {
    if (!panel) { return; }
    var W = document.documentElement.clientWidth, H = window.innerHeight || document.documentElement.clientHeight;
    var vertical = H > W, u = vertical ? Math.min(W / 720, H / 1180) : Math.min(W / 1280, H / 800);
    var margen = 24 * u, hueco = 22 * u, filas = [], f, i, j;
    document.documentElement.style.fontSize = (10 * u) + 'px';
    $('panel').className = vertical ? 'vertical' : '';
    // En vertical, una fila larga se parte en renglones de tres.
    for (f = 0; f < panel.filas.length; f++) {
      var bs = panel.filas[f].botones, alto = panel.filas[f].alto, max = vertical ? (alto === 'grande' ? 2 : 3) : 8, trozo = [];
      for (i = 0; i < bs.length; i++) {
        // El volumen necesita sitio: en vertical ocupa un renglón entero.
        if (vertical && bs[i].tipo === 'volumen') { if (trozo.length) { filas.push({ alto: alto, bs: trozo }); trozo = []; } filas.push({ alto: 'normal', bs: [bs[i]] }); continue; }
        trozo.push(bs[i]);
        if (trozo.length === max) { filas.push({ alto: alto, bs: trozo }); trozo = []; }
      }
      if (trozo.length) { filas.push({ alto: alto, bs: trozo }); }
    }
    var cab = (vertical ? 170 : 186) * u, peso = 0;
    for (i = 0; i < filas.length; i++) { filas[i].p = filas[i].alto === 'grande' ? 1.7 : 1; peso += filas[i].p; }
    var libre = H - 2 * margen - cab - filas.length * hueco - 8 * u, y = margen + cab + hueco;
    var m = $('marco').style;
    m.left = margen + 'px'; m.top = margen + 'px'; m.width = (W - 2 * margen) + 'px'; m.height = cab + 'px';
    $('filas').innerHTML = ''; piezas = [];
    for (i = 0; i < filas.length; i++) {
      var h = Math.max(20, libre * filas[i].p / peso), n = 0, x = margen, partes = filas[i].bs;
      for (j = 0; j < partes.length; j++) { n += partes[j].tipo === 'volumen' ? 3 : 1; }
      var uno = (W - 2 * margen - (partes.length - 1) * hueco) / n;
      for (j = 0; j < partes.length; j++) {
        var w = uno * (partes[j].tipo === 'volumen' ? 3 : 1);
        var pz = pieza(partes[j], filas[i].alto, x, y, w, h);
        // Si el renglón queda bajo, el ícono y el nombre se ponen en línea.
        if (h < 100 * u && filas[i].alto === 'normal' && pz.e.className.indexOf('normal') >= 0) { pz.e.className += ' baja'; bajo(pz.e); }
        if (partes[j].tipo === 'volumen' && h < 115 * u) { pz.e.className += ' baja'; }
        piezas.push(pz);
        x += w + hueco;
      }
      y += h + hueco;
    }
    $('panel').style.visibility = 'visible';
    for (i = 0; i < piezas.length; i++) { var nn = piezas[i].e.querySelector('.n'); if (nn && piezas[i].b.tipo !== 'volumen') { encoge(nn, false, 0.6); } }
    textoPuesto = null;
    pinta();
  }
  // Reduce la letra hasta que quepa, sin pasar de un mínimo legible.
  function encoge(e, alto, minimo) {
    e.style.fontSize = '';
    var f = parseFloat(window.getComputedStyle(e, null).fontSize), tope = f * minimo;
    while (f > tope && (alto ? e.offsetHeight > alto : e.scrollWidth > e.clientWidth)) { f *= 0.94; e.style.fontSize = f + 'px'; }
  }
  var textoPuesto = null;
  function bajo(e) {
    var d = e.firstChild.style, s = e.firstChild.firstChild.style;
    d.webkitFlexDirection = 'row'; d.flexDirection = 'row'; d.webkitAlignItems = 'center'; d.alignItems = 'center'; d.webkitJustifyContent = 'flex-start'; d.justifyContent = 'flex-start';
    s.width = '3.6rem'; s.height = '3.6rem'; s.marginRight = '1.2rem';
  }

  // ---- Lo que cambia cada segundo ----
  function pinta() {
    if (!panel) { return; }
    var a = ahora(), d = new Date(), m = estado && estado.musica, suena = !!(m && m.sonando), i;
    pon($('hora'), dos(d.getHours()) + ':' + dos(d.getMinutes()));
    pon($('fecha'), DIAS[d.getDay()] + ', ' + d.getDate() + ' de ' + MESES[d.getMonth()]);
    if (fin && a >= fin) { fin = 0; guarda('pomo', null); pita(); di('TIEMPO CUMPLIDO', 'Descansa unos minutos', 60000); return; }
    if (aviso && a > aviso.hasta) { aviso = null; }
    var t = '', x = '';
    if (aviso) { t = aviso.titulo; x = aviso.texto; }
    else if (!estado) { t = fallos ? 'SIN CONEXIÓN' : 'CONECTANDO'; x = fallos ? 'Revisa el PC y el Wi-Fi' : 'Buscando el PC'; }
    else if (fin) { var s = Math.ceil((fin - a) / 1000); t = 'POMODORO ' + dos(Math.floor(s / 60)) + ':' + dos(s % 60); x = m && m.titulo ? m.titulo : 'Concentración'; }
    else if (panel.cabecera === 'texto') { t = panel.textoCabecera; }
    else if (panel.cabecera === 'cancion') { if (m && m.titulo) { t = m.titulo; x = m.artista || ''; } else { t = 'LISTO'; x = 'Toca un botón para empezar'; } }
    pon($('titulo'), t); pon($('texto'), x);
    // Un texto propio largo usa varias líneas en vez de cortarse.
    var largo = !aviso && panel.cabecera === 'texto' && t === panel.textoCabecera, ts = $('titulo').style;
    // Medir es lento en un dispositivo viejo: solo cuando cambia el texto.
    if (textoPuesto !== (largo ? t : '')) { textoPuesto = largo ? t : ''; ts.whiteSpace = largo ? 'normal' : ''; ts.fontSize = ''; if (largo) { encoge($('titulo'), $('lcd').clientHeight * 0.88, 0.45); } }
    var vacio = !t;
    $('raya').style.visibility = vacio ? 'hidden' : ''; 
    $('barras').style.visibility = panel.cabecera === 'cancion' ? '' : 'hidden';
    var bs = $('barras').children;
    for (i = 0; i < bs.length; i++) { var e = 'scaleY(' + (suena ? (25 + (i * 37 + Math.floor(a / 500) * 53) % 75) / 100 : 0.1) + ')'; bs[i].style.webkitTransform = e; bs[i].style.transform = e; }
    for (i = 0; i < piezas.length; i++) {
      var p = piezas[i], tipo = p.b.tipo, si = false;
      if (tipo === 'pausa') { p.i.setAttribute('d', suena ? ICONOS.pausa : ICONOS.sonar); p.e.setAttribute('aria-label', suena ? 'Pausar' : 'Reproducir'); }
      if (tipo === 'pomodoro') { si = !!fin; }
      if (tipo === 'microfono') { si = !!(estado && estado.micApagado); }
      if (tipo === 'obs') { si = !!(estado && estado.grabando); }
      if (tipo === 'volumen' && estado && typeof estado.volumen === 'number' && a - tocado > 2500) { p.r.value = estado.volumen; pon(p.n, estado.volumen); }
      clase(p.e, 'si', si);
      clase(p.e, 'apagado', !estado && tipo !== 'pomodoro');
    }
  }
  function clase(e, n, si) {
    var c = ' ' + e.className + ' ', hay = c.indexOf(' ' + n + ' ') >= 0;
    if (si && !hay) { e.className += ' ' + n; } else if (!si && hay) { e.className = c.replace(' ' + n + ' ', ' ').replace(/^\s+|\s+$/g, ''); }
  }

  // ---- Conexión ----
  function pide(metodo, ruta, datos, hecho, repetida) {
    var x = new XMLHttpRequest(), cuerpo = datos ? JSON.stringify(datos) : '', listo = false, h, n;
    function acaba(error, d, codigo) { if (!listo) { listo = true; hecho(error, d, codigo); } }
    x.open(metodo, ruta, true);
    x.timeout = 12000;
    x.setRequestHeader('X-Panel', '1');
    if (!enPC) { h = Firma.cabeceras(clave, metodo, ruta, ahora() + desfase, cuerpo); for (n in h) { if (h.hasOwnProperty(n)) { x.setRequestHeader(n, h[n]); } } }
    x.onreadystatechange = function () {
      if (x.readyState !== 4 || !x.status) { return; }
      var d = null;
      try { d = JSON.parse(x.responseText); } catch (e) { }
      if (x.status === 200 && d) { acaba(null, d, 200); return; }
      if (x.status === 401 && d && d.motivo === 'hora' && !repetida) { listo = true; desfase = d.hora - ahora(); pide(metodo, ruta, datos, hecho, true); return; }
      if (x.status === 401 && d && d.motivo === 'codigo') { acaba('codigo', d, 401); return; }
      acaba((d && d.error) || 'El PC no respondió bien', d, x.status);
    };
    x.onerror = x.ontimeout = function () { acaba('red', null, 0); };
    x.send(cuerpo || null);
  }
  function cicla() {
    clearTimeout(espera);
    if (vista) { return; }
    if (cargando) { return; }
    cargando = true;
    pide('GET', '/api/estado', null, function (error, d) {
      cargando = false;
      if (error === 'codigo') { olvida('El código cambió. Escribe el nuevo'); return; }
      // Un corte breve del Wi-Fi no es estar sin conexión: hacen falta tres fallos seguidos.
      if (error) { fallos++; if (fallos >= 3) { estado = null; } }
      else { fallos = 0; estado = d; if (panel && d.version !== panel.version) { carga(); } }
      pinta();
      espera = setTimeout(cicla, 2000);
    });
  }
  function carga(alFallar) {
    pide('GET', '/api/panel', null, function (error, d) {
      if (error) {
        if (alFallar) { alFallar(error); }
        else if (error === 'codigo') { olvida('El código cambió. Escribe el nuevo'); }
        else if (!panel) { setTimeout(function () { carga(); }, 3000); }
        return;
      }
      panel = d;
      $('entrada').style.display = 'none';
      pintaTema(); dibuja(); cicla();
    });
  }
  function olvida(texto) {
    clearTimeout(espera);
    clave = null; panel = null; estado = null; guarda('codigo', null);
    $('panel').style.visibility = 'hidden'; $('entrada').style.display = 'block';
    pon($('fallo'), texto || '');
  }

  function pulsa(p) {
    var b = p.b;
    if (b.tipo === 'pomodoro') {
      despierta();
      if (fin) { fin = 0; di('POMODORO DETENIDO', 'Toca otra vez para reiniciar'); } else { aviso = null; fin = ahora() + b.minutos * 60000; }
      guarda('pomo', fin ? String(fin) : null); pinta(); return;
    }
    if (vista || p.ocupado) { return; }
    p.ocupado = true;
    if (b.tipo === 'grupo' || b.tipo === 'app' || b.tipo === 'web' || b.tipo === 'programa') { di(b.nombre.toUpperCase(), 'Abriendo en el PC'); }
    pide('POST', '/api/accion', { version: panel.version, id: b.id }, function (error, d, codigo) {
      p.ocupado = false;
      if (codigo === 409) { carga(); di('EL PANEL CAMBIÓ', 'Toca otra vez'); return; }
      if (error) { di('NO SE PUDO', error === 'red' ? 'El PC no responde' : error === 'codigo' ? 'El código cambió' : error, 6000); return; }
      if (d.error) { di('NO SE PUDO', d.error, 6000); }
      else if (d.aviso) { di(b.nombre.toUpperCase(), d.aviso, 6000); }
      else if (d.faltan && d.faltan.length) { di('NO ENCONTRÉ', d.faltan.join(', '), 8000); }
      else if (b.tipo === 'microfono') { di(d.micApagado ? 'MICRÓFONO APAGADO' : 'MICRÓFONO ACTIVO', 'En todo el PC'); }
      else if (b.tipo === 'obs') { di(d.grabando ? 'GRABANDO' : 'GRABACIÓN DETENIDA', 'OBS Studio'); }
      else if (b.tipo === 'captura') { di('CAPTURA', 'Elige la zona en el PC'); }
      else if (b.tipo === 'bloquear') { di('PC BLOQUEADO', 'Hasta luego'); }
      else if (b.tipo === 'suspender') { di('PC SUSPENDIDO', 'Hasta luego'); }
      clearTimeout(espera); espera = setTimeout(cicla, 400);
    });
  }

  // Volumen: manda el último valor sin acumular peticiones.
  var pendiente = null, enviando = false;
  function volumenA(b, v) {
    if (vista) { return; }
    pendiente = v;
    if (enviando) { return; }
    enviando = true;
    (function sigue() {
      if (pendiente === null) { enviando = false; return; }
      var x = pendiente; pendiente = null;
      pide('POST', '/api/accion', { version: panel.version, id: b.id, valor: x }, function (error) {
        if (error) { di('NO SE PUDO', 'No pude cambiar el volumen'); }
        sigue();
      });
    })();
  }

  // ---- Sonido del Pomodoro: iOS solo lo permite si empezó con un toque ----
  function despierta() {
    try {
      var A = window.AudioContext || window.webkitAudioContext;
      if (!sonido && A) { sonido = new A(); }
      if (sonido) { if (sonido.resume) { sonido.resume(); } tono(1, 0, 0.0001); }
    } catch (e) { }
  }
  function tono(hz, cuando, fuerza) {
    var o = sonido.createOscillator(), g = sonido.createGain();
    o.type = 'square'; o.frequency.value = hz; g.gain.value = fuerza; o.connect(g); g.connect(sonido.destination);
    o.start(sonido.currentTime + cuando); o.stop(sonido.currentTime + cuando + 0.18);
  }
  function pita() { try { if (sonido) { tono(660, 0, 0.12); tono(880, 0.25, 0.12); tono(1320, 0.5, 0.12); } } catch (e) { } }

  // ---- Pantalla completa ----
  function completa() { return document.fullscreenElement || document.webkitFullscreenElement || document.webkitIsFullScreen; }
  var raiz = document.documentElement, entra = raiz.requestFullscreen || raiz.webkitRequestFullscreen || raiz.webkitRequestFullScreen;
  icono('completa', $('completa'));
  function botonCompleta() { $('completa').style.display = !entra || completa() || vista || enPC || navigator.standalone ? 'none' : ''; }
  $('completa').addEventListener('click', function () { var r = entra.call(raiz); if (r && r['catch']) { r['catch'](function () { }); } }, false);
  document.addEventListener('fullscreenchange', botonCompleta, false); document.addEventListener('webkitfullscreenchange', botonCompleta, false);
  botonCompleta();

  // ---- Entrada del código ----
  $('forma').addEventListener('submit', function (e) {
    e.preventDefault();
    var c = Firma.limpia($('codigo').value);
    if (c.length !== 16) { pon($('fallo'), 'El código tiene 16 caracteres y escribiste ' + c.length); return; }
    clave = Firma.clave(c); $('conectar').disabled = true; pon($('fallo'), 'Conectando…');
    $('codigo').blur();
    carga(function (error) { $('conectar').disabled = false; clave = null; pon($('fallo'), error === 'codigo' ? 'Ese código no es correcto' : error === 'red' ? 'El PC no responde' : error); });
    var mira = setInterval(function () { if (panel) { clearInterval(mira); guarda('codigo', c); $('conectar').disabled = false; $('codigo').value = ''; pon($('fallo'), ''); } else if (!clave) { clearInterval(mira); } }, 100);
  }, false);

  // ---- Arranque ----
  fin = Number(lee('pomo')) || 0;
  if (fin < ahora()) { fin = 0; }
  var redibuja = 0;
  function cambio() { clearTimeout(redibuja); redibuja = setTimeout(dibuja, 150); }
  window.addEventListener('resize', cambio, false); window.addEventListener('orientationchange', cambio, false);
  // Al terminar de llegar las fuentes cambian los anchos: se vuelve a medir.
  window.addEventListener('load', cambio, false); if (document.fonts && document.fonts.ready) { document.fonts.ready.then(cambio); }
  document.addEventListener('keydown', function () { clase(document.body, 'teclado', true); }, false);
  document.addEventListener('touchstart', function () { clase(document.body, 'teclado', false); }, false);
  document.addEventListener('contextmenu', function (e) { if (e.target.id !== 'codigo') { e.preventDefault(); } }, false);
  document.addEventListener('visibilitychange', function () { if (!document.hidden && panel) { cicla(); } }, false);
  setInterval(pinta, 500);

  if (vista) {
    // Los ajustes llaman a esta función con lo que se está editando.
    window.muestra = function (p) { panel = p; estado = { volumen: 60, micApagado: false, grabando: false, musica: { titulo: 'Nombre de la canción', artista: 'Artista', sonando: true } }; pintaTema(); dibuja(); };
    if (window.parent !== window && window.parent.vistaLista) { window.parent.vistaLista(); }
  } else if (enPC) { carga(); }
  else {
    var c = lee('codigo');
    if (c) { clave = Firma.clave(c); carga(); } else { olvida(''); }
  }
})();
