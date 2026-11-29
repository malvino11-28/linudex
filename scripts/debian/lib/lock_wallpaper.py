#!/usr/bin/env python3
import random
from pathlib import Path

WALLPAPER_DIR = Path.home() / "share/wallpapers/lockscreen"
DEFAULT_WALLPAPER = Path.home() / "share/wallpapers/lx-wpp.png"
CACHE_DIR = Path.home() / ".cache/linudex"
LAST_WALLPAPER_FILE = CACHE_DIR / "last-wallpaper"
SUPPORTED_FORMATS = {".png", ".jpg", ".jpeg", ".webp"}

def get_wallpapers():
    if not WALLPAPER_DIR.is_dir():
        return []
    return sorted(file for file in WALLPAPER_DIR.iterdir()
                  if file.is_file()
                  and file.suffix.lower() in SUPPORTED_FORMATS
                  and file.name.lower() != DEFAULT_WALLPAPER.name.lower()
                  and file.resolve() != DEFAULT_WALLPAPER.resolve())

def get_last_wallpaper():
    try:
        return LAST_WALLPAPER_FILE.read_text(encoding="utf-8").strip()
    except OSError:
        return ""

def save_last_wallpaper(wallpaper):
    try:
        CACHE_DIR.mkdir(parents=True, exist_ok=True)
        LAST_WALLPAPER_FILE.write_text(str(wallpaper), encoding="utf-8")
    except OSError:
        pass

def select_wallpaper():
    wallpapers = get_wallpapers()
    if not wallpapers:
        return DEFAULT_WALLPAPER if DEFAULT_WALLPAPER.is_file() else None
    last_wallpaper = get_last_wallpaper()
    candidates = [wallpaper for wallpaper in wallpapers if str(wallpaper) != last_wallpaper]
    selected = random.choice(candidates or wallpapers)
    save_last_wallpaper(selected)
    return selected

if __name__ == "__main__":
    wallpaper = select_wallpaper()
    print(wallpaper if wallpaper is not None else "No wallpaper available.")
