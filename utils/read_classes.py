#!/usr/bin/env python3
"""
Plot per-class results of BookSim runs with two traffic classes (DAT575 Lab 4).

It reads the per-class blocks ("====== Traffic class N ======") of BookSim's final
statistics. Do not use the "results:" lines: they show class 0's numbers for every class.

Each log is one curve. A log can hold one run, or several runs from load_sweep.sh.
The x-axis is whatever changes between the runs of a log: class 1's offered load,
class 0's offered load, or class 0's peak factor F (computed from burst_alpha and
burst_beta). So keep one log per curve, with only one of these changing in it.

A panel is classN:METRIC (N = 0 or 1), with METRIC one of
    avg     average packet latency        netavg  average network latency
    max     maximum packet latency        netmax  maximum network latency
    thr     throughput
"thr" without a class draws the throughput of both classes in one panel.

Usage examples (from booksim2/):
    # Parts A and B: class 1's load changes, so it is on the x-axis
    python3 utils/read_classes.py none.log prio.log --labels "without QoS,priority" \\
        --limit 200 --out a1.png
    # Task C1: class 0's load changes (one log per setting, class 1 at 0.10)
    python3 utils/read_classes.py none_010.log prio_010.log vns_010.log \\
        --plot class1:avg class1:max class1:thr --ymax auto --out c1_010.png
    # Task C2: F changes (the four runs of a setting appended to one log with >>)
    python3 utils/read_classes.py prio_010.log vns_010.log both_010.log \\
        --plot class0:max class0:netmax class1:max --ymax auto --out c2_010.png
Latencies past the 300-cycle axis are cut off: --ymax auto scales each latency axis
to its largest value, --ymax N sets it to N cycles.
"""
import argparse
import math
import os
import re
import sys

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

# Okabe-Ito colours, readable with colour-vision deficiencies. Each curve also gets its own
# marker and line style, so curves can be told apart without colour.
COLOURS = ["#0072B2", "#E69F00", "#009E73", "#CC79A7", "#D55E00", "#56B4E9", "#F0E442", "#000000"]
MARKERS = ["o", "s", "^", "D", "v", "P", "X", "*"]
LINES = ["-", "--", ":", "-.", (0, (5, 1, 1, 1)), (0, (1, 1)), (0, (3, 1, 1, 1, 1, 1)), (0, (8, 2))]

METRICS = {
    "avg": ("average packet latency", "Packet latency average"),
    "max": ("maximum packet latency", "Packet latency average"),
    "netavg": ("average network latency", "Network latency average"),
    "netmax": ("maximum network latency", "Network latency average"),
    "thr": ("throughput", "Accepted flit rate average"),
}


def split_runs(text):
    """Split a log into runs: load_sweep.sh starts each run with a 'SWEEP: Simulating' line."""
    parts = re.split(r"^SWEEP: Simulating[^\n]*\n", text, flags=re.M)
    return parts[1:] if len(parts) > 1 else parts


def read_params(run):
    """Parameters of a run: the configuration file as printed, then the command-line overrides."""
    params = {}
    m = re.search(r"^BEGIN Configuration File.*?\n(.*?)^END Configuration File", run, re.S | re.M)
    if m:
        for line in m.group(1).splitlines():
            line = line.split("//")[0].strip()
            if "=" in line:
                name, value = line.split("=", 1)
                params[name.strip()] = value.strip().rstrip(";").strip()
    for name, value in re.findall(r"^OVERRIDE Parameter: ([^=\s]+)=(.*)$", run, re.M):
        params[name.strip()] = value.strip()
    return params


def per_class(value, classes=2):
    """'{a,b}' -> ['a', 'b']; a single value applies to every class."""
    value = value.strip()
    if value.startswith("{") and value.endswith("}"):
        return [v.strip() for v in value[1:-1].split(",")]
    return [value] * classes


def peak_factor(params):
    """Class 0's peak factor F = (alpha + beta) / alpha for an on_off source, 1 otherwise."""
    process = per_class(params.get("injection_process", "bernoulli"))[0]
    if process != "on_off":
        return 1.0
    alpha = float(params.get("burst_alpha", 0.5))
    beta = float(params.get("burst_beta", 0.5))
    # Rounded: burst_alpha is usually given with a few decimals (F = 20: 0.001053).
    return round((alpha + beta) / alpha, 1)


def read_stats(run):
    """{class: {metric: value}} from the final statistics, or None if the run did not finish."""
    i = run.find("====== Overall Traffic Statistics ======")
    if i < 0:
        return None
    stats = {}
    for m in re.finditer(r"====== Traffic class (\d+) ======(.*?)(?======|\Z)", run[i:], re.S):
        block = m.group(2)

        def value(pattern):
            mm = re.search(pattern, block, re.S)
            return float(mm.group(1)) if mm else math.nan
        stats[int(m.group(1))] = {
            "avg": value(r"Packet latency average = ([\d.e+-]+)"),
            "max": value(r"Packet latency average = [\d.e+-]+.*?maximum = ([\d.e+-]+)"),
            "netavg": value(r"Network latency average = ([\d.e+-]+)"),
            "netmax": value(r"Network latency average = [\d.e+-]+.*?maximum = ([\d.e+-]+)"),
            "thr": value(r"Accepted flit rate average = ([\d.e+-]+)"),
        }
    return stats


def read_log(path):
    """All finished runs of a log, as dicts with the offered rates, F and the statistics."""
    with open(path, errors="replace") as fh:
        text = fh.read()
    runs = []
    for run in split_runs(text):
        stats = read_stats(run)
        if stats is None:
            continue
        params = read_params(run)
        rates = [float(r) for r in per_class(params.get("injection_rate", "nan"))]
        runs.append({"rates": rates, "F": peak_factor(params), "stats": stats})
    return runs


def x_of(run, x):
    return run["F"] if x == "F" else run["rates"][int(x)]


AXES = (("1", "class 1's load"), ("0", "class 0's load"), ("F", "F"))


def changing(runs):
    """The quantities that change between the runs of one log: "1", "0" and/or "F"."""
    return [x for x, _ in AXES if len({round(x_of(r, x), 6) for r in runs}) > 1]


def build_curve(label, runs, x):
    """One curve: the runs of one log, sorted by x."""
    points = {}
    for run in runs:
        key = round(x_of(run, x), 6)
        if key in points:
            print(f"Warning: {label}: more than one run at x = {key:g}; keeping the first")
            continue
        points[key] = run
    return label, [(k, points[k]) for k in sorted(points)]


def parse_panel(spec):
    if spec == "thr":
        return (None, "thr")
    cls, _, metric = spec.partition(":")
    if cls not in ("class0", "class1") or metric not in METRICS:
        raise argparse.ArgumentTypeError(
            f"bad panel '{spec}': use class0:METRIC or class1:METRIC, e.g. class0:max, or thr")
    return (int(cls[-1]), metric)


def x_label(x):
    if x == "F":
        return "Class 0 peak factor F"
    return f"Class {x} offered load (flits/node/cycle)"


def plot(curves, panels, x, ymax, limit, title):
    n = len(panels)
    rows, cols = (2, 2) if n == 4 else (1, n)
    fig, axes = plt.subplots(rows, cols, figsize=(6 * cols, 4.6 * rows), squeeze=False)
    axes = [a for row in axes for a in row]

    for ax, (cls, metric) in zip(axes, panels):
        classes = [0, 1] if cls is None else [cls]
        top = 0.0
        for i, (label, points) in enumerate(curves):
            if not points:
                continue
            xs = [p[0] for p in points]
            for c in classes:
                ys = [p[1]["stats"].get(c, {}).get(metric, math.nan) for p in points]
                style = dict(color=COLOURS[i % 8], marker=MARKERS[i % 8], markersize=5,
                             linestyle=LINES[i % 8])
                name = label
                if cls is None:
                    name = f"class {c}, {label}"
                    if c == 1:
                        style.update(linestyle=":", markerfacecolor="white")
                ax.plot(xs, ys, label=name, **style)
                top = max([top] + [y for y in ys if not math.isnan(y)])
        what = METRICS[metric][0]
        if metric == "thr":
            if x != "F" and int(x) in classes:
                xmax = max(p[0] for _, pts in curves for p in pts)
                ax.plot([0, xmax], [0, xmax], color="grey", linestyle="--", linewidth=0.8,
                        label="throughput = offered load")
                top = max(top, xmax)
            ax.set_ylim(0, 1.05 * top if top > 0 else 1)
            ax.set_title(f"Throughput of each class" if cls is None else f"Class {cls}'s throughput")
            ax.set_ylabel("Throughput (flits/node/cycle)" if cls is None
                          else f"Class {cls} throughput (flits/node/cycle)")
        else:
            if ymax is None:                  # auto: fit the largest value (and the limit)
                if limit is not None and cls == 0 and metric == "max":
                    top = max(top, limit)
                ax.set_ylim(0, 1.05 * top if top > 0 else 1)
            else:
                ax.set_ylim(0, ymax)
            if limit is not None and cls == 0 and metric == "max":
                ax.axhline(limit, color="black", linestyle=(0, (6, 3)), linewidth=1,
                           label=f"latency limit ({limit:g})")
            ax.set_title(f"Class {cls}'s {what}")
            ax.set_ylabel(f"Class {cls} {what} (cycles)")
        ax.set_xlim(left=0)
        ax.set_xlabel(x_label(x))
        ax.grid(True, linewidth=0.4)
        ax.legend(fontsize=7)
    for ax in axes[n:]:
        ax.set_visible(False)
    if title:
        fig.suptitle(title)
    fig.tight_layout()
    return fig


def print_table(label, points, x):
    head = "F" if x == "F" else f"class {x} load"
    print(f"\n{label}")
    print(f"{head:>13} | {'class 0: avg':>12} {'max':>7} {'net max':>8} {'thr':>7}"
          f" | {'class 1: avg':>12} {'max':>7} {'net max':>8} {'thr':>7}")
    for key, run in points:
        cells = []
        for c in (0, 1):
            s = run["stats"].get(c, {})
            cells.append(f"{s.get('avg', math.nan):>12.1f} {s.get('max', math.nan):>7.0f} "
                         f"{s.get('netmax', math.nan):>8.0f} {s.get('thr', math.nan):>7.4f}")
        print(f"{key:>13g} | {cells[0]} | {cells[1]}")


def main():
    parser = argparse.ArgumentParser(
        description="Plot per-class BookSim results (two traffic classes).",
        formatter_class=argparse.RawDescriptionHelpFormatter, epilog=__doc__)
    parser.add_argument("logs", nargs="*", help="log files, one curve each")
    parser.add_argument("--labels", help="one label per log, separated by commas "
                                         "(default: file names)")
    parser.add_argument("--plot", nargs="+",
                        default=["class0:avg", "class0:max", "class1:avg", "thr"],
                        metavar="PANEL", help="panels, classN:METRIC or thr "
                        "(default: class0:avg class0:max class1:avg thr)")
    parser.add_argument("--ymax", default="300",
                        help="latency axis limit in cycles, or 'auto' to fit each panel's "
                             "largest value (default: 300)")
    parser.add_argument("--limit", type=float,
                        help="draw the latency limit on class 0's maximum latency, e.g. 200")
    parser.add_argument("--title", help="title above the figure")
    parser.add_argument("--out", default="classes.png", help="output image (default: classes.png)")
    args = parser.parse_args()

    if args.ymax == "auto":
        ymax = None
    else:
        try:
            ymax = float(args.ymax)
        except ValueError:
            parser.error(f"bad --ymax '{args.ymax}': use a number of cycles or auto")
    try:
        panels = [parse_panel(p) for p in args.plot]
    except argparse.ArgumentTypeError as e:
        parser.error(str(e))

    if not args.logs:
        parser.error("give at least one log file")
    missing = [p for p in args.logs if not os.path.isfile(p)]
    if missing:
        parser.error(f"no such file: {', '.join(missing)}")

    labels = args.labels.split(",") if args.labels else []
    if labels and len(labels) != len(args.logs):
        parser.error(f"--labels gives {len(labels)} labels for {len(args.logs)} logs: "
                     "give one label per log, separated by commas "
                     "(a label cannot contain a comma)")
    logs = []
    for i, path in enumerate(args.logs):
        label = labels[i] if i < len(labels) else os.path.splitext(os.path.basename(path))[0]
        runs = read_log(path)
        if not runs:
            print(f"Warning: no finished runs in {path}")
            continue
        logs.append((label, path, runs))
    if not logs:
        print("No runs to plot (check the files).")
        sys.exit(1)

    # The x-axis: what changes between the runs of each log (class 1's load if nothing does).
    names = dict(AXES)
    found = set()
    for label, path, runs in logs:
        ch = changing(runs)
        if len(ch) > 1:
            parser.error(f"in {path}, " + " and ".join(names[c] for c in ch) + " both change: "
                         "keep one log per curve, with only one of them changing")
        found.update(ch)
    if len(found) > 1:
        parser.error("the logs change different things (" + ", ".join(names[c] for c in sorted(found))
                     + "): plot logs of one kind together")
    x = found.pop() if found else "1"
    curves = [build_curve(label, runs, x) for label, path, runs in logs]

    for label, points in curves:
        print_table(label, points, x)

    fig = plot(curves, panels, x, ymax, args.limit, args.title)
    os.makedirs(os.path.dirname(os.path.abspath(args.out)), exist_ok=True)
    fig.savefig(args.out, dpi=150)
    print(f"\nSaved to {args.out}")


if __name__ == "__main__":
    main()
