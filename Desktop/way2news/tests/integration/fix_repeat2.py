with open('/Users/saichaitanya/Desktop/way2news/tests/integration/src/03-comments.integration.spec.ts', 'rb') as f:
    raw = f.read()

import re

matches = list(re.finditer(b"'.repeat", raw))
print(f"Found {len(matches)} occurrences")

for i, m in enumerate(matches):
    start = m.start()
    line_num = raw[:start].count(b'\n') + 1
    line_start = raw.rfind(b'\n', 0, start) + 1
    line_end = raw.find(b'\n', start)
    line = raw[line_start:line_end]
    snippet = raw[start:start+600]
    status_m = re.search(b'expect\\(res\\.status\\)\\.toBe\\((\\d+)\\)', snippet)
    expected = status_m.group(1).decode() if status_m else '?'
    print(f"[{i}] line {line_num} expects {expected}: {line!r}")

# Fix:
# [0] expects 400 (body > 2000 chars) -> replace '.repeat },' with '.repeat },'
# [1] expects 201 (body = 2000 chars) -> replace '.repeat },' with '.repeat },'

result = bytearray(raw)

# The bytes after '.repeat' are: space + }
# ' '.repeat } -> ' '.repeat }
# ' '.repeat } -> ' '.repeat }
fixes = [
    (b"'x'.repeat },", b"'x'.repeat },", matches[0].start()),
    (b"'x'.repeat },", b"'x'.repeat },", matches[1].start()),
]

for old_pat, new_pat, _ in reversed(fixes):
    # Find the occurrence in result
    idx = result.rfind(old_pat)
    if idx != -1:
        result[idx:idx+len(old_pat)] = new_pat
        print(f"Fixed: {old_pat} -> {new_pat}")
    else:
        print(f"NOT FOUND: {old_pat}")

with open('/Users/saichaitanya/Desktop/way2news/tests/integration/src/03-comments.integration.spec.ts', 'wb') as f:
    f.write(result)

print("\nVerification:")
with open('/Users/saichaitanya/Desktop/way2news/tests/integration/src/03-comments.integration.spec.ts', 'rb') as f:
    raw2 = f.read()
for m in re.finditer(b"'.repeat", raw2):
    start = m.start()
    line_num = raw2[:start].count(b'\n') + 1
    line_start = raw2.rfind(b'\n', 0, start) + 1
    line_end = raw2.find(b'\n', start)
    line = raw2[line_start:line_end]
    snippet = raw2[start:start+600]
    status_m = re.search(b'expect\\(res\\.status\\)\\.toBe\\((\\d+)\\)', snippet)
    expected = status_m.group(1).decode() if status_m else '?'
    print(f"  Line {line_num} ({expected}): {line!r}")
