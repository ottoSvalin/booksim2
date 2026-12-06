#!/usr/bin/env python3
"""
Usage example:
    utils/sweep.sh src/booksim runfiles/baseline_mesh8x8.cfg > mesh.log
    python3 utils/read_stats.py mesh.log
    python3 utils/read_stats.py mesh.log torus.log --out compare.png
    python3 utils/read_stats.py mesh.log --plot latency
    python3 utils/read_stats.py mesh.log --capacity 0.5     # 8x8 mesh
    python3 utils/read_stats.py hotspot.log --plot throughput --min sent
"""
import argparse
import os
import sys

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

F_OFFERED_PACKETS = 3
F_AVG_LATENCY = 5
F_MIN_SENT_FLITS = 22
F_MIN_ACCEPTED_FLITS = 25
F_ACCEPTED_FLITS = 26
F_PACKET_SIZE = 28


def split_csv(line):
    """Split on commas, except inside brackets (e.g. hotspot({{0,1},{1,1}}))."""
    fields, depth, current = [], 0, ""
    for ch in line:
        if ch in "({[":
            depth += 1
        elif ch in ")}]":
            depth -= 1
        if ch == "," and depth == 0:
            fields.append(current)
            current = ""
        else:
            current += ch
    fields.append(current)
    return fields


def read_log(path, minimum="accepted"):
    """Return a list of (offered, latency, accepted, min_rate), sorted by offered.

    min_rate is the minimum accepted rate over nodes, or with minimum="sent" the
    minimum sent rate. offered, accepted and min_rate are in flits/node/cycle.
    A rate that appears more than once keeps its first result.
    """
    points = {}
    with open(path) as fh:
        for line in fh:
            if not line.startswith("results:"):
                continue
            fields = split_csv(line.strip())
            if len(fields) <= F_PACKET_SIZE:
                continue
            offered = float(fields[F_OFFERED_PACKETS]) * float(fields[F_PACKET_SIZE])
            if offered in points:
                continue
            points[offered] = (offered,
                               float(fields[F_AVG_LATENCY]),
                               float(fields[F_ACCEPTED_FLITS]),
                               float(fields[F_MIN_SENT_FLITS if minimum == "sent"
                                            else F_MIN_ACCEPTED_FLITS]))
    return [points[k] for k in sorted(points)]


def scale(points, capacity):
    """Express offered, accepted and min_accepted as a fraction of capacity (if given)."""
    if not capacity:
        return points
    return [(o / capacity, lat, a / capacity, m / capacity) for o, lat, a, m in points]


def print_table(label, points, capacity, minimum="accepted"):
    unit = "(frac.)" if capacity else "(flits)"
    min_head = "min sent" if minimum == "sent" else "min acc."
    print(f"\n{label}")
    print(f"{'offered':>10} {'latency':>10} {'accepted':>10} {min_head:>10}")
    print(f"{unit:>10} {'(cycles)':>10} {unit:>10} {unit:>10}")
    for offered, latency, accepted, min_accepted in points:
        print(f"{offered:>10.4f} {latency:>10.1f} {accepted:>10.4f} {min_accepted:>10.4f}")


def plot(curves, ymax=None, which="both", capacity=None, minimum="accepted"):
    if capacity:
        offered_label = "Offered traffic (fraction of capacity)"
        accepted_label = "Throughput (fraction of capacity)"
    else:
        offered_label = "Offered traffic (flits/node/cycle)"
        accepted_label = "Throughput (flits/node/cycle)"
    show_latency = which in ("latency", "both")
    show_throughput = which in ("throughput", "both")
    columns = 2 if which == "both" else 1
    fig, axes = plt.subplots(1, columns, figsize=(6.5 * columns, 5), squeeze=False)
    axes = list(axes[0])
    ax_lat = axes[0] if show_latency else None
    ax_thr = axes[-1] if show_throughput else None

    max_offered = 0.0
    max_accepted = 0.0
    for label, points in curves:
        offered = [p[0] for p in points]
        latency = [p[1] for p in points]
        accepted = [p[2] for p in points]
        min_accepted = [p[3] for p in points]
        if ax_lat:
            ax_lat.plot(offered, latency, marker="o", label=label)
        if ax_thr:
            line, = ax_thr.plot(offered, accepted, marker="o", label=label)
            ax_thr.plot(offered, min_accepted, color=line.get_color(), linestyle=":",
                        linewidth=1.5)
        max_offered = max(max_offered, max(offered))
        max_accepted = max(max_accepted, max(accepted))

    if ax_lat:
        # Latency explodes past saturation; cut the axis so the low-load part stays readable.
        # Default limit: 4x the lowest zero-load latency (latency at the lowest offered load)
        # over all curves.
        if ymax is None:
            ymax = 4 * min(points[0][1] for _, points in curves)
        ax_lat.set_ylim(0, ymax)
        # Stop the x axis at the first point where the last curve leaves the plot, so the
        # visible part fills the width.
        xmax = 0.0
        for _, points in curves:
            above = [p[0] for p in points if p[1] > ymax]
            xmax = max(xmax, above[0] if above else points[-1][0])
        ax_lat.set_xlim(0, 1.05 * xmax)
        ax_lat.set_title("Latency vs. offered load")
        ax_lat.set_xlabel(offered_label)
        ax_lat.set_ylabel("Average packet latency (cycles)")

    if ax_thr:
        # Accepted = offered until the network saturates.
        ax_thr.plot([0, max_offered], [0, max_offered], color="grey", linestyle="--",
                    linewidth=0.8, label="accepted = offered")
        ax_thr.plot([], [], color="black", linestyle=":", linewidth=1.5,
                    label="minimum sent over nodes" if minimum == "sent"
                    else "minimum over nodes")
        # Same range on both axes, so accepted = offered is the 45-degree diagonal.
        top = 1.05 * max(max_offered, max_accepted)
        ax_thr.set_xlim(0, top)
        ax_thr.set_ylim(0, top)
        ax_thr.set_title("Accepted vs. offered load")
        ax_thr.set_xlabel(offered_label)
        ax_thr.set_ylabel(accepted_label)

    for ax in axes:
        ax.grid(True, linewidth=0.4)
        ax.legend()
    fig.tight_layout()
    return fig


def main():
    parser = argparse.ArgumentParser(description="Plot BookSim latency and throughput curves.")
    parser.add_argument("logs", nargs="+", help="sweep log files, one curve each")
    parser.add_argument("--labels", help="comma-separated curve labels (default: file names)")
    parser.add_argument("--out", default="latency_throughput.png", help="output image")
    parser.add_argument("--plot", choices=["latency", "throughput", "both"], default="both",
                        help="which graph to draw (default: both)")
    parser.add_argument("--ymax", type=float,
                        help="latency axis limit (default: 4x the lowest zero-load latency)")
    parser.add_argument("--capacity", type=float,
                        help="network capacity in flits/node/cycle (ideal throughput under "
                             "uniform traffic, 4/k for a k x k mesh); plots both axes as a "
                             "fraction of it")
    parser.add_argument("--min", choices=["accepted", "sent"], default="accepted",
                        dest="minimum",
                        help="dotted line on the throughput graph: minimum accepted rate over "
                             "nodes (default) or minimum sent rate over nodes (worst source; "
                             "use it under hotspot traffic)")
    args = parser.parse_args()
    if args.capacity is not None and args.capacity <= 0:
        parser.error("--capacity must be positive")

    labels = args.labels.split(",") if args.labels else []
    curves = []
    for i, path in enumerate(args.logs):
        points = scale(read_log(path, args.minimum), args.capacity)
        label = labels[i] if i < len(labels) else os.path.splitext(os.path.basename(path))[0]
        if not points:
            print(f"Warning: no 'results:' lines in {path} (is print_csv_results = 1?)")
            continue
        print_table(label, points, args.capacity, args.minimum)
        curves.append((label, points))

    if not curves:
        sys.exit(1)

    fig = plot(curves, args.ymax, args.plot, args.capacity, args.minimum)
    os.makedirs(os.path.dirname(os.path.abspath(args.out)), exist_ok=True)
    fig.savefig(args.out, dpi=150)
    print(f"\nSaved to {args.out}")


if __name__ == "__main__":
    main()
