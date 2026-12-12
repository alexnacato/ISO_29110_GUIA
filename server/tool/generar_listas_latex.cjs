const fs = require('node:fs');
const path = require('node:path');
const root = path.resolve(__dirname, '../..');
const clean = s => s.replace(/([%&#_$])/g, '\\$1');
const row = /^\s*\('([^']*)', '([^']*)', '([^']*)', '([^']*)'\),/;
const groups = new Map();
function collect(file, singlePart) {
  let part = singlePart;
  for (const line of fs.readFileSync(path.join(root, 'server/lib', file), 'utf8').split(/\r?\n/)) {
    const heading = line.match(/^\s*'(29110-[^']+)': \[/);
    if (heading) part = heading[1];
    const m = line.match(row);
    if (m) {
      if (!part) throw new Error(`Parte no identificada: ${file}`);
      if (!groups.has(part)) groups.set(part, []);
      groups.get(part).push({ section:m[1], question:m[2], evidence:m[3], role:m[4] });
    }
  }
}
collect('other_checklists_original.dart');
collect('basic_checklist_original.dart', '29110-5-1-2');
collect('agile_checklist_original.dart', '29110-5-4');
const total = [...groups.values()].reduce((n, rows) => n + rows.length, 0);
if (groups.size !== 14 || total !== 125) throw new Error(`Conteo inesperado: ${groups.size}, ${total}`);
const out = ['\\documentclass[11pt,letterpaper]{article}', '\\input{comun}',
  '\\title{Preguntas orientativas por parte\\\\\\large ISO-Guía 29110}',
  '\\author{Equipo del proyecto}', '\\date{12 de diciembre de 2026}', '\\begin{document}\\maketitle',
  'Las preguntas son de elaboración propia y se basan en la guía académica y los alcances públicos de ISO. Estas listas preliminares no demuestran cobertura exhaustiva de las tareas normativas. Para evaluaciones anteriores se conservan las versiones históricas.',
];
for (const [part, rows] of [...groups].sort((a, b) => a[0].localeCompare(b[0], 'en', {numeric:true}))) {
  out.push(`\\section{ISO/IEC ${part}}`, '\\begin{enumerate}[leftmargin=*]');
  for (const r of rows) out.push(`\\item \\textbf{${clean(r.section)}.} ${clean(r.question)}\\\\ \\textit{Evidencia:} ${clean(r.evidence)}. \\textit{Responsable:} ${clean(r.role)}.`);
  out.push('\\end{enumerate}');
}
out.push('\\end{document}');
fs.writeFileSync(path.join(root, 'docs/latex/listas_originales.tex'), out.join('\n'), 'utf8');
console.log(`${groups.size} partes, ${total} preguntas.`);
