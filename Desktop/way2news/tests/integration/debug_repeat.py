with open('/Users/saichaitanya/Desktop/way2news/tests/integration/src/03-comments.integration.spec.ts', 'rb') as f:
    raw = f.read()

import re
matches = list(re.finditer(b"'.repeat", raw))
print(f"Found {len(matches)} occurrences")

for i, m in enumerate(matches):
    start = m.start()
    # line number
    line_num = raw[:start].count(b'\n') + 1
    # full line bytes
    line_start = raw.rfind(b'\n', 0, start) + 1
    line_end = raw.find(b'\n', start)
    line = raw[line_start:line_end]
    # check for presence of parentheses after repeat
    after_repeat = raw[m.end():m.end()+10]
    print(f"\n[{i}] byte pos {start}, line {line_num}")
    print(f"  Line bytes: {line!r}")
    print(f"  After repeat: {after_repeat!r}")
    # what comes after 'repeat' in the line?
    repeat_pos = line.find(b"'.repeat")
    after = line[repeat_pos+8:repeat_pos+20]  # 8 = len("'.repeat")
    print(f"  After '.repeat' in line: {after!r}")
    # find expected status
    snippet = raw[start:start+500]
    status_m = re.search(b'expect\\(res\\.status\\)\\.toBe\\((\\d+)\\)', snippet)
    expected = status_m.group(1).decode() if status_m else '?'
    print(f"  Expected status: {expected}")

# Now fix both
# [0] expected 400 -> 2001 chars
# [1] expected 201 -> 2000 chars
result = bytearray(raw)
replacements = [
    (b"'.repeat }", b"'.repeat ", matches[0].start()),   # test expects 400 -> exceeds 2000
    (b"'.repeat }", b"'.repeat ", matches[1].start()),   # test expects 201 -> exactly 2000
]

# Apply from end to start to preserve earlier positions
for old_pat, new_pat, pos in reversed(replacements):
    idx = result.rfind(old_pat, 0, pos + 20)
    if idx >= pos - 5 and idx <= pos + 5:
        result[idx:idx+len(old_pat)] = new_pat
        print(f"Fixed at byte pos {idx}")
    else:
        print(f"NOT FOUND near pos {pos}: found at {idx}")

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
    snippet = raw2[start:start+500]
    status_m = re.search(b'expect\\(res\\.status\\)\\.toBe\\((\\d+)\\)', snippet)
    expected = status_m.group(1).decode() if status_m else '?'
    print(f"  Line {line_num} ({expected}): {line!r}")
