#!/usr/bin/env python3
"""Generate AltStore / SideStore / ESign / Feather repo.json and version-ios.json."""

import json
import sys
from datetime import datetime, timezone
from pathlib import Path


def main() -> None:
    version = sys.argv[1] if len(sys.argv) > 1 else "0.6.0"
    ipa_url = sys.argv[2] if len(sys.argv) > 2 else (
        f"https://github.com/Kirieshka14/qTT-iOS/releases/latest/download/qTT-iOS-{version}.ipa"
    )
    notes = sys.argv[3] if len(sys.argv) > 3 else (
        "qTT 0.6.0 для iOS: подмена региона, антиреклама, скачивание без водяных знаков, "
        "режим призрака, бейджи, маскоты Тето и фирменный экран настроек."
    )
    now = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")

    version_json = {
        "version": version,
        "title": f"qTT iOS {version}",
        "notes": notes,
        "url": ipa_url,
        "dylib_url": "https://github.com/Kirieshka14/qTT-iOS/releases/latest/download/qTT-dylib-and-resources.zip",
    }
    Path("version-ios.json").write_text(json.dumps(version_json, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    repo_json = {
        "name": "qTT iOS Repository",
        "identifier": "ru.kiripilot.qtt.repo",
        "subtitle": "Официальный репозиторий qTT для AltStore / SideStore / ESign / Feather",
        "sourceURL": "https://raw.githubusercontent.com/Kirieshka14/qTT-iOS/main/repo.json",
        "website": "https://t.me/velarte1",
        "tintColor": "#FC3E84",
        "apps": [
            {
                "name": "qTT",
                "bundleIdentifier": "com.zhiliaoapp.musically",
                "developerName": "Kirieshka14",
                "subtitle": "Модификация TikTok 1-в-1 с Android qTT",
                "localizedDescription": notes,
                "tintColor": "#FC3E84",
                "versions": [
                    {
                        "version": version,
                        "date": now,
                        "localizedDescription": notes,
                        "downloadURL": ipa_url,
                        "minOSVersion": "16.0",
                    }
                ],
            }
        ],
    }
    Path("repo.json").write_text(json.dumps(repo_json, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"Generated version-ios.json and repo.json for v{version}")


if __name__ == "__main__":
    main()
