#!/usr/bin/env python3
from pathlib import Path

# 脚本所在目录（项目根目录）
ROOT_DIR = Path(__file__).resolve().parent
OUTPUT_FILE = ROOT_DIR / "project_context.txt"

# ============================================================================
# 在这里快速 toggle on/off 想要的文件夹或文件（用 # 注释即可关闭）
# 每个路径都是相对于 ROOT_DIR 的路径，使用正斜杠 /
# ============================================================================
INCLUDED_TARGETS = [
    # --- 根目录文件 ---
    # ".env",
    # ".gitignore",
    "Makefile",
    "README.md",

    # --- iOS App (apps/ios/HanziLab) ---
    "apps/ios/HanziLab/App",
    "apps/ios/HanziLab/Core",
    "apps/ios/HanziLab/DesignSystem",
    "apps/ios/HanziLab/Resources",
    # iOS Features（按需单独开关）
    "apps/ios/HanziLab/Features/DailyPrompt",
    "apps/ios/HanziLab/Features/Home",
    "apps/ios/HanziLab/Features/Learn",
    "apps/ios/HanziLab/Features/Profile",
    "apps/ios/HanziLab/Features/Reading",
    "apps/ios/HanziLab/Features/Settings",
    "apps/ios/HanziLab/Features/Streak",
    "apps/ios/HanziLab/Features/Vocabulary",
    # 如需整个 iOS 目录一起开，取消注释下面这行并注释掉上面的细项即可：
    # "apps/ios/HanziLab",

    # --- 数据库 (db) ---
    "db/schema",
    "db/migrations",
    "db/atlas.hcl",

    # --- 设计稿 (designs) ---
    # "designs",

    # --- 后端 API (services/api) ---
    "services/api/Dockerfile",
    "services/api/pyproject.toml",
    # "services/api/.env.example",
    "services/api/src/hanzilab_api/main.py",
    "services/api/src/hanzilab_api/api",
    "services/api/src/hanzilab_api/core",
    # 后端 Modules（按需单独开关）
    "services/api/src/hanzilab_api/modules/daily_prompt",
    "services/api/src/hanzilab_api/modules/lexicon_srs",
    "services/api/src/hanzilab_api/modules/reading",
    "services/api/src/hanzilab_api/modules/streak",
    "services/api/src/hanzilab_api/modules/users",
    # 旧的/重复的目录（默认关闭，需要时再打开）
    # "services/api/src/api",
    # "services/api/src/core",
    # "services/api/src/modules",
]

# 需要收录的文件后缀（注：如果在 INCLUDED_TARGETS 中显式指定了单个文件，如 Makefile / Dockerfile，也会被收录）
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
    ".hcl",
    ".py",
    ".toml",
    ".html",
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
}

# 需要跳过的文件名
IGNORED_FILES = {
    ".DS_Store",
    Path(__file__).name,
    OUTPUT_FILE.name,
    "list_files.py",
    "file_list.txt",
    "uv.lock",
    "atlas.sum",
}


def is_ignored_path(rel_path: Path) -> bool:
    if rel_path.name in IGNORED_FILES:
        return True
    if any(part in IGNORED_DIRS or part.endswith((".xcodeproj", ".xcworkspace")) for part in rel_path.parts):
        return True
    return False


def collect_files() -> list[Path]:
    collected: dict[str, Path] = {}

    for target in INCLUDED_TARGETS:
        target_path = (ROOT_DIR / target).resolve()
        if not target_path.exists():
            print(f"[WARN] Target not found, skipping: {target}")
            continue

        if target_path.is_file():
            rel = target_path.relative_to(ROOT_DIR)
            if not is_ignored_path(rel):
                collected[rel.as_posix()] = target_path
        elif target_path.is_dir():
            for p in target_path.rglob("*"):
                if not p.is_file():
                    continue
                rel = p.relative_to(ROOT_DIR)
                if is_ignored_path(rel):
                    continue
                if p.suffix.lower() in INCLUDED_EXTENSIONS:
                    collected[rel.as_posix()] = p

    return [collected[k] for k in sorted(collected)]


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
