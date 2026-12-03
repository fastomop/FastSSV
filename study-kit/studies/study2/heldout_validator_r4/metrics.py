import json, collections, sys
S = sys.argv[1]
with open(f'{S}/round0.json') as fh:
    rows = json.load(fh)
def pct(a, b): return f"{a}/{b} = {a/b:.1%}" if b else "0/0"
for name in ('frozen', 'r4'):
    with open(f'{S}/{name}_out.json') as fh:
        res = json.load(fh)
    print(f"\n######## {name}")
    for ep in ('synthea', 'mimic'):
        idx = [i for i, r in enumerate(rows) if r['endpoint'] == ep]
        bad = lambda i: (not rows[i]['executes']) or (not rows[i]['correct'])
        err = [i for i in idx if any(s == 'ERROR' for _, s, _ in res[i])]
        warn_only = [i for i in idx if res[i] and i not in set(err)]
        clean = [i for i in idx if not res[i]]
        fails = [i for i in idx if not rows[i]['executes']]
        base = sum(map(bad, idx))
        print(f"-- {ep}: n={len(idx)}, bad (fails or wrong) {pct(base, len(idx))}")
        print(f"   ERROR flagged {len(err)}: bad {pct(sum(map(bad, err)), len(err))}; fails {pct(sum(not rows[i]['executes'] for i in err), len(err))}")
        print(f"   recall of execution failures (ERROR): {pct(sum(i in set(err) for i in fails), len(fails))}")
        print(f"   warning-only {len(warn_only)}: bad {pct(sum(map(bad, warn_only)), len(warn_only))}")
        print(f"   no finding {len(clean)}: bad {pct(sum(map(bad, clean)), len(clean))}")
        per = collections.defaultdict(lambda: [0, 0])
        for i in idx:
            for rid in {r for r, s, _ in res[i] if s == 'ERROR'}:
                per[rid][0] += 1
                per[rid][1] += bad(i)
        for rid, (n, b) in sorted(per.items(), key=lambda kv: -kv[1][0])[:12]:
            print(f"     E {rid}: {n} flagged, {b} bad ({b/n:.0%})")
