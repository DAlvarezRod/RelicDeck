/* RelicDeck - Copyright 2026 David Esteban Álvarez Rodríguez - Apache 2.0 */
/* Solo se abre en el PC. Edita config.json; el servidor lo revisa antes de guardarlo. */
const $ = id => document.getElementById(id);
const TIPOS = {
  app: ['Abrir un programa', 'app'], web: ['Abrir una página', 'web'], grupo: ['Abrir varias cosas', 'estrella'], programa: ['Ejecutar un archivo', 'app'],
  atajo: ['Atajo de teclado', 'teclado'], anterior: ['Anterior', 'anterior'], pausa: ['Pausa', 'pausa'], siguiente: ['Siguiente', 'siguiente'], volumen: ['Volumen', 'musica'],
  microfono: ['Micrófono', 'microfono'], captura: ['Captura', 'camara'], obs: ['Grabar OBS', 'grabar'], pomodoro: ['Pomodoro', 'reloj'], bloquear: ['Bloquear PC', 'candado'], suspender: ['Suspender PC', 'luna']
};
const COLORES = { fondo: 'Fondo', boton: 'Botones', texto: 'Letras', acento: 'Íconos', pantalla: 'Pantalla', tinta: 'Letras de la pantalla', marco: 'Marco' };
const TEMAS = {
  retro: { fondo: '#2b1a4a', marco: '#120a22', pantalla: '#b9ea68', tinta: '#1a2f0c', boton: '#56398c', texto: '#f1eaff', acento: '#c9f27b' },
  azul: { fondo: '#0e1f3d', marco: '#081429', pantalla: '#a9d2f5', tinta: '#0b2545', boton: '#1f4a8a', texto: '#eaf4ff', acento: '#a9d2f5' },
  claro: { fondo: '#dfe5ec', marco: '#8493a6', pantalla: '#ffffff', tinta: '#1d2733', boton: '#ffffff', texto: '#1d2733', acento: '#24599f' }
};
const SIN_ICONO = ['sonar', 'completa'];
let c = null, guardado = '', abierto = '';

const crea = (tipo, props = {}, ...dentro) => { const e = Object.assign(document.createElement(tipo), props); e.append(...dentro); return e; };
function dibujo(nombre) {
  const s = document.createElementNS('http://www.w3.org/2000/svg', 'svg'), p = document.createElementNS('http://www.w3.org/2000/svg', 'path');
  s.setAttribute('viewBox', '0 0 16 16'); s.setAttribute('aria-hidden', 'true'); p.setAttribute('fill-rule', 'evenodd'); p.setAttribute('d', ICONOS[nombre] || ICONOS.app); s.append(p);
  return s;
}
const di = (t, clase = '') => { $('estado').textContent = t; $('estado').className = clase; };
async function api(ruta, cuerpo) {
  let r;
  try { r = await fetch(ruta, { method: cuerpo === undefined ? 'GET' : 'POST', headers: { 'X-Panel': '1' }, body: cuerpo }); } catch { throw new Error('El panel no responde. ¿Sigue abierto Iniciar.cmd?'); }
  const d = await r.json();
  if (!r.ok) throw new Error(d.error);
  return d;
}

// ---- Vista previa: la misma traducción que hace el servidor ----
const corto = e => e.app || (e.web ? (() => { try { return new URL(e.web).host.replace(/^www\./, ''); } catch { return 'página'; } })() : (e.programa || '').split(/[\\/]/).pop().replace(/\.[^.]+$/, ''));
function nombreDe(b) { return b.nombre || (['app', 'web', 'programa'].includes(b.tipo) ? corto(b) : b.tipo === 'atajo' ? b.teclas : (TIPOS[b.tipo] || [''])[0]) || 'Sin nombre'; }
function publico() {
  return { version: 'vista', tema: c.tema, cabecera: c.cabecera, textoCabecera: c.textoCabecera || '', filas: c.filas.map((f, i) => ({ alto: f.alto || 'normal', botones: f.botones.map((b, j) => ({
    id: i + '-' + j, tipo: b.tipo, nombre: nombreDe(b), icono: b.icono || (TIPOS[b.tipo] || TIPOS.app)[1], color: b.color, minutos: b.minutos || 25, detalle: b.tipo === 'grupo' ? (b.abre || []).map(corto) : undefined })) })) };
}
window.vistaLista = () => { if (c) previa(); };
function previa() { const v = $('vista').contentWindow; if (v && v.muestra) v.muestra(publico()); }
function escala() { const vertical = $('cuadro').classList.contains('vertical'); $('vista').style.transform = `scale(${$('cuadro').clientWidth / (vertical ? 400 : 1280)})`; }
new ResizeObserver(escala).observe($('cuadro'));
$('girar').onclick = () => { const v = $('cuadro').classList.toggle('vertical'); $('girar').textContent = v ? 'Ver en tablet' : 'Ver en teléfono'; escala(); };

function cambio() {
  const distinto = JSON.stringify(c, null, 2) !== guardado;
  $('guardar').disabled = $('deshacer').disabled = !distinto;
  di(distinto ? 'Hay cambios sin guardar' : '');
  previa();
}

// ---- Aspecto ----
function pintaAspecto() {
  $('base').value = c.tema.base; $('cabecera').value = c.cabecera; $('textoCabecera').value = c.textoCabecera || '';
  $('cajaTexto').hidden = c.cabecera !== 'texto';
  $('colores').replaceChildren(...Object.entries(COLORES).map(([k, n]) => {
    const i = crea('input', { type: 'color', value: c.tema[k] || TEMAS[c.tema.base][k] });
    i.oninput = () => { c.tema[k] = i.value; cambio(); };
    return crea('label', {}, n, i);
  }));
}
$('base').onchange = e => { c.tema = { base: e.target.value }; pintaAspecto(); cambio(); };
$('originales').onclick = () => { c.tema = { base: c.tema.base }; pintaAspecto(); cambio(); };
$('cabecera').onchange = e => { c.cabecera = e.target.value; pintaAspecto(); cambio(); };
$('textoCabecera').oninput = e => { c.textoCabecera = e.target.value; cambio(); };

// ---- Botones ----
function mueve(lista, i, d) { const [x] = lista.splice(i, 1); lista.splice(i + d, 0, x); }
const boton = (texto, hace, props = {}) => crea('button', { type: 'button', className: 'chico', textContent: texto, onclick: hace, ...props });
function repinta(foco) { pintaFilas(); cambio(); if (foco) { const e = document.querySelector(foco); if (e) e.focus(); } }

function campo(nombre, objeto, clave, props = {}) {
  const i = crea('input', { value: objeto[clave] ?? '', ...props });
  i.oninput = () => { if (i.value) objeto[clave] = i.value; else delete objeto[clave]; cambio(); titulos(); };
  if (clave === 'app') i.setAttribute('list', 'apps');
  // "wikipedia.org" se completa solo.
  if (clave === 'web') i.onblur = () => { if (i.value && !/^[a-z][a-z0-9+.-]*:/i.test(i.value)) { i.value = 'https://' + i.value; i.oninput(); } };
  return crea('label', {}, nombre, i);
}
function destino(objeto, tipo) {
  if (tipo === 'app') return [campo('Nombre en el menú Inicio', objeto, 'app', { maxLength: 120 })];
  if (tipo === 'web') return [campo('Dirección', objeto, 'web', { maxLength: 1000, placeholder: 'https://' })];
  return [campo('Ruta del archivo', objeto, 'programa', { maxLength: 400, placeholder: '%ProgramFiles%\\Carpeta\\programa.exe' }), campo('Argumentos (opcional)', objeto, 'argumentos', { maxLength: 1000 })];
}
function titulos() {
  document.querySelectorAll('details').forEach(d => { const [f, b] = d.dataset.id.split('-'), x = c.filas[f] && c.filas[f].botones[b]; if (x) d.querySelector('.que').textContent = nombreDe(x); });
}
function editorBoton(b, f, i) {
  const lista = c.filas[f].botones, id = f + '-' + i, icono = b.icono || (TIPOS[b.tipo] || TIPOS.app)[1];
  const cuerpo = crea('div', { className: 'cuerpo' });
  const tipo = crea('select', {}, ...Object.entries(TIPOS).map(([k, v]) => crea('option', { value: k, textContent: v[0] })));
  tipo.value = b.tipo;
  tipo.onchange = () => {
    const nuevo = { tipo: tipo.value };
    if (b.nombre) nuevo.nombre = b.nombre; if (b.color) nuevo.color = b.color;
    if (nuevo.tipo === 'grupo') nuevo.abre = [{ app: '' }];
    if (nuevo.tipo === 'pomodoro') nuevo.minutos = 25;
    lista[i] = nuevo; repinta(`details[data-id="${id}"] select`);
  };
  cuerpo.append(crea('div', { className: 'dos' }, crea('label', {}, 'Qué hace', tipo), campo('Nombre', b, 'nombre', { maxLength: 30, placeholder: nombreDe({ ...b, nombre: '' }) })));
  if (['app', 'web', 'programa'].includes(b.tipo)) cuerpo.append(...destino(b, b.tipo));
  if (b.tipo === 'atajo') cuerpo.append(campo('Teclas, unidas con +', b, 'teclas', { maxLength: 60, placeholder: 'Ctrl+Shift+M' }));
  if (b.tipo === 'pomodoro') { const m = crea('input', { type: 'number', min: 1, max: 180, value: b.minutos || 25 }); m.oninput = () => { b.minutos = Math.round(Number(m.value)); cambio(); }; cuerpo.append(crea('label', {}, 'Minutos', m)); }
  if (b.tipo === 'grupo') {
    const caja = crea('div', { style: 'display:grid;gap:8px' }, 'Abre, en este orden:');
    b.abre.forEach((e, k) => {
      const clase = 'web' in e ? 'web' : 'programa' in e ? 'programa' : 'app';
      const s = crea('select', {}, ...[['app', 'Programa'], ['web', 'Página'], ['programa', 'Archivo']].map(([v, t]) => crea('option', { value: v, textContent: t })));
      s.value = clase; s.setAttribute('aria-label', 'Tipo'); s.onchange = () => { b.abre[k] = { [s.value]: '' }; repinta(); };
      const v = crea('input', { value: e[clase], placeholder: clase === 'web' ? 'https://' : clase === 'app' ? 'Nombre en el menú Inicio' : 'Ruta del archivo' });
      v.setAttribute('aria-label', 'Qué abre'); if (clase === 'app') v.setAttribute('list', 'apps');
      v.oninput = () => { e[clase] = v.value; cambio(); };
      if (clase === 'web') v.onblur = () => { if (v.value && !/^[a-z][a-z0-9+.-]*:/i.test(v.value)) { v.value = 'https://' + v.value; v.oninput(); } };
      caja.append(crea('div', { className: 'abre' }, s, v, boton('Quitar', () => { b.abre.splice(k, 1); repinta(); }, { disabled: b.abre.length < 2 })));
    });
    caja.append(crea('div', {}, boton('Agregar otra cosa', () => { b.abre.push({ app: '' }); repinta(); }, { disabled: b.abre.length >= 8 })));
    cuerpo.append(caja);
  }
  if (b.tipo !== 'volumen' && b.tipo !== 'pausa') cuerpo.append(crea('div', {}, crea('div', { className: 'nota', style: 'margin:0 0 6px', textContent: 'Ícono' }), crea('div', { className: 'iconos' }, ...Object.keys(ICONOS).filter(n => !SIN_ICONO.includes(n)).map(n => {
    const x = crea('button', { type: 'button', title: n, onclick: () => { b.icono = n; repinta(`details[data-id="${id}"] .iconos button[title="${n}"]`); } }, dibujo(n)); x.setAttribute('aria-label', n); x.setAttribute('aria-pressed', n === icono); return x; }))));
  const color = crea('input', { type: 'color', value: b.color || c.tema.boton || TEMAS[c.tema.base].boton }); color.oninput = () => { b.color = color.value; cambio(); quita.disabled = false; };
  const quita = boton('Usar el del tema', () => { delete b.color; repinta(); }, { disabled: !b.color });
  cuerpo.append(crea('div', { className: 'pie', style: 'align-items:end' }, crea('label', {}, 'Color', color), quita));
  cuerpo.append(crea('div', { className: 'pie' },
    boton('← Antes', () => { mueve(lista, i, -1); abierto = f + '-' + (i - 1); repinta(); }, { disabled: i === 0 }),
    boton('Después →', () => { mueve(lista, i, 1); abierto = f + '-' + (i + 1); repinta(); }, { disabled: i === lista.length - 1 }),
    boton('Eliminar botón', () => { lista.splice(i, 1); abierto = ''; repinta(); }, { disabled: lista.length < 2, title: lista.length < 2 ? 'Una fila necesita al menos un botón' : '' })));
  const d = crea('details', { open: abierto === id }, crea('summary', {}, dibujo(icono), crea('span', { className: 'que', textContent: nombreDe(b) }), crea('small', { textContent: (TIPOS[b.tipo] || ['?'])[0] })), cuerpo);
  d.dataset.id = id;
  d.ontoggle = () => { if (d.open) { abierto = id; document.querySelectorAll('details[open]').forEach(o => { if (o !== d) o.open = false; }); } else if (abierto === id) abierto = ''; };
  return d;
}
function pintaFilas() {
  $('filas').replaceChildren(...c.filas.map((f, i) => {
    const alto = crea('select', {}, crea('option', { value: 'normal', textContent: 'Altura normal' }), crea('option', { value: 'grande', textContent: 'Altura grande' }));
    alto.value = f.alto || 'normal'; alto.setAttribute('aria-label', 'Altura de la fila ' + (i + 1)); alto.onchange = () => { f.alto = alto.value; cambio(); };
    return crea('div', { className: 'fila' },
      crea('div', { className: 'barra' }, crea('strong', { textContent: 'Fila ' + (i + 1) }), alto,
        boton('↑', () => { mueve(c.filas, i, -1); abierto = ''; repinta(); }, { disabled: i === 0, ariaLabel: 'Subir fila' }), boton('↓', () => { mueve(c.filas, i, 1); abierto = ''; repinta(); }, { disabled: i === c.filas.length - 1, ariaLabel: 'Bajar fila' }),
        boton('Eliminar fila', () => { c.filas.splice(i, 1); abierto = ''; repinta(); }, { disabled: c.filas.length < 2 })),
      ...f.botones.map((b, j) => editorBoton(b, i, j)),
      crea('p', { style: 'margin:10px 0 0' }, boton('Agregar botón', () => { f.botones.push({ tipo: 'app', app: '' }); abierto = i + '-' + (f.botones.length - 1); repinta(`details[data-id="${abierto}"] select`); }, { disabled: f.botones.length >= 8 })));
  }));
  $('masFila').disabled = c.filas.length >= 6;
}
$('masFila').onclick = () => { c.filas.push({ alto: 'normal', botones: [{ tipo: 'app', app: '' }] }); abierto = (c.filas.length - 1) + '-0'; repinta(); };

// ---- Conexión ----
function pintaConexion(d) {
  $('sinRed').hidden = d.enRed; $('conRed').hidden = !d.enRed;
  $('direcciones').replaceChildren(...(d.direcciones.length ? d.direcciones : ['Sin red: conecta el PC al Wi-Fi']).map(x => crea('div', { className: 'dato', textContent: x })));
  $('codigo').textContent = d.codigo; $('arranque').checked = d.arranque;
  $('dispositivos').replaceChildren(...(d.dispositivos.length ? d.dispositivos.sort((a, b) => a.hace - b.hace).map(x => crea('li', { textContent: `${x.nombre} (${x.ip}), ${x.hace < 15 ? 'ahora' : x.hace < 120 ? 'hace un momento' : 'hace ' + Math.round(x.hace / 60) + ' min'}` })) : [crea('li', { textContent: 'Ninguno todavía' })]));
}
$('nuevoCodigo').onclick = () => $('confirma').showModal();
$('confirma').onclose = async () => { if ($('confirma').returnValue !== 'si') return; $('confirma').returnValue = ''; try { pintaConexion(await api('/api/codigo', '')); di('Código cambiado', 'bien'); } catch (e) { di(e.message, 'mal'); } };
$('arranque').onchange = async e => { try { pintaConexion(await api('/api/arranque', JSON.stringify({ activo: e.target.checked }))); di(e.target.checked ? 'Se encenderá solo la próxima vez que inicies sesión' : 'Ya no se encenderá solo', 'bien'); } catch (x) { e.target.checked = !e.target.checked; di(x.message, 'mal'); } };

// ---- Leer y guardar ----
function recibe(texto) {
  c = JSON.parse(texto);
  c.tema = c.tema || { base: 'retro' }; c.tema.base = TEMAS[c.tema.base] ? c.tema.base : 'retro'; c.cabecera = c.cabecera || 'cancion'; c.filas = c.filas || [];
  guardado = JSON.stringify(c, null, 2);
  pintaAspecto(); pintaFilas(); cambio();
}
$('deshacer').onclick = () => { abierto = ''; recibe(guardado); };
$('guardar').onclick = async () => {
  $('guardar').disabled = true;
  try { const d = await api('/api/ajustes', JSON.stringify(c, null, 2)); guardado = JSON.stringify(c, null, 2); cambio(); pintaConexion(d); di('Guardado', 'bien'); }
  catch (e) {
    $('guardar').disabled = false; di(e.message, 'mal');
    // "Fila 2, botón 3: ..." abre ese botón.
    const m = /^Fila (\d+), botón (\d+)/.exec(e.message); if (m) { const d = document.querySelector(`details[data-id="${m[1] - 1}-${m[2] - 1}"]`); if (d) { d.open = true; d.scrollIntoView({ block: 'center' }); } }
  }
};
addEventListener('beforeunload', e => { if (!$('guardar').disabled) e.preventDefault(); });

(async () => {
  try {
    const d = await api('/api/ajustes');
    pintaConexion(d);
    try { recibe(d.config); if (d.error) di('config.json tiene un error: ' + d.error, 'mal'); }
    catch { di('config.json no se puede leer: ' + d.error + '. Corrígelo a mano o recupera config.anterior.json', 'mal'); }
  } catch (e) { di(e.message, 'mal'); return; }
  setInterval(async () => { if (document.hidden) return; try { pintaConexion(await api('/api/ajustes')); } catch { } }, 5000);
  try { const a = await api('/api/apps'); $('apps').replaceChildren(...a.apps.map(n => crea('option', { value: n }))); } catch { }
})();
