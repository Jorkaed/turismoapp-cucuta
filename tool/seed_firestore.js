// Carga el catálogo de assets/data/sitios.json en Cloud Firestore.
// Uso (una sola vez, desde la carpeta del proyecto):
//   npm install firebase-admin
//   export GOOGLE_APPLICATION_CREDENTIALS=/ruta/clave-cuenta-servicio.json
//   node tool/seed_firestore.js
const admin = require('firebase-admin');
const data = require('../assets/data/sitios.json');

admin.initializeApp();
const db = admin.firestore();

(async () => {
  const batch = db.batch();
  for (const sitio of data.sitios) {
    const { id, ...rest } = sitio;
    batch.set(db.collection('sitios').doc(id), { ...rest, fechaConsulta: rest.fechaConsulta ?? data.fechaConsultaPorDefecto });
  }
  const etiquetas = {
    historia: { es: 'Historia', en: 'History' },
    arquitectura: { es: 'Arquitectura', en: 'Architecture' },
    religioso: { es: 'Religioso', en: 'Religious' },
    naturaleza: { es: 'Naturaleza', en: 'Nature' },
    cultura: { es: 'Cultura', en: 'Culture' },
  };
  for (const [id, nombre] of Object.entries(etiquetas)) batch.set(db.collection('etiquetas').doc(id), { nombre });
  await batch.commit();
  console.log(`Cargados ${data.sitios.length} sitios y ${Object.keys(etiquetas).length} etiquetas.`);
})();
