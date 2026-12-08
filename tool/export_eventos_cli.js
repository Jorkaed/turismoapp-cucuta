// Exporta la colección `eventos` de Cloud Firestore a un archivo CSV, para
// analizar el uso de la app en la prueba piloto (objetivo específico 5).
// Solo lee; no modifica ni borra nada. Usa la sesión del Firebase CLI.
// Uso, desde la carpeta del proyecto:
//   firebase login
//   firebase projects:list        (renueva el token de acceso)
//   node tool/export_eventos_cli.js [id-proyecto] [archivo.csv]
// Columnas: id, tipo, sitio, fecha (ISO 8601).
const fs = require('fs');
const os = require('os');
const path = require('path');

const projectId = process.argv[2] || 'turismoapp-cucuta';
const outFile = process.argv[3] || `eventos_${new Date().toISOString().slice(0, 10)}.csv`;
const cfgPath = path.join(os.homedir(), '.config', 'configstore', 'firebase-tools.json');
const token = JSON.parse(fs.readFileSync(cfgPath, 'utf8')).tokens?.access_token;
if (!token) throw new Error('No hay sesión del Firebase CLI. Ejecuta `firebase login`.');

const url = `https://firestore.googleapis.com/v1/projects/${projectId}/databases/(default)/documents/eventos`;

function value(v) {
  if (!v) return '';
  if ('stringValue' in v) return v.stringValue;
  if ('timestampValue' in v) return v.timestampValue;
  if ('integerValue' in v) return v.integerValue;
  if ('doubleValue' in v) return String(v.doubleValue);
  if ('booleanValue' in v) return String(v.booleanValue);
  return '';
}
const csv = (s) => (/[",\n]/.test(s) ? `"${s.replace(/"/g, '""')}"` : s);

(async () => {
  const rows = [];
  let pageToken = '';
  do {
    const res = await fetch(`${url}?pageSize=300${pageToken ? `&pageToken=${pageToken}` : ''}`, {
      headers: { Authorization: `Bearer ${token}` },
    });
    if (!res.ok) throw new Error(`Firestore respondió ${res.status}: ${await res.text()}`);
    const body = await res.json();
    for (const doc of body.documents ?? []) {
      const f = doc.fields ?? {};
      rows.push([doc.name.split('/').pop(), value(f.tipo), value(f.sitio), value(f.fecha)]);
    }
    pageToken = body.nextPageToken ?? '';
  } while (pageToken);

  rows.sort((a, b) => a[3].localeCompare(b[3]));
  const lines = ['id,tipo,sitio,fecha', ...rows.map((r) => r.map(csv).join(','))];
  fs.writeFileSync(outFile, lines.join('\n') + '\n', 'utf8');

  const porTipo = {};
  for (const r of rows) porTipo[r[1]] = (porTipo[r[1]] ?? 0) + 1;
  console.log(`${rows.length} eventos exportados a ${outFile}`);
  console.table(porTipo);
})();
