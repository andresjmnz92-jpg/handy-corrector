// Cambia solo dos valores del archivo de ajustes de Handy.
// poner <ajustes> <programa>   |   quitar <ajustes> <copia>   |   revisar <ajustes>
ObjC.import('Foundation');
const METODO = /("paste_method"\s*:\s*)("[^"]*")/, RUTA = /("external_script_path"\s*:\s*)(null|"[^"]*")/;
const leer = r => { const s = $.NSString.stringWithContentsOfFileEncodingError($(r), $.NSUTF8StringEncoding, null); if (s.isNil()) throw new Error('No pude leer ' + r); return ObjC.unwrap(s); };
function run([accion, ajustes, extra]) {
  const t = leer(ajustes);
  if (!METODO.test(t) || !RUTA.test(t)) throw new Error('Esta versión de Handy guarda los ajustes de otra forma. No cambié nada.');
  if (accion === 'revisar') return t.match(RUTA)[2].includes('HandyCorrector.sh') ? 'puesto' : 'no';
  let metodo = '"external_script"', ruta = JSON.stringify(extra);
  if (accion === 'quitar') {
    metodo = '"ctrl_v"'; ruta = 'null';
    try { const a = leer(extra); if (METODO.test(a) && RUTA.test(a) && !a.match(RUTA)[2].includes('HandyCorrector.sh')) { metodo = a.match(METODO)[2]; ruta = a.match(RUTA)[2]; } } catch (e) {}
  }
  const n = t.replace(METODO, (_, a) => a + metodo).replace(RUTA, (_, a) => a + ruta);
  JSON.parse(n);
  if (!$(n).writeToFileAtomicallyEncodingError($(ajustes), true, $.NSUTF8StringEncoding, null)) throw new Error('No pude guardar los ajustes.');
}
