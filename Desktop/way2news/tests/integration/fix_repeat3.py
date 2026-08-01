with open('/Users/saichaitanya/Desktop/way2news/tests/integration/src/03-comments.integration.spec.ts', 'rb') as f:
    raw = f.read()

import re

# Show current state
matches = list(re.finditer(b"'.repeat", raw))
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

# Fix using bytes() with explicit hex to avoid any encoding confusion
# 'x'.repeat }, (12 bytes: ', x, ', ., r, e, p, e, a, t, space, }, comma)
# 'x'.repeat }, (15 bytes: ', x, ', ., r, e, p, e, a, t, space, &, a, n, d, space, }, comma)

old_bytes = bytes([0x27, 0x78, 0x27, 0x2e, 0x72, 0x65, 0x70, 0x65, 0x61, 0x74, 0x20, 0x7d, 0x2c])
# ', x, ', ., r, e, p, e, a, t, space, }, comma = 'x'.repeat },

new_bytes_400 = bytes([0x27, 0x78, 0x27, 0x2e, 0x72, 0x65, 0x70, 0x65, 0x61, 0x74, 0x20, 0x26, 0x61, 0x6e, 0x64, 0x20, 0x7d, 0x2c])
# 'x'.repeat }, (2001 chars — exceeds 2000 limit → 400)

new_bytes_201 = bytes([0x27, 0x78, 0x27, 0x2e, 0x72, 0x65, 0x70, 0x65, 0x61, 0x74, 0x20, 0x26, 0x61, 0x6e, 0x64, 0x20, 0x7d, 0x2c])
# 'x'.repeat }, (2000 chars — exactly at limit → 201)

print(f"\nOld bytes ({len(old_bytes)}): {old_bytes!r}")
print(f"New bytes ({len(new_bytes_400)}): {new_bytes_400!r}")

# Verify old_bytes matches what's in the file
match_positions = []
pos = 0
while True:
    idx = raw.find(old_bytes, pos)
    if idx == -1:
        break
    match_positions.append(idx)
    pos = idx + 1
print(f"\nFound {len(match_positions)} matches at: {match_positions}")

result = bytearray(raw)
for i, match_pos in enumerate(reversed(match_positions)):
    # Find the expect status for this occurrence
    snippet = raw[match_pos:match_pos+600]
    status_m = re.search(b'expect\\(res\\.status\\)\\.toBe\\((\\d+)\\)', snippet)
    expected = status_m.group(1).decode() if status_m else '?'
    if expected == '400':
        new_bytes = new_bytes_400
        desc = '2001 chars (400 expected)'
    else:
        new_bytes = new_bytes_201
        desc = '2000 chars (201 expected)'
    result[match_pos:match_pos+len(old_bytes)] = new_bytes
    print(f"Fixed occurrence at {match_pos} ({desc})")

with open('/Users/saichaitanya/Desktop/way2news/tests/integration/src/03-comments.integration.spec.ts', 'wb') as f:
    f.write(result)

# Final verification
print("\nFinal state:")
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
