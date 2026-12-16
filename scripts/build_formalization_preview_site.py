"""Stage a generated formalization snapshot as a review website (no deployment)."""
import argparse
import hashlib
from pathlib import Path
import shutil

from formalization_review import ROOT, render_outputs


def stage(snapshot: Path, output: Path):
    if output.exists() and any(output.iterdir()):
        raise ValueError(f"Choose an empty preview destination: {output}")
    output.mkdir(parents=True, exist_ok=True)
    asset_names = ("formalization-review.js", "formalization-review.css",
                   "formalization-cross.js", "formalization-cross.css", "formalization-syntax.css")
    assets = {f"assets/{name}": ROOT / "site" / "assets" / name for name in asset_names}
    for file, html in render_outputs(ROOT, snapshot_path=snapshot):
        if file.suffix == ".html":
            for rel_asset, source in assets.items():
                fingerprint = hashlib.sha256(source.read_bytes()).hexdigest()[:12]
                html = html.replace(f'{rel_asset}"', f'{rel_asset}?v={fingerprint}"')
        rel = file.relative_to(ROOT / "site")
        if file.name == "formalization-review.html":
            prefix = "en/" if rel.parts[0] == "en" else ""
            html = html.replace('href="review.html"', f'href="https://lean-cn-law.com/{prefix}review.html"')
        target = output / rel
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(html.encode("utf-8"))
    for asset, source in assets.items():
        shutil.copyfile(source, output / asset)
    (output / "index.html").write_text(
        '<meta charset="utf-8"><meta http-equiv="refresh" content="0;url=formalization-workbench.html">\n',
        encoding="utf-8",newline="\n")


if __name__ == "__main__":
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("snapshot", type=Path)
    p.add_argument("output", type=Path)
    args=p.parse_args()
    stage(args.snapshot,args.output)
