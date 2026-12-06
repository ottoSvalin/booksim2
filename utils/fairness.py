"""DAT575 Lab 3: draw how much of the hotspot's ejection bandwidth each source gets, from BookSim's stats_out file.

Run BookSim with pair_stats=1 and stats_out=<file>. The file holds pair_sent: the number of packets
delivered for every source and destination while BookSim measured, and accepted_flits: the rate at
which every node ejected flits over the same time. Each source's throughput is its share of the
packets the hotspot received, times the hotspot's ejection rate. The script shows each source as a
percentage of its fair share, 1/N flits per cycle for N nodes: the hotspot also sends to itself, so
all N nodes share its ejection port. The hotspot is the destination that receives the most packets; it is drawn in
black and left out of the map and the metrics.
Prints, for every file: Jain's fairness index, the worst source and the hotspot's ejection rate
(at most 1.0 flit per cycle; an arbiter can leave the port idle). With --map, it also draws one map per
file; sources below 10 % of the fair share are outlined.

usage: python3 fairness.py [--map out.png] "title1" file1 ["title2" file2 ...]"""
import re, sys, math, matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.colors import LinearSegmentedColormap, TwoSlopeNorm
STARVED = 0.10   # below 10 % of the fair share
cmap = LinearSegmentedColormap.from_list("div", ["#b2182b", "#ef8a62", "#fddbc7", "#f2f2f2", "#d1e5f0", "#67a9cf", "#2166ac"])  # red: below fair share, grey: fair, blue: above


def setting(text, name):
    m = re.search(r"^%" + name + r" = ([^;]+);", text, re.M)
    if not m:
        sys.exit(f"{name} not found in the stats file: is it a stats_out file?")
    return m.group(1).strip()


def load(f):
    t = open(f).read()
    m = re.search(r"^pair_sent\(1,:\) = \[([^\]]*)\]", t, re.M)
    if not m:
        sys.exit(f"{f}: no pair_sent. Run BookSim with pair_stats=1 and stats_out={f}.")
    v = list(map(int, m.group(1).split()))
    n = math.isqrt(len(v))
    k = int(setting(t, "k"))
    if k * k != n:
        sys.exit(f"{f}: {n} nodes, but the script draws a k x k mesh (k = {k}).")
    m = re.search(r"^accepted_flits\(1,:\) = \[([^\]]*)\]", t, re.M)
    if not m:
        sys.exit(f"{f}: no accepted_flits. Is it a stats_out file?")
    acc = list(map(float, m.group(1).split()))
    hot = max(range(n), key=lambda d: sum(v[s * n + d] for s in range(n)))
    total = sum(v[s * n + hot] for s in range(n))                          # includes the hotspot to itself
    eject = acc[hot]                                                       # flits per cycle
    rate = {s: eject * v[s * n + hot] / total for s in range(n)}           # flits per cycle
    fair = 1.0 / n                                                         # all n nodes share the hotspot's port
    src = [s for s in range(n) if s != hot]
    x = [rate[s] for s in src]
    jain = sum(x) ** 2 / (len(x) * sum(a * a for a in x)) if sum(x) > 0 else 0.0
    worst = min(src, key=lambda s: rate[s])
    pct = {s: 100 * rate[s] / fair for s in src}
    return k, hot, pct, jain, worst, rate[worst], eject


USAGE = 'usage: python3 fairness.py [--map out.png] "title1" file1 ["title2" file2 ...]'
args = sys.argv[1:]
out = None
if args[:1] == ["--map"]:
    if len(args) < 2:
        sys.exit(USAGE)
    out, args = args[1], args[2:]
if len(args) < 2 or len(args) % 2 != 0:
    sys.exit(USAGE)
panels = [(t, f, load(f)) for t, f in zip(args[0::2], args[1::2])]
for title, f, (k, hot, pct, jain, worst, wrate, eject) in panels:
    print(f"{title}: Jain {jain:.3f}, worst source: node {worst} at {wrate:.4f} flits/cycle ({pct[worst]:.1f} % of the fair share), "
          f"hotspot ejects {eject:.3f} flits/cycle  ({f})")
if out is None:
    sys.exit(0)
top = max(200, max(max(p[2][2].values()) for p in panels))
norm = TwoSlopeNorm(vmin=0, vcenter=100, vmax=top)
cols = min(3, len(panels)); rws = (len(panels) + cols - 1) // cols
fig, axs = plt.subplots(rws, cols, figsize=(5.4 * cols, 6.0 * rws), facecolor="#fcfcfb")
axs = list(axs.flat) if len(panels) > 1 else [axs]
for ax in axs[len(panels):]: ax.axis("off")
for ax, (title, f, (k, hot, pct, jain, worst, wrate, eject)) in zip(axs, panels):
    for node in range(k * k):
        x, y = node % k, node // k
        if node == hot:
            ax.add_patch(plt.Rectangle((x - 0.46, y - 0.46), 0.92, 0.92, color="#0b0b0b"))
            ax.text(x, y, "hot", ha="center", va="center", fontsize=8, color="#ffffff")
            continue
        p = pct[node]
        ax.add_patch(plt.Rectangle((x - 0.46, y - 0.46), 0.92, 0.92, color=cmap(norm(p)),
                                   ec="#0b0b0b" if p < 100 * STARVED else "none", lw=1.2))
        dark = p < 30 or p > 0.75 * top
        ax.text(x, y, f"{p:.0f}", ha="center", va="center", fontsize=8, color="#ffffff" if dark else "#0b0b0b")
    ax.set_title(f"{title}\nJain {jain:.2f}   worst source {pct[worst]:.0f} % (node {worst})",
                 fontsize=11.5, loc="left", color="#0b0b0b")
    ax.set_xlim(-0.6, k - 0.4); ax.set_ylim(-0.6, k - 0.4); ax.set_aspect("equal"); ax.axis("off")
cb = fig.colorbar(plt.cm.ScalarMappable(norm=norm, cmap=cmap), ax=list(axs), shrink=0.7, pad=0.02)
cb.set_label("% of the fair share (100 = fair; outlined: below 10 %)", color="#52514e")
fig.savefig(out, dpi=130, facecolor="#fcfcfb", bbox_inches="tight")
print(out)
