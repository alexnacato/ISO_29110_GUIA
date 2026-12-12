// Comparación textual orientativa; no determina plagio ni equivalencia semántica.
const fs = require('node:fs');
const path = require('node:path');
const ownRoot = path.resolve(__dirname, '..');
const otherRoot = process.argv[2];
if (!otherRoot) throw new Error('Indique la ruta del repositorio del Grupo 1.');
const read = p => fs.readFileSync(p, 'utf8');
const legacyFile = read(path.join(ownRoot, 'lib/initial_checklists_data.dart'));
const legacy = JSON.parse(legacyFile.slice(legacyFile.indexOf('['), legacyFile.lastIndexOf(']') + 1))
  .map(x => ({ origin: `${x.partCode}/${x.code}`, text: x.question }));
const newer = ['basic_checklist_original.dart', 'agile_checklist_original.dart', 'other_checklists_original.dart']
  .flatMap(file => [...read(path.join(ownRoot, 'lib', file)).matchAll(/^\s*\('([^']*)', '([^']*)', '([^']*)', '([^']*)'\),/gm)]
    .map((m, index) => ({ origin: `${file}:${index + 1}`, text: m[2] })));
const sqlFiles = ['05_seed_perfil_basico_5_1_2.sql', '06_seed_items_otras_partes.sql'];
const other = sqlFiles.flatMap(file => [...read(path.join(otherRoot, 'supabase/sql', file)).split('INSERT INTO public.item (')[1]
  .matchAll(/^\s*\('([^']+)',\s*'([^']+)',\s*'([^']+)',\s*'([^']+)'/gm)]
  .map(m => ({ origin: `${file}/${m[2]}`, text: m[3] })));
const normalize = s => s.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase()
  .replace(/[^a-z0-9]+/g, ' ').trim();
const stop = new Set('el la los las se de del un una en y o que con por para al es su sus cada como lo las el proyecto equipo cliente'.split(' '));
const words = s => new Set(normalize(s).split(' ').filter(x => x.length > 2 && !stop.has(x)));
const score = (a, b) => {
  const x = words(a), y = words(b);
  return [...x].filter(w => y.has(w)).length / Math.max(1, new Set([...x, ...y]).size);
};
const pairs = [...legacy, ...newer].map(item => {
  const ranked = other.map(candidate => ({ candidate, value: score(item.text, candidate.text) })).sort((a, b) => b.value - a.value);
  return { ...item, match: ranked[0]?.candidate.origin, otherText: ranked[0]?.candidate.text, score: ranked[0]?.value ?? 0 };
});
if (legacy.length !== 102 || newer.length !== 125 || other.length !== 105) {
  throw new Error(`Conteos inesperados: anteriores ${legacy.length}, nuevas ${newer.length}, grupo ${other.length}`);
}
const matches = pairs.filter(p => p.score >= 0.5).sort((a, b) => b.score - a.score);
const report = [
  '# Comparación textual orientativa con el Grupo 1', '',
  `Se compararon ${legacy.length} preguntas históricas y ${newer.length} preguntas de las versiones nuevas contra ${other.length} enunciados SQL del Grupo 1, por pares.`,
  'Se normalizaron tildes y signos, se excluyeron palabras frecuentes y se calculó la proporción Jaccard de palabras restantes. Se muestra la coincidencia más alta de cada pregunta cuando alcanza 0,50. La coincidencia de conceptos obligatorios es esperable; la métrica no determina plagio ni detecta todas las paráfrasis.', '',
  `Preguntas con coincidencia léxica igual o superior a 0,50: ${matches.length}.`, '',
  ...matches.flatMap(p => [`- **${p.origin}** / ${p.match}: ${p.score.toFixed(2)}`, `  - Propia: ${p.text}`, `  - Grupo 1: ${p.otherText}`]), '',
  'Los textos del Grupo 1 se incluyen únicamente como evidencia interna de comparación. Las versiones antiguas se conservan por trazabilidad; no se modifican evaluaciones existentes.',
];
fs.writeFileSync(path.join(ownRoot, '../docs/catalogo/comparacion_grupo1_2026-12-12.md'), report.join('\n'), 'utf8');
console.log(`Propias históricas: ${legacy.length}; nuevas: ${newer.length}; Grupo 1: ${other.length}; coincidencias >= 0,50: ${matches.length}.`);
