from pathlib import Path
import subprocess
import yaml

SRC = Path("src")
DEST = Path("_extensions") / Path("dir-tree")

files = {
    path: DEST / f"{path.relative_to(SRC).stem}.lua"
    for path in SRC.rglob("*.yue")
}

for lua_source in DEST.rglob("*.lua"):
    lua_source.unlink() # DEST以下のluaを削除
for src, dest in files.items():
    subprocess.run(["yue", src, "-o", dest], check=True)

with open("template.yml", "r", encoding="utf-8") as f:
    data = yaml.safe_load(f) or {}

data["contributes"]["filters"] = [
    str(dest.relative_to(DEST))
    for dest in files.values()
]

with open(DEST/"_extension.yml", "w", encoding="utf-8") as f:
    yaml.safe_dump(data, f, allow_unicode=True)