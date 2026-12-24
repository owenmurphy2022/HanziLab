#!/usr/bin/env python3
from pathlib import Path

# 脚本所在目录（即 HanziLab/HanziLab/）
ROOT_DIR = Path(__file__).resolve().parent
OUTPUT_FILE = ROOT_DIR / "project_context.txt"

# 需要收录的文件后缀
INCLUDED_EXTENSIONS = {
    ".swift",
    ".h",
    ".m",
    ".mm",
    ".c",
    ".cpp",
    ".metal",
    ".plist",
    ".entitlements",
    ".xcconfig",
    ".strings",
    ".xcstrings",
    ".json",
    ".yaml",
    ".yml",
    ".md",
    ".sql",
    ".hcl"
    ".py"
}

# 需要跳过的目录名
IGNORED_DIRS = {
    ".git",
    ".build",
    ".swiftpm",
    "build",
    "DerivedData",
    "Assets.xcassets",
    "xcuserdata",
    "Pods",
    "__pycache__",
    "apps"
}

# 需要跳过的文件名
IGNORED_FILES = {
    ".DS_Store",
    Path(__file__).name,
    OUTPUT_FILE.name,
}


def should_include(path: Path) -> bool:
    if path.name in IGNORED_FILES:
        return False
    if any(part in IGNORED_DIRS or part.endswith((".xcodeproj", ".xcworkspace")) for part in path.parts):
        return False
    return path.suffix.lower() in INCLUDED_EXTENSIONS


def collect_files() -> list[Path]:
    files = [
        p for p in ROOT_DIR.rglob("*")
        if p.is_file() and should_include(p.relative_to(ROOT_DIR))
    ]
    return sorted(files, key=lambda p: p.relative_to(ROOT_DIR).as_posix())


def build_tree(files: list[Path]) -> str:
    lines = [f"{ROOT_DIR.name}/"]
    for file in files:
        rel = file.relative_to(ROOT_DIR).as_posix()
        lines.append(f"  - {rel}")
    return "\n".join(lines)


def main() -> None:
    files = collect_files()
    sections = [
        "# PROJECT FILE STRUCTURE",
        build_tree(files),
        "\n# FILE CONTENTS",
    ]

    for file in files:
        rel = file.relative_to(ROOT_DIR).as_posix()
        try:
            content = file.read_text(encoding="utf-8")
        except UnicodeDecodeError:
            content = file.read_text(encoding="utf-8", errors="replace")

        sections.append(f"\n{'=' * 60}\nFILE: {rel}\n{'=' * 60}\n{content.rstrip()}\n")

    OUTPUT_FILE.write_text("\n".join(sections), encoding="utf-8")
    print(f"Combined {len(files)} files -> {OUTPUT_FILE}")


if __name__ == "__main__":
    main()
