import sys, re
from xml.etree import ElementTree as ET
path, want = sys.argv[1], sys.argv[2]
try:
    root = ET.parse(path).getroot()
except Exception:
    print("0 0"); sys.exit(0)
for n in root.iter('node'):
    rid = n.get('resource-id') or ''
    txt = (n.get('text') or '').strip()
    if rid.endswith(':id/' + want) or (txt and txt == want):
        b = re.findall(r'\d+', n.get('bounds') or '')
        if len(b) == 4:
            x1, y1, x2, y2 = map(int, b)
            print(f"{(x1+x2)//2} {(y1+y2)//2}")
            sys.exit(0)
print("0 0")
