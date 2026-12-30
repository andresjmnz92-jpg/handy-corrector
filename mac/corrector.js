// Handy le pasa el texto dictado; corrige con palabras.txt y lo escribe en la ventana activa.
ObjC.import('Foundation'); ObjC.import('AppKit'); ObjC.import('CoreGraphics');
ObjC.bindFunction('CGPreflightPostEventAccess', ['bool', []]);
const UTF8 = $.NSUTF8StringEncoding, SIN_MAYUS = 1; // NSRegularExpressionCaseInsensitive

function leer(ruta) {
  const s = $.NSString.stringWithContentsOfFileEncodingError($(ruta), UTF8, null);
  return s.isNil() ? '' : ObjC.unwrap(s).replace(/^\uFEFF/, '');
}
function regla(p) {
  // Regla simple ("si corre"): palabras completas. Con \ ( [ | ? * es una expresión regular; si está mal escrita, se toma como texto.
  const literal = '(?<!\\w)' + p.split(/\s+/).map(x => ObjC.unwrap($.NSRegularExpression.escapedPatternForString($(x)))).join('\\s+') + '(?!\\w)';
  const crear = x => $.NSRegularExpression.regularExpressionWithPatternOptionsError($(x), SIN_MAYUS, null);
  if (!/[\\(\[|?*]/.test(p)) return crear(literal);
  const r = crear(p);
  return r.isNil() ? crear(literal) : r;
}
function corregir(texto, lista) {
  for (const l of lista.split(/\r?\n/)) {
    const k = l.indexOf('=>');
    if (l.startsWith('#') || k < 1) continue;
    const mal = l.slice(0, k).trim(), bien = l.slice(k + 2).replace(/\s#\s.*$/, '').trim();
    if (!mal || !bien) continue;
    const r = regla(mal);
    if (r.isNil()) continue;
    const t = $(texto);
    texto = ObjC.unwrap(r.stringByReplacingMatchesInStringOptionsRangeWithTemplate(t, 0, $.NSMakeRange(0, t.length), $.NSRegularExpression.escapedTemplateForString($(bien))));
  }
  return texto;
}
function pegar(texto) {
  const pb = $.NSPasteboard.generalPasteboard;
  // Guarda lo que tenías copiado, también imágenes.
  const antes = [];
  const items = pb.pasteboardItems;
  for (let i = 0; !items.isNil() && i < items.count; i++) {
    const viejo = items.objectAtIndex(i), nuevo = $.NSPasteboardItem.alloc.init;
    for (let j = 0; j < viejo.types.count; j++) {
      const tipo = viejo.types.objectAtIndex(j), d = viejo.dataForType(tipo);
      if (!d.isNil()) nuevo.setDataForType(d, tipo);
    }
    antes.push(nuevo);
  }
  pb.clearContents; pb.setStringForType($(texto), $.NSPasteboardTypeString);
  // Sin permiso de Accesibilidad no se puede pegar: el texto queda copiado.
  if (!$.CGPreflightPostEventAccess()) return false;
  // Espera a que sueltes Mayús, Control, Opción y Comando.
  for (let i = 0; i < 150 && (Number($.CGEventSourceFlagsState(0)) & 0x1E0000); i++) delay(0.01);
  for (const abajo of [true, false]) {
    const e = $.CGEventCreateKeyboardEvent($(), 9, abajo); // 9 = V
    $.CGEventSetFlags(e, 0x100000); // Comando
    $.CGEventPost(0, e);
    delay(0.02);
  }
  delay(0.35);
  pb.clearContents;
  if (antes.length) pb.writeObjects($(antes));
  return true;
}
function run(argv) {
  const aqui = ObjC.unwrap($($.NSProcessInfo.processInfo.arguments.objectAtIndex(3)).stringByDeletingLastPathComponent);
  const lista = leer(aqui + '/palabras.txt');
  if (argv[0] === '--prueba') return corregir(leer(argv[1]), lista).replace(/\n$/, '');
  if (!argv.length || !argv[0]) return;
  if (!pegar(corregir(argv[0], lista).replace(/\s*[\r\n]+\s*/g, ' '))) $.exit(1);
}
