#!/usr/bin/env python3
"""Repair the systematic HTML corruption in the verification READMEs.

A generator script inserted `<div align="center">` strings mid-tag, displacing
the tails (img attributes, summary closers, heading suffixes) a few lines
below. This script restores each damaged spot using the originals recovered
from commit 98a764e0 plus the displaced fragments still present in the files.

Idempotent: running it again on repaired files changes nothing.
"""
import sys

failures = []


def load(path):
    with open(path, encoding='utf-8') as f:
        return f.read().split('\n')


def save(path, lines):
    with open(path, 'w', encoding='utf-8') as f:
        f.write('\n'.join(lines))


def find_one(lines, needle, label):
    hits = [i for i, ln in enumerate(lines) if needle in ln]
    if len(hits) > 1:
        failures.append(f'{label}: anchor found {len(hits)} times: {needle[:70]!r}')
        return None
    return hits[0] if hits else None


def replace_range(lines, start_needle, end_needle, replacement, label, end_offset=0):
    a = find_one(lines, start_needle, f'{label}/start')
    b = find_one(lines, end_needle, f'{label}/end')
    if a is None or b is None:
        return lines  # already repaired (or unexpected): leave untouched
    if b < a:
        failures.append(f'{label}: end anchor before start anchor')
        return lines
    print(f'  repaired {label} (lines {a + 1}-{b + 1 + end_offset})')
    return lines[:a] + replacement + lines[b + 1 + end_offset:]


def insert_before(lines, anchor_needle, stop_needle, insertion, label):
    a = find_one(lines, anchor_needle, f'{label}/anchor')
    if a is None:
        return lines
    ins_imgs = {ln for ln in insertion if ln.startswith('<img')}
    for i in range(a + 1, len(lines)):
        if stop_needle in lines[i]:
            # idempotency: skip if an insertion image already sits between
            # the anchor and the stop line (i.e. we inserted it before)
            if any(ln in ins_imgs for ln in lines[a + 1:i]):
                return lines
            print(f'  repaired {label} (inserted before line {i + 1})')
            return lines[:i] + insertion + lines[i:]
    failures.append(f'{label}: stop anchor not found: {stop_needle[:60]!r}')
    return lines


# ═══════════════ verification/README.md ═══════════════
P = 'verification/README.md'
L = load(P)

L = replace_range(
    L,
    '<summary><b>Why the genus is a triangular number<div align="center">',
    ' — the three independent readings</b></summary>',
    ['<summary><b>Why the genus is a triangular number — the three independent readings</b></summary>'],
    'genus summary')

L = insert_before(
    L,
    'is literally how the census loops are written in C, Rust, Fortran and Julia.',
    '</details>',
    [
        '',
        '<div align="center">',
        '<img src="assets/charts/genus_ladder.png" width="80%" alt="The genus curve (N-1)(N-2)/2 with the four stand points 3, 15, 91, 406 marked in gold">',
        '<p><sub>The ladder of genera — the triangular curve with the four stand points.</sub></p>',
        '</div>',
        '',
        '<div align="center">',
        '<img src="assets/gifs/fermat_ladder.gif" width="78%" alt="Animated GIF: the genus curve is drawn degree by degree, then the four stand points pop in — g(4)=3, g(7)=15, g(15)=91, g(30)=406">',
        '</div>',
        '',
    ],
    'genus images')

L = replace_range(
    L,
    '<img src="assets/charts/census_conductors.png"<div align="center">',
    '<p><sub>The two census tables as exact bar charts — the gold dashed line is the genus each sum must land on.</sub></p>',
    [
        '<img src="assets/charts/census_conductors.png" width="92%" alt="Bar charts of the exact h_d values for stands N=15 (1, 6, 84 — summing to 91) and N=30 (1, 6, 9, 30, 84, 276 — summing to 406), with the genus level marked">',
        '<img src="assets/charts/census_cumulative.png" width="94%" alt="Three staircases: the running sum of h_d climbing conductor by conductor to the genus for stands 7, 15, 30">',
        '<p><sub>The two census tables as exact bar charts — the gold dashed line is the genus each sum must land on; the staircase climbs conductor by conductor to the genus (stands 7, 15, 30).</sub></p>',
        '</div>',
        '',
        '<div align="center">',
        '<img src="assets/gifs/mobius_inversion.gif" width="82%" alt="Animated GIF: the Mobius inversion table of stand N=30 fills in row by row, each h(d) bucket accumulating its mu-weighted terms, ending with the master identity sum 406">',
        '</div>',
    ],
    'census charts', end_offset=1)

L = replace_range(
    L,
    '<summary><b>The generating rule — where each h_d comes from<div align="center">',
    ' (Möbius inversion)</b></summary>',
    ['<summary><b>The generating rule — where each h_d comes from (Möbius inversion)</b></summary>'],
    'mobius summary')

L = insert_before(
    L,
    '#c6--c7-the-möbius-machine-and-the-master-identity).',
    '</details>',
    [
        '',
        '<div align="center">',
        '<img src="assets/charts/mobius_values.png" width="86%" alt="Bar chart of mu(n) for n = 1..30: green +1, orange -1, gray 0, with the divisors of 30 marked">',
        '<p><sub>μ(1) … μ(30) — the arithmetic engine the inversion runs on; the gold markers are the stand\'s divisors.</sub></p>',
        '</div>',
        '',
        '<div align="center">',
        '<img src="assets/banners/mu_strip.svg" width="88%" alt="The Mobius strip: mu(n) for n = 1..30 as a vertical-bar strip, green +1, orange -1, gray dashes 0, gold dots over the divisors of 30">',
        '</div>',
        '',
        '<div align="center">',
        '<img src="assets/gifs/conductor_lattice.gif" width="66%" alt="Animated GIF: the divisor lattice of 30 reveals node by node with mu, c and h values, closing on the sum 406">',
        '</div>',
        '',
        '<div align="center">',
        '<img src="assets/charts/census_tree.png" width="64%" alt="Static divisor lattice of 30 annotated with mu, c and h — the census\'s whole world">',
        '</div>',
        '',
    ],
    'mobius images')

for heading in [
    '### 2.3 The stand discriminant and the SNF type',
    '### 2.4 The Klein quartic integers',
    '### 2.5 The Arf census of theta-characteristics (errata E8)',
    '### 4.0 🐍 Python 3 — the reference stack',
    '### 4.1 🟣 Lean 4 — the kernel',
]:
    i = find_one(L, heading + '<div align="center">', f'heading {heading[:30]}')
    if i is not None:
        L[i] = heading
        print(f'  repaired heading: {heading[:50]}')

L = replace_range(
    L,
    '91 · 406 · 15 · 3<div align="center">',
    '        genera (N = 15, 30, 7, 4)',
    ['91 · 406 · 15 · 3        genera (N = 15, 30, 7, 4)'],
    'identity text line')

i = find_one(L, 'rank_ℚ(49×49) = 20', 'identity fence')
if i is not None and i + 1 < len(L) and L[i + 1].strip() == '```':
    ins = [
        '',
        '<img src="assets/charts/identity_magnitudes.png" width="80%" alt="Log-scale bar chart of every identity value from 3 to 1265625">',
        '<p><sub>The numeric span of the identity set — six orders of magnitude, all exact.</sub></p>',
        '',
        '<div align="center">',
        '<img src="assets/gifs/klein_chain.gif" width="72%" alt="Animated GIF: the six Klein integer identities light up one by one, ending at disc(v^2+7v+14) = -7">',
        '</div>',
        '',
    ]
    if L[i + 2:i + 2 + len(ins)] != ins:
        L = L[:i + 2] + ins + L[i + 2:]
        print('  repaired identity charts (inserted after the fence)')

L = replace_range(
    L,
    '    RS-->>LAB: exit 0 · 32 PASS',
    '    Note over LAB: any exit ≠ 0 → aggregate exit 1, CI stops',
    [
        '    RS-->>LAB: exit 0 · 32 PASS',
        '    Note over LAB: any exit ≠ 0 → aggregate exit 1, CI stops',
    ],
    'mermaid html removal')

i = find_one(L, 'aggregate exit 1, CI stops', 'mermaid fence')
if i is not None and i + 1 < len(L) and L[i + 1].strip() == '```':
    ins = [
        '',
        '<img src="assets/gifs/ci_timeline.gif" width="86%" alt="Animated GIF: the CI aggregation — six lanes run staggered, each lands an exit-0 stamp, the aggregate lane turns fully green">',
        '',
    ]
    if L[i + 2:i + 2 + len(ins)] != ins:
        L = L[:i + 2] + ins + L[i + 2:]
        print('  repaired ci_timeline.gif (moved after the fence)')

L = replace_range(
    L,
    '<img src="assets/charts/precision_ladder.png"<div align="center">',
    ' width="88%" alt="Horizontal log-scale chart: acceptance thresholds of the Julia panel (1e-25, 1e-25, 1e-30, 1e-30) vs documented achievements (5.8e-35 tanh-sinh, 3.9e-36 Python, 1e-36 Stirling)">',
    [
        '<img src="assets/charts/precision_ladder.png" width="88%" alt="Horizontal log-scale chart: acceptance thresholds of the Julia panel (1e-25, 1e-25, 1e-30, 1e-30) vs documented achievements (5.8e-35 tanh-sinh, 3.9e-36 Python, 1e-36 Stirling)">',
        '<img src="assets/gifs/tanhsinh_nodes.gif" width="78%" alt="Animated GIF: the uniform tau grid flows into the endpoint-clustered u grid of the tanh-sinh map, with the panel constants K=125, h=0.048">',
        '<p><sub>The precision ladder: acceptance thresholds (violet) against documented achievements (green) — the panel never sets a threshold it cannot honestly reach.</sub></p>',
        '</div>',
        '',
        '<div align="center">',
        '<img src="assets/gifs/reflection_ladder.gif" width="78%" alt="Animated GIF: the 14 reflection-ladder points appear one by one, each with its real residual computed at 50 dps, all under the 1e-30 threshold">',
        '</div>',
        '',
        '<div align="center">',
        '<img src="assets/gifs/adaptive_tanhsinh.gif" width="78%" alt="Animated GIF: the adaptive tanh-sinh halves its step h again and again, the error estimate drops double-exponentially to the 1e-90 target at prec=100">',
        '</div>',
        '',
        '<div align="center">',
        '<img src="assets/charts/phase_table.png" width="60%" alt="The 15x15 addition table (r+s) mod 15: the phase law as a picture, every cell an exact phase the quadrature lands on">',
        '<p><sub>The phase law as a picture — (r + s) mod 15, the exact phases the quadrature must land on.</sub></p>',
        '</div>',
        '',
        '<div align="center">',
        '<img src="assets/gifs/radical_tower.gif" width="76%" alt="Animated GIF: the radical tower of b_Ch(15) and b_Ch(30) — Q, Q(sqrt5), beta = sqrt(30∓6sqrt5), x, b; the exact layer 4^4 P(x) = 0, GF(2)-irreducibility, rel < 1e-30 at prec=50">',
        '<p><sub>The radical tower of the b_Ch coefficients (master tasks T05/T19) — exact layer over ℤ[√5][√D], numeric layer at prec = 50, threshold 1e−30.</sub></p>',
        '</div>',
        '',
        '<div align="center">',
        '<img src="assets/gifs/phase_wheel.gif" width="62%" alt="Animated GIF: the circle of 15th roots of unity with the phase-law arc sweeping through the (r, s) combinations">',
        '</div>',
    ],
    'precision region', end_offset=2)

L = replace_range(
    L,
    '<summary><b>How to read the matrix honestly<div align="center">',
    ' (what — does and does not mean)</b></summary>',
    ['<summary><b>How to read the matrix honestly (what — does and does not mean)</b></summary>'],
    'matrix summary')

L = insert_before(
    L,
    '+ 52 theorems & 29 examples (Lean) + the V1–V9 protocol (Python).',
    '</details>',
    [
        '',
        '<div align="center">',
        '<img src="assets/charts/coverage_matrix.png" width="72%" alt="The full coverage matrix as a heatmap: 41 identity rows x 6 stacks, cyan exact checks, violet analytic, dark = not this stack\'s layer">',
        '<p><sub>The matrix as a picture — one glance shows the division of epistemic labor.</sub></p>',
        '</div>',
        '',
    ],
    'matrix image')

# the five heading-carried div openers: the img line below each heading lost
# its own <div align="center"> opener
needles = [
    '<img src="assets/gifs/snf_product.gif"',
    '<img src="assets/banners/klein_rosette.svg"',
    '<img src="assets/gifs/arf_grid.gif"',
    '<img src="assets/banners/banner_python.svg"',
    '<img src="assets/banners/v1v9_pipeline.svg"',
]
count = 0
out = []
for ln in L:
    if any(ln.startswith(n) for n in needles) and (not out or out[-1].strip() != '<div align="center">'):
        out.append('<div align="center">')
        count += 1
    out.append(ln)
if count:
    L = out
    print(f'  repaired {count} div openers')

save(P, L)

# ═══════════════ stack banner tables ═══════════════
for stack in ['rust', 'julia', 'c', 'fortran']:
    P = f'verification/{stack}/README.md'
    L = load(P)
    a = find_one(L, f'banner_{stack}.svg"<table><tr>', f'{stack} banner')
    b = find_one(L, ' width="100%" alt=', f'{stack} orphan')
    if a is None or b is None:
        continue
    orphan = L[b].strip()
    L[a] = f'<img src="../assets/banners/banner_{stack}.svg" {orphan}>'
    del L[b]
    save(P, L)
    print(f'  repaired {stack} banner')

# ═══════════════ verification/c/README.md ═══════════════
P = 'verification/c/README.md'
L = load(P)
L = replace_range(
    L,
    '<summary><b>Why exact and not float?<div align="center">',
    ' The 2-primary fingerprint</b></summary>',
    ['<summary><b>Why exact and not float? The 2-primary fingerprint</b></summary>'],
    'c summary')

if not any('k3_modp_ranks.png' in ln for ln in L):
    i = find_one(L, '[heatmap](../assets/charts/k3_gram_heatmap.png).', 'c heat anchor')
    if i is not None:
        j = next((j for j in range(i, len(L)) if L[j].strip() == '</details>'), None)
        if j is not None:
            ins = [
                '',
                '<div align="center">',
                '<img src="../assets/charts/k3_modp_ranks.png" width="70%" alt="Bar chart of the K3 matrix rank mod p: 18 at p=2, 20 at p=3,5,7,101, with the rank-over-Q line at 20">',
                '<p><sub>The mod-p profile — the eliminator\'s fingerprint, recomputed independently.</sub></p>',
                '</div>',
                '',
            ]
            L = L[:j] + ins + L[j:]
            print('  repaired c mod-p image')

L = replace_range(
    L,
    'A verification panel is only as good as its sensitivity.<div align="center">',
    'honesty test: for each plausible mistake, which checks *should* fire?',
    [
        'A verification panel is only as good as its sensitivity — this table is the',
        'honesty test: for each plausible mistake, which checks *should* fire?',
        '',
        '<div align="center">',
        '<img src="../assets/gifs/mutation_map.gif" width="84%" alt="Animated GIF: each plausible mutation flashes red with the exact checks that fire — wrong gcd, mod-4 sign, 105^3 typo, SNF swap, Arf sign, post-overflow lcm">',
        '</div>',
    ],
    'c mutation map')
save(P, L)

print()
if failures:
    print('ANCHOR FAILURES (files left untouched):')
    for f in failures:
        print('  !', f)
    sys.exit(1)
print('All repairs applied (or already present).')
