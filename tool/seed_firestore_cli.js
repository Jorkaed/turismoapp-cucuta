// Carga el catálogo de assets/data/sitios.json en Cloud Firestore usando la
// sesión del Firebase CLI (no requiere clave de cuenta de servicio).
// Uso, desde la carpeta del proyecto:
//   firebase login
//   firebase projects:list        (renueva el token de acceso)
//   node tool/seed_firestore_cli.js [id-proyecto]
// Las Security Rules no se aplican a este acceso (es el dueño del proyecto con
// OAuth), así que el catálogo se puede escribir aunque la app no pueda.
const fs = require('fs');
const os = require('os');
const path = require('path');

const projectId = process.argv[2] || 'turismoapp-cucuta';
const cfgPath = path.join(os.homedir(), '.config', 'configstore', 'firebase-tools.json');
const token = JSON.parse(fs.readFileSync(cfgPath, 'utf8')).tokens?.access_token;
if (!token) throw new Error('No hay sesión del Firebase CLI. Ejecuta `firebase login`.');

const data = JSON.parse(fs.readFileSync(path.join(__dirname, '..', 'assets', 'data', 'sitios.json'), 'utf8'));
const base = `projects/${projectId}/databases/(default)/documents`;

// Convierte un valor JS al formato de la API REST de Firestore.
function toValue(v) {
  if (v === null || v === undefined) return { nullValue: null };
  if (typeof v === 'boolean') return { booleanValue: v };
  if (typeof v === 'number') return Number.isInteger(v) ? { integerValue: String(v) } : { doubleValue: v };
  if (typeof v === 'string') return { stringValue: v };
  if (Array.isArray(v)) return { arrayValue: { values: v.map(toValue) } };
  return { mapValue: { fields: toFields(v) } };
}
function toFields(obj) {
  return Object.fromEntries(Object.entries(obj).map(([k, v]) => [k, toValue(v)]));
}

const writes = [];
for (const sitio of data.sitios) {
  const { id, ...rest } = sitio;
  const doc = { ...rest, fechaConsulta: rest.fechaConsulta ?? data.fechaConsultaPorDefecto };
  writes.push({ update: { name: `${base}/sitios/${id}`, fields: toFields(doc) } });
}
const etiquetas = {
  historia: { es: 'Historia', en: 'History' },
  arquitectura: { es: 'Arquitectura', en: 'Architecture' },
  religioso: { es: 'Religioso', en: 'Religious' },
  naturaleza: { es: 'Naturaleza', en: 'Nature' },
  cultura: { es: 'Cultura', en: 'Culture' },
};
for (const [id, nombre] of Object.entries(etiquetas)) {
  writes.push({ update: { name: `${base}/etiquetas/${id}`, fields: toFields({ nombre }) } });
}

(async () => {
  const res = await fetch(`https://firestore.googleapis.com/v1/${base}:commit`, {
    method: 'POST',
    headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({ writes }),
  });
  if (!res.ok) throw new Error(`Firestore respondió ${res.status}: ${await res.text()}`);
  console.log(`Cargados ${data.sitios.length} sitios y ${Object.keys(etiquetas).length} etiquetas en ${projectId}.`);
})();
