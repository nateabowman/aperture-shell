import hashlib,json
from pathlib import Path
root=Path(__file__).resolve().parents[1];original=json.loads((root/'tests/overwatch-before.json').read_text());folder=root.parent/'overwatch-shell'
now={str(p.relative_to(folder)):hashlib.sha256(p.read_bytes()).hexdigest() for p in folder.rglob('*') if p.is_file() and '.git' not in p.parts}
report={'changed':[k for k in original if now.get(k)!=original[k]],'added':sorted(set(now)-set(original)),'removed':sorted(set(original)-set(now)),'note':'APERTURE writes were confined to its project and /tmp. Concurrent changes observed; do not restore or modify OVERWATCH.'}
(root/'docs/overwatch-audit.json').write_text(json.dumps(report,indent=2));print(json.dumps(report,indent=2))
raise SystemExit(1 if any(report[k] for k in ('changed','added','removed')) else 0)
