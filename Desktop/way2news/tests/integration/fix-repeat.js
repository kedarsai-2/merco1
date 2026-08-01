const fs = require('fs');
const path = '/Users/saichaitanya/Desktop/way2news/tests/integration/src/03-comments.integration.spec.ts';
let content = fs.readFileSync(path, 'utf8');

// Find all 'x'.repeat occurrences and determine expected status
const occurrences = [];
let pos = 0;
const searchStr = "'x'.repeat },";
while ((pos = content.indexOf(searchStr, pos)) !== -1) {
  const after = content.slice(pos, pos + 600);
  const m = after.match(/expect\(res\.status\)\.toBe\((\d+)\)/);
  const expected = m ? m[1] : '?';
  occurrences.push({ pos, expected });
  pos += 1;
}

console.log('Occurrences found:', occurrences);

// Fix from end to start so positions stay valid
for (const occ of [...occurrences].reverse()) {
  if (occ.expected === '400') {
    // Needs > 2000 chars
    const replacement = "'x'.repeat },";
    content = content.slice(0, occ.pos) + replacement + content.slice(occ.pos + searchStr.length);
    console.log('Fixed (2001 chars) at pos', occ.pos);
  } else if (occ.expected === '201') {
    // Needs exactly 2000 chars
    const replacement = "'x'.repeat },";
    content = content.slice(0, occ.pos) + replacement + content.slice(occ.pos + searchStr.length);
    console.log('Fixed (2000 chars) at pos', occ.pos);
  }
}

fs.writeFileSync(path, content);

// Verify
const fixed = fs.readFileSync(path, 'utf8');
const matches = [];
let mp = 0;
while ((mp = fixed.indexOf("'x'.repeat", mp)) !== -1) {
  matches.push(fixed.slice(mp, mp + 25));
  mp += 1;
}
console.log('\nVerified (' + matches.length + ' occurrences):');
matches.forEach(m => console.log(' ', JSON.stringify(m)));
