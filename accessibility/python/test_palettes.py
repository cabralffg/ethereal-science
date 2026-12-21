"""Palette diagnostics for Ethereal Science.

Run from the repository root:
    pip install -r examples/python/requirements.txt
    python accessibility/python/test_palettes.py

The diagnostics are screening tools, not a certification of accessibility.
CVD simulations use colorspacious (Brettel-style Machado matrices exposed by
that package) at severity 100 and are saved as simulated swatches.
"""
from __future__ import annotations

import csv
import json
import math
from itertools import combinations
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[2]
PALETTE_DIR = ROOT / "palettes"
OUT = ROOT / "accessibility" / "reports"
OUT.mkdir(parents=True, exist_ok=True)


def hex_rgb(value: str) -> np.ndarray:
    value = value.lstrip("#")
    if len(value) != 6:
        raise ValueError(f"Invalid HEX value: {value}")
    return np.array([int(value[i:i + 2], 16) for i in (0, 2, 4)], dtype=float) / 255


def linearize(rgb: np.ndarray) -> np.ndarray:
    return np.where(rgb <= 0.04045, rgb / 12.92, ((rgb + 0.055) / 1.055) ** 2.4)


def relative_luminance(rgb: np.ndarray) -> float:
    r, g, b = linearize(rgb)
    return float(0.2126 * r + 0.7152 * g + 0.0722 * b)


def lab(rgb: np.ndarray) -> np.ndarray:
    # sRGB / D65 -> CIE XYZ -> CIELAB (D65 reference white).
    xyz = np.array([[0.4124564, 0.3575761, 0.1804375],
                    [0.2126729, 0.7151522, 0.0721750],
                    [0.0193339, 0.1191920, 0.9503041]]) @ linearize(rgb)
    xyz = xyz / np.array([0.95047, 1.0, 1.08883])
    delta = 6 / 29
    f = np.where(xyz > delta**3, np.cbrt(xyz), xyz / (3 * delta**2) + 4 / 29)
    return np.array([116 * f[1] - 16, 500 * (f[0] - f[1]), 200 * (f[1] - f[2])])


def pairwise_delta_e76(rgb_values: list[np.ndarray]) -> list[float]:
    labs = [lab(rgb) for rgb in rgb_values]
    return [float(np.linalg.norm(a - b)) for a, b in combinations(labs, 2)]


def contrast_ratio(l1: float, l2: float) -> float:
    high, low = max(l1, l2), min(l1, l2)
    return (high + 0.05) / (low + 0.05)


def simulate_cvd(hex_values: list[str], kind: str) -> list[str] | None:
    try:
        from colorspacious import cspace_convert
    except ImportError:
        return None
    rgb = np.array([hex_rgb(h) for h in hex_values])
    spec = {"name": "sRGB1+CVD", "cvd_type": kind, "severity": 100}
    simulated = np.clip(cspace_convert(rgb, "sRGB1", spec), 0, 1)
    return ["#" + "".join(f"{round(channel * 255):02X}" for channel in row)
            for row in simulated]


def luminance_order(values: list[float]) -> bool:
    differences = np.diff(values)
    return bool(np.all(differences >= -1e-6) or np.all(differences <= 1e-6))


def inspect_palette(path: Path) -> dict:
    data = json.loads(path.read_text(encoding="utf-8"))
    colours = data["colors"]
    rgbs = [hex_rgb(c) for c in colours]
    lums = [relative_luminance(rgb) for rgb in rgbs]
    deltas = pairwise_delta_e76(rgbs)
    result = {
        "palette": data["name"],
        "type": data["type"],
        "n_colours": len(colours),
        "min_pairwise_deltaE76": round(min(deltas), 2) if deltas else "",
        "median_pairwise_deltaE76": round(float(np.median(deltas)), 2) if deltas else "",
        "luminance_monotonic": luminance_order(lums),
        "luminance_range": round(max(lums) - min(lums), 4),
        "min_contrast_white": round(min(contrast_ratio(x, 1.0) for x in lums), 2),
        "min_contrast_dark": round(min(contrast_ratio(x, relative_luminance(hex_rgb("#2D3A47"))) for x in lums), 2),
        "divergent_midpoint_luminance_balance": "",
        "cvd_simulation": "available" if _has_colorspacious() else "not_run_missing_colorspacious",
    }
    if data["type"] == "divergent":
        mid = int(data.get("midpoint_index", len(lums) // 2))
        left = lums[:mid + 1]
        right = list(reversed(lums[mid:]))
        n = min(len(left), len(right))
        result["divergent_midpoint_luminance_balance"] = round(
            float(np.mean(np.abs(np.array(left[-n:]) - np.array(right[:n])))), 4
        )

    for kind in ("protanomaly", "deuteranomaly", "tritanomaly"):
        simulated = simulate_cvd(colours, kind)
        if simulated is None:
            continue
        sim_rgb = [hex_rgb(h) for h in simulated]
        sim_delta = pairwise_delta_e76(sim_rgb)
        result[f"min_deltaE76_{kind}"] = round(min(sim_delta), 2) if sim_delta else ""
        result[f"simulated_hex_{kind}"] = ";".join(simulated)
    return result


def _has_colorspacious() -> bool:
    try:
        import colorspacious  # noqa: F401
        return True
    except ImportError:
        return False


def main() -> None:
    results = [inspect_palette(path) for path in sorted(PALETTE_DIR.rglob("*.json"))]
    if not results:
        raise SystemExit(f"No palette JSON files found under {PALETTE_DIR}")
    fields = sorted({key for row in results for key in row})
    with (OUT / "palette_diagnostics.csv").open("w", newline="", encoding="utf-8") as handle:
        writer = csv.DictWriter(handle, fieldnames=fields)
        writer.writeheader()
        writer.writerows(results)

    # Render swatch sheets for normal vision and, when installed, simulated CVD.
    import matplotlib.pyplot as plt
    for row in results:
        name = row["palette"]
        source = next(p for p in PALETTE_DIR.rglob("*.json")
                      if json.loads(p.read_text(encoding="utf-8"))["name"] == name)
        colours = json.loads(source.read_text(encoding="utf-8"))["colors"]
        variants = [("original", colours)]
        for kind in ("protanomaly", "deuteranomaly", "tritanomaly"):
            values = row.get(f"simulated_hex_{kind}")
            if values:
                variants.append((kind, values.split(";")))
        fig, axes = plt.subplots(len(variants), 1, figsize=(8, 1.25 * len(variants)))
        axes = np.atleast_1d(axes)
        for ax, (label, swatches) in zip(axes, variants):
            ax.bar(range(len(swatches)), [1] * len(swatches), color=swatches, width=1)
            ax.set_xlim(-0.5, len(swatches) - 0.5)
            ax.set_ylim(0, 1)
            ax.set_yticks([])
            ax.set_xticks(range(len(swatches)), swatches, rotation=45, ha="right", fontsize=7)
            ax.set_ylabel(label, rotation=0, ha="right", va="center", fontsize=8)
        fig.suptitle(f"{name} — screening simulations", fontsize=10)
        fig.tight_layout()
        fig.savefig(OUT / f"{source.stem}_diagnostic_swatches.png", dpi=180)
        plt.close(fig)

    print(f"Analysed {len(results)} palettes. Report: {OUT / 'palette_diagnostics.csv'}")
    if not _has_colorspacious():
        print("CVD simulations were skipped. Install accessibility/python requirements first.")


if __name__ == "__main__":
    main()
