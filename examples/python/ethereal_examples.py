"""Reproducible Matplotlib examples for Ethereal Science palettes.

Run from the repository root:
    python examples/python/ethereal_examples.py
Optional:
    python examples/python/ethereal_examples.py --palette palettes/qualitative/glacier.json

The plotted values are synthetic and are only intended to demonstrate palette use.
"""
from __future__ import annotations

import argparse
import json
from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np
from matplotlib.colors import ListedColormap

ROOT = Path(__file__).resolve().parents[2]


def load_palette(path: Path) -> dict:
    data = json.loads(path.read_text(encoding="utf-8"))
    if not data.get("colors"):
        raise ValueError(f"No colours found in {path}")
    return data


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--palette",
        default="palettes/qualitative/glacier.json",
        help="Path to a qualitative palette JSON, relative to repository root.",
    )
    args = parser.parse_args()
    palette = load_palette(ROOT / args.palette)
    colours = palette["colors"]
    output = ROOT / "examples" / "python" / "output"
    output.mkdir(parents=True, exist_ok=True)

    # 1. Qualitative: categories are encoded by colour and marker shape.
    rng = np.random.default_rng(42)
    fig, ax = plt.subplots(figsize=(7.2, 4.8), constrained_layout=True)
    for i, colour in enumerate(colours):
        x = rng.normal(loc=i * 1.15, scale=0.34, size=35)
        y = rng.normal(loc=np.sin(i * 0.8), scale=0.48, size=35)
        ax.scatter(x, y, s=38, color=colour, marker=["o", "s", "^", "D", "P"][i % 5],
                   edgecolor="#333333", linewidth=0.35, label=f"Group {i + 1}")
    ax.set(title=f"{palette['name']} — qualitative example (synthetic data)",
           xlabel="Illustrative dimension 1", ylabel="Illustrative dimension 2")
    ax.legend(frameon=False, ncol=2)
    fig.savefig(output / "qualitative_scatter.png", dpi=300)
    plt.close(fig)

    # 2. Sequential: one ordered scale for a synthetic matrix.
    seq_path = ROOT / "palettes" / "sequential" / "glacier.json"
    seq = load_palette(seq_path)
    seq_cmap = ListedColormap(seq["colors"], name="ethereal_glacier")
    matrix = np.outer(np.linspace(0.05, 1, 12), np.linspace(0.2, 1, 18))
    fig, ax = plt.subplots(figsize=(7.2, 4.4), constrained_layout=True)
    image = ax.imshow(matrix, cmap=seq_cmap, aspect="auto", interpolation="nearest")
    fig.colorbar(image, ax=ax, label="Synthetic scaled value")
    ax.set(title="Glacier — sequential example (synthetic data)",
           xlabel="Feature", ylabel="Sample")
    fig.savefig(output / "sequential_heatmap.png", dpi=300)
    plt.close(fig)

    # 3. Divergent: zero is the explicit midpoint.
    div_path = ROOT / "palettes" / "divergent" / "blue-rose.json"
    div = load_palette(div_path)
    values = np.array([-2.4, -1.6, -0.8, -0.25, 0.2, 0.7, 1.1, 1.8, 2.3])
    bins = np.linspace(-2.5, 2.5, len(div["colors"]) + 1)
    indices = np.clip(np.digitize(values, bins) - 1, 0, len(div["colors"]) - 1)
    fig, ax = plt.subplots(figsize=(7.2, 4.4), constrained_layout=True)
    ax.barh(np.arange(len(values)), values, color=[div["colors"][i] for i in indices],
            edgecolor="#333333", linewidth=0.35)
    ax.axvline(0, color="#333333", linewidth=0.8)
    ax.set_yticks(np.arange(len(values)), [f"Feature {i + 1}" for i in range(len(values))])
    ax.set(title="Blue–Rose — divergent example (synthetic data)",
           xlabel="Illustrative effect relative to zero")
    fig.savefig(output / "divergent_bar.png", dpi=300)
    plt.close(fig)

    print(f"Examples saved to {output}")


if __name__ == "__main__":
    main()
