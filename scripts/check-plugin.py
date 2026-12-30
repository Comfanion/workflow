"""Check the installable marketplace payload and all version declarations."""
import json
from pathlib import Path

import yaml


root = Path(__file__).resolve().parents[1]
listing = json.loads((root / ".claude-plugin/marketplace.json").read_text())["plugins"][0]
plugin = root / listing["source"]
errors = []

for manifest in ("gemini-extension.json", ".claude-plugin/plugin.json", ".codex-plugin/plugin.json",
                 "plugins/comfanion/.claude-plugin/plugin.json", "plugins/comfanion/.codex-plugin/plugin.json"):
    if json.loads((root / manifest).read_text())["version"] != listing["version"]:
        errors.append(f"{manifest}: version differs from marketplace")

# Codex skips directory symlinks when copying a local marketplace plugin.
for name in ("skills", "agents", "hooks"):
    directory = plugin / name
    if not directory.is_dir() or directory.is_symlink():
        errors.append(f"{directory}: expected a real directory in the marketplace source")

for path in [*plugin.glob("skills/*/SKILL.md"), *plugin.glob("agents/*.md")]:
    try:
        _, metadata, _ = path.read_text().split("---", 2)
        header = yaml.safe_load(metadata)
        if not isinstance(header, dict) or not header.get("name") or not header.get("description"):
            errors.append(f"{path}: missing name or description")
    except (yaml.YAMLError, ValueError) as exc:
        errors.append(f"{path}: {str(exc).splitlines()[0]}")

if errors:
    raise SystemExit("\n".join(errors))
print(f"Marketplace payload and versions OK ({listing['version']})")
