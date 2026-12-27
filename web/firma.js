/* RelicDeck - Copyright 2026 David Esteban Álvarez Rodríguez - Apache 2.0 */
/* SHA-256 y HMAC en JavaScript antiguo (ES5). El cifrado propio del navegador no está
   disponible en páginas HTTP de la red local, y los dispositivos viejos no lo tienen. */
(function (raiz) {
  'use strict';
  var K = [], H0 = [];
  (function () {
    // Las constantes de SHA-256 salen de las raíces de los primeros 64 números primos.
    function fraccion(x) { return ((x - Math.floor(x)) * 4294967296) | 0; }
    for (var n = 2; K.length < 64; n++) {
      var primo = true;
      for (var d = 2; d * d <= n; d++) { if (n % d === 0) { primo = false; break; } }
      if (primo) { if (H0.length < 8) { H0.push(fraccion(Math.pow(n, 1 / 2))); } K.push(fraccion(Math.pow(n, 1 / 3))); }
    }
  })();

  function utf8(t) {
    var s = unescape(encodeURIComponent(t)), b = [], i;
    for (i = 0; i < s.length; i++) { b.push(s.charCodeAt(i)); }
    return b;
  }
  function hex(b) {
    var s = '', i;
    for (i = 0; i < b.length; i++) { s += (b[i] < 16 ? '0' : '') + b[i].toString(16); }
    return s;
  }
  function gira(x, n) { return (x >>> n) | (x << (32 - n)); }

  function sha256(m) {
    var b = m.slice(), largo = m.length * 8, h = H0.slice(), w = [], i, j;
    b.push(128);
    while (b.length % 64 !== 56) { b.push(0); }
    b.push(0, 0, 0, Math.floor(largo / 4294967296), (largo >>> 24) & 255, (largo >>> 16) & 255, (largo >>> 8) & 255, largo & 255);
    for (i = 0; i < b.length; i += 64) {
      var v = h.slice();
      for (j = 0; j < 64; j++) {
        if (j < 16) { w[j] = (b[i + j * 4] << 24) | (b[i + j * 4 + 1] << 16) | (b[i + j * 4 + 2] << 8) | b[i + j * 4 + 3]; }
        else {
          var x = w[j - 15], y = w[j - 2];
          w[j] = (w[j - 16] + (gira(x, 7) ^ gira(x, 18) ^ (x >>> 3)) + w[j - 7] + (gira(y, 17) ^ gira(y, 19) ^ (y >>> 10))) | 0;
        }
        var e = v[4], a = v[0];
        var t1 = (v[7] + (gira(e, 6) ^ gira(e, 11) ^ gira(e, 25)) + ((e & v[5]) ^ (~e & v[6])) + K[j] + w[j]) | 0;
        var t2 = ((gira(a, 2) ^ gira(a, 13) ^ gira(a, 22)) + ((a & v[1]) ^ (a & v[2]) ^ (v[1] & v[2]))) | 0;
        v = [(t1 + t2) | 0, a, v[1], v[2], (v[3] + t1) | 0, e, v[5], v[6]];
      }
      for (j = 0; j < 8; j++) { h[j] = (h[j] + v[j]) | 0; }
    }
    var r = [];
    for (i = 0; i < 8; i++) { r.push((h[i] >>> 24) & 255, (h[i] >>> 16) & 255, (h[i] >>> 8) & 255, h[i] & 255); }
    return r;
  }

  function hmac(clave, m) {
    var k = clave.length > 64 ? sha256(clave) : clave.slice(), a = [], b = [], i;
    while (k.length < 64) { k.push(0); }
    for (i = 0; i < 64; i++) { a.push(k[i] ^ 0x36); b.push(k[i] ^ 0x5c); }
    return sha256(b.concat(sha256(a.concat(m))));
  }

  function unico() {
    var b = [], i, c = raiz.crypto || raiz.msCrypto;
    if (c && c.getRandomValues && raiz.Uint8Array) { var u = new raiz.Uint8Array(16); c.getRandomValues(u); for (i = 0; i < 16; i++) { b.push(u[i]); } }
    // Solo tiene que ser distinto cada vez; el secreto es la clave.
    else { b = sha256(utf8(new Date().getTime() + '|' + Math.random() + '|' + Math.random())).slice(0, 16); }
    return hex(b);
  }

  // El código se escribe sin importar guiones, espacios ni mayúsculas.
  function limpia(c) { return String(c).toUpperCase().replace(/[^0-9A-Z]/g, '').replace(/O/g, '0').replace(/[IL]/g, '1'); }

  var F = {
    utf8: utf8, hex: hex, sha256: sha256, hmac: hmac, limpia: limpia,
    clave: function (codigo) { return sha256(utf8('relicdeck-v1|' + limpia(codigo))); },
    cabeceras: function (clave, metodo, ruta, hora, cuerpo) {
      var n = unico();
      return { 'X-T': String(hora), 'X-N': n, 'X-F': hex(hmac(clave, utf8([metodo, ruta, hora, n, hex(sha256(utf8(cuerpo || '')))].join('\n')))) };
    }
  };
  if (typeof module !== 'undefined' && module.exports) { module.exports = F; } else { raiz.Firma = F; }
})(this);
