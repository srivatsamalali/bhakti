#!/usr/bin/env python3
"""
🔱 Bhakti Devotional App - Release & Update Notes Preparation Tool 🔱

This script ensures that whenever a new Android App Bundle (.aab) or iOS deployment file
is being built:
1. The developer is prompted to write the recent changes / update text for this release.
2. The update text is bundled directly into 'assets/data/recent_changes.json' (so the app
   never needs to pull from Play Store, and prompts users immediately on first launch).
3. The Play Store release notes in 'distribution/whatsnew/' are kept in sync.
4. Optionally bumps the version code and build number in 'pubspec.yaml'.
"""

import os
import sys
import json
import re
from datetime import datetime

ROOT_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
PUBSPEC_PATH = os.path.join(ROOT_DIR, 'pubspec.yaml')
CHANGES_JSON_PATH = os.path.join(ROOT_DIR, 'assets', 'data', 'recent_changes.json')
WHATSNEW_DIR = os.path.join(ROOT_DIR, 'distribution', 'whatsnew')
WHATSNEW_EN = os.path.join(WHATSNEW_DIR, 'whatsnew-en-US')
WHATSNEW_KN = os.path.join(WHATSNEW_DIR, 'whatsnew-kn-IN')


def read_current_version():
    with open(PUBSPEC_PATH, 'r', encoding='utf-8') as f:
        content = f.read()
    match = re.search(r'^version:\s*([0-9]+)\.([0-9]+)\.([0-9]+)\+([0-9]+)', content, re.MULTILINE)
    if not match:
        raise ValueError("Could not find version in pubspec.yaml")
    major, minor, patch, build = match.groups()
    return f"{major}.{minor}.{patch}", int(build), f"{major}.{minor}.{patch}+{build}"


def bump_version_in_pubspec(new_version_str):
    with open(PUBSPEC_PATH, 'r', encoding='utf-8') as f:
        lines = f.readlines()
    
    new_lines = []
    updated = False
    for line in lines:
        if line.startswith('version:'):
            new_lines.append(f"version: {new_version_str}\n")
            updated = True
        else:
            new_lines.append(line)
            
    if not updated:
        raise ValueError("Failed to update version in pubspec.yaml")
        
    with open(PUBSPEC_PATH, 'w', encoding='utf-8') as f:
        f.writelines(new_lines)


def load_existing_changes():
    if os.path.exists(CHANGES_JSON_PATH):
        try:
            with open(CHANGES_JSON_PATH, 'r', encoding='utf-8') as f:
                return json.load(f)
        except Exception:
            pass
    return {}


def write_recent_changes(version_full, version_name, build_num, changes_en, changes_kn=None):
    os.makedirs(os.path.dirname(CHANGES_JSON_PATH), exist_ok=True)
    os.makedirs(WHATSNEW_DIR, exist_ok=True)

    today = datetime.now().strftime('%Y-%m-%d')

    data = {
        "version": version_full,
        "version_name": version_name,
        "build_number": build_num,
        "release_date": today,
        "title": "What's New in Bhakti",
        "localized_titles": {
            "kn": "ಭಕ್ತಿ ಆ್ಯಪ್‌ನಲ್ಲಿ ಹೊಸದೇನಿದೆ?",
            "hi": "भक्ति ऐप में क्या नया है?",
            "te": "భక్తి యాప్‌లో కొత్త విశేషాలు",
            "ta": "பக்தி செயலியில் புதியவை",
            "ml": "ഭക്തി ആപ്പിൽ പുതിയതെന്താണ്?",
            "mr": "भक्ती ॲपमध्ये नवीन काय आहे?",
            "en": "What's New in Bhakti"
        },
        "changes": changes_en,
        "localized_changes": {
            "en": changes_en,
        }
    }

    if changes_kn:
        data["localized_changes"]["kn"] = changes_kn

    with open(CHANGES_JSON_PATH, 'w', encoding='utf-8') as f:
        json.dump(data, f, indent=2, ensure_ascii=False)
        f.write('\n')

    # Also update distribution/whatsnew files for Google Play Console compatibility
    with open(WHATSNEW_EN, 'w', encoding='utf-8') as f:
        for c in changes_en:
            f.write(f"- {c}\n")

    if changes_kn:
        with open(WHATSNEW_KN, 'w', encoding='utf-8') as f:
            for c in changes_kn:
                f.write(f"- {c}\n")

    print(f"✅ Successfully wrote recent changes to: {CHANGES_JSON_PATH}")
    print(f"✅ Updated Google Play release notes in: {WHATSNEW_DIR}")


def interactive_mode():
    print("=" * 65)
    print("🔱 Bhakti Devotional App — Release Preparation Tool 🔱")
    print("=" * 65)

    ver_name, build_num, ver_full = read_current_version()
    print(f"Current version in pubspec.yaml: {ver_full}")

    major, minor, patch = [int(x) for x in ver_name.split('.')]
    suggested_ver_name = f"{major}.{minor}.{patch + 1}"
    suggested_build_num = build_num + 1
    suggested_ver_full = f"{suggested_ver_name}+{suggested_build_num}"

    print(f"Suggested new version: {suggested_ver_full}")
    choice = input("Bump to suggested version? [Y/n/custom]: ").strip().lower()

    target_ver_name = ver_name
    target_build_num = build_num
    target_ver_full = ver_full

    if choice in ('', 'y', 'yes'):
        target_ver_name = suggested_ver_name
        target_build_num = suggested_build_num
        target_ver_full = suggested_ver_full
        bump_version_in_pubspec(target_ver_full)
        print(f"Updated pubspec.yaml to {target_ver_full}")
    elif choice != 'n':
        # custom
        custom_input = input("Enter custom version (e.g. 1.0.36+110): ").strip()
        if custom_input:
            target_ver_full = custom_input
            target_ver_name = custom_input.split('+')[0]
            target_build_num = int(custom_input.split('+')[1]) if '+' in custom_input else build_num + 1
            bump_version_in_pubspec(target_ver_full)
            print(f"Updated pubspec.yaml to {target_ver_full}")

    print("\n--- Enter Recent Changes / Updates for this release ---")
    print("(Enter one update point per line. Leave empty line when done)")

    existing = load_existing_changes()
    existing_en = existing.get('changes', [])
    existing_kn = existing.get('localized_changes', {}).get('kn', [])

    if existing_en:
        print("\nPrevious English changes were:")
        for idx, item in enumerate(existing_en, 1):
            print(f"  {idx}. {item}")
        use_prev = input("\nKeep previous changes? [y/N]: ").strip().lower()
        if use_prev in ('y', 'yes'):
            write_recent_changes(target_ver_full, target_ver_name, target_build_num, existing_en, existing_kn)
            return

    changes_en = []
    print("\nEnter English update points:")
    while True:
        line = input(f"Point {len(changes_en)+1}: ").strip()
        if not line:
            if not changes_en:
                print("Please enter at least one update point.")
                continue
            break
        changes_en.append(line)

    changes_kn = []
    has_kn = input("\nWould you like to enter Kannada notes as well? [Y/n]: ").strip().lower()
    if has_kn in ('', 'y', 'yes'):
        print("\nEnter Kannada update points (leave empty when done):")
        while True:
            line = input(f"ಕನ್ನಡ ಅಂಶ {len(changes_kn)+1}: ").strip()
            if not line:
                break
            changes_kn.append(line)

    write_recent_changes(target_ver_full, target_ver_name, target_build_num, changes_en, changes_kn or None)
    print("\n🎉 Release files prepared successfully!")


def main():
    if len(sys.argv) > 1 and sys.argv[1] == '--sync-only':
        ver_name, build_num, ver_full = read_current_version()
        existing = load_existing_changes()
        en = existing.get('changes', [
            "Devotional audio playback optimizations & performance improvements.",
            "Automatic in-app updates and recent changes notification."
        ])
        kn = existing.get('localized_changes', {}).get('kn', None)
        write_recent_changes(ver_full, ver_name, build_num, en, kn)
        return

    interactive_mode()


if __name__ == '__main__':
    main()
