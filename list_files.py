from pathlib import Path
import sys

# 需要跳过的目录名（完全匹配）
IGNORE_DIRS = {
    # 通用 / 系统 / 编辑器
    ".git",
    ".hg",
    ".svn",
    ".vscode",
    ".idea",
    "node_modules",
    # Python
    "__pycache__",
    ".venv",
    "venv",
    "env",
    ".pytest_cache",
    ".mypy_cache",
    ".ruff_cache",
    ".tox",
    ".ipynb_checkpoints",
    "build",
    "dist",
    "htmlcov",
    "site-packages",
    # Swift / iOS / Xcode
    ".build",
    ".swiftpm",
    "DerivedData",
    "Pods",
    "Carthage",
    "xcuserdata",
    "SourcePackages",
}

# 需要跳过的目录后缀
IGNORE_DIR_SUFFIXES = (
    ".egg-info",
    ".xcresult",
    ".xcarchive",
    ".dSYM",
)

# 需要跳过的文件名（完全匹配）
IGNORE_FILES = {
    ".DS_Store",
    "Thumbs.db",
    ".coverage",
    ".python-version",
    "contents.xcworkspacedata",  # 如果想保留 workspace 结构可移除此项
}

# 需要跳过的文件后缀
IGNORE_FILE_SUFFIXES = (
    # Python
    ".pyc",
    ".pyo",
    ".pyd",
    ".so",
    # Swift / iOS / Xcode
    ".xcuserstate",
    ".xcscheme",  # 如果需要共享 scheme 可移除此项
    ".moved-aside",
    ".pbxuser",
    ".mode1v3",
    ".mode2v3",
    ".perspectivev3",
    ".hmap",
    ".ipa",
    ".app",
    # 其他常见临时文件
    ".log",
    ".tmp",
    ".swp",
)


def should_ignore_dir(dir_name: str) -> bool:
    return dir_name in IGNORE_DIRS or dir_name.endswith(IGNORE_DIR_SUFFIXES)


def should_ignore_file(file_name: str) -> bool:
    return file_name in IGNORE_FILES or file_name.endswith(IGNORE_FILE_SUFFIXES)


def list_files(root_dir: str = ".", exclude_path: Path | None = None) -> list[Path]:
    root = Path(root_dir).resolve()
    excluded = exclude_path.resolve() if exclude_path is not None else None
    result: list[Path] = []

    def walk(current: Path) -> None:
        try:
            entries = sorted(current.iterdir(), key=lambda p: (not p.is_dir(), p.name.lower()))
        except PermissionError:
            return

        for entry in entries:
            if entry.is_dir():
                if not should_ignore_dir(entry.name):
                    walk(entry)
            elif entry.is_file():
                if excluded is not None and entry.resolve() == excluded:
                    continue
                if not should_ignore_file(entry.name):
                    result.append(entry.relative_to(root))

    walk(root)
    return result


def main() -> None:
    target = sys.argv[1] if len(sys.argv) > 1 else "."
    output = sys.argv[2] if len(sys.argv) > 2 else "file_list.txt"

    target_path = Path(target)
    output_path = Path(output)

    if not target_path.exists():
        print(f"错误: 路径不存在 -> {target}", file=sys.stderr)
        sys.exit(1)

    files = list_files(target, exclude_path=output_path)

    output_path.parent.mkdir(parents=True, exist_ok=True)
    with output_path.open("w", encoding="utf-8") as fp:
        for f in files:
            fp.write(f"{f.as_posix()}\n")
        fp.write(f"\n共 {len(files)} 个文件\n")

    print(f"已输出 {len(files)} 个文件路径到: {output_path.resolve()}")


if __name__ == "__main__":
    main()
