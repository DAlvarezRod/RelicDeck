// Opcional, con Node: node pruebas/firma.test.js
// Compara la firma del panel con vectores oficiales (FIPS 180-4 y RFC 4231).
const F = require('../web/firma.js'), assert = require('assert');
assert.equal(F.hex(F.sha256([])), 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855');
assert.equal(F.hex(F.sha256(F.utf8('abc'))), 'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad');
assert.equal(F.hex(F.hmac(F.utf8('Jefe'), F.utf8('what do ya want for nothing?'))), '5bdcc146bf60754e6a042426089575c75a003f089d2739839dec58b964ec3843');
assert.equal(F.hex(F.hmac(Array(131).fill(0xaa), F.utf8('Test Using Larger Than Block-Size Key - Hash Key First'))), '60e431591ee0b67f0d8a26aacbf5b77f8e0bc6213728c5140546040f0ee37f54');
assert.equal(F.limpia(' abcd-o1il '), 'ABCD0111');
assert.equal(F.hex(F.utf8('ñ€')), 'c3b1e282ac');
console.log('Firma: bien');
