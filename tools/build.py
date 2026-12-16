#!/usr/bin/env python3
"""Check, version and package the Daylight Vault plugins, each on its own.

Every folder plugins/<Folder>/ holding <Folder>.toc is one addon, released on
its own with tags named <Plugin>/v<version> (for example LustreVault/v1.0.0).
A plugin's name is its folder's without a leading "!": a folder named
!BugVault loads before every other addon (the game loads them in name order)
and is still BugVault in tags, zips, store/, tools/ and the commands here,
which take either.
The .toc's "## Version" is the version the next release gets; change it in a
pull request with set-version.

Every plugin embeds the shared hub, lib/DaylightVault, as
Libs/DaylightVault/. It isn't kept in the plugin's folder: package copies it
in, and link-lib links it there for playing from the repository.

    python3 tools/build.py plugins                       every plugin, as a JSON list
    python3 tools/build.py folder PLUGIN                 PLUGIN's folder in plugins/ (!BugVault for BugVault)
    python3 tools/build.py touched PLUGIN BASE [HEAD]    "true" when a change between two commits
                                                         reaches PLUGIN (its files or a shared one)
    python3 tools/build.py check PLUGIN                  check PLUGIN's .toc and the files it lists
    python3 tools/build.py released PLUGIN               "true" when PLUGIN's .toc version has a tag
    python3 tools/build.py set-version PLUGIN VERSION    write VERSION into PLUGIN's .toc
    python3 tools/build.py notes PLUGIN VERSION          PLUGIN's changelog section for VERSION
    python3 tools/build.py package PLUGIN                write dist/PLUGIN-VERSION.zip
    python3 tools/build.py link-lib                      link the hub into every plugin's Libs folder
"""
import json
import os
import re
import subprocess
import sys
import zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PLUGINS = os.path.join(ROOT, "plugins")
DIST = os.path.join(ROOT, "dist")
LIB = os.path.join(ROOT, "lib", "DaylightVault")
LIB_AT = "Libs/DaylightVault"
VERSION = re.compile(r"^(\d+)\.(\d+)\.(\d+)$")
PLUGIN_TAG = "(DaylightUI Plugin)"
CATEGORY = "DaylightUI Plugins"
# A change to one of these reaches every plugin.
SHARED = ("lib/", ".luacheckrc", "LICENSE", "tools/build.py",
          ".github/workflows/_check.yml", ".github/workflows/_release.yml")


def fail(msg):
    sys.exit("error: " + msg)


# A folder starting with this loads before every other addon, Daylight UI too.
EARLY = "!"


def folders():
    if not os.path.isdir(PLUGINS):
        return []
    return sorted(name for name in os.listdir(PLUGINS)
                  if os.path.isfile(os.path.join(PLUGINS, name, name + ".toc")))


def name_of(folder):
    return folder.lstrip(EARLY)


def plugins():
    return sorted(name_of(f) for f in folders())


def folder_of(plugin):
    for folder in folders():
        if name_of(folder) == name_of(plugin):
            return folder
    fail(f"no plugin named {plugin!r} (plugins: {', '.join(plugins()) or 'none'})")


def plugin_dir(plugin):
    return os.path.join(PLUGINS, folder_of(plugin))


def toc_path(plugin):
    return os.path.join(plugin_dir(plugin), folder_of(plugin) + ".toc")


def toc_fields(plugin):
    fields, files = {}, []
    for line in open(toc_path(plugin), encoding="utf-8"):
        line = line.strip()
        if line.startswith("## "):
            key, _, value = line[3:].partition(":")
            fields[key.strip()] = value.strip()
        elif line and not line.startswith("#"):
            files.append(line.replace("\\", "/"))
    return fields, files


def source_of(plugin, rel):
    """Where a file the .toc lists really is: the hub's files come from lib/."""
    if rel.startswith(LIB_AT + "/"):
        return os.path.join(LIB, rel[len(LIB_AT) + 1:])
    return os.path.join(plugin_dir(plugin), rel)


def git(*args):
    return subprocess.run(["git", "-C", ROOT, *args], capture_output=True, text=True, check=True).stdout


def lib_link(plugin):
    return os.path.join(plugin_dir(plugin), *LIB_AT.split("/"))


# ----------------------------------------------------------------------

def cmd_plugins():
    print(json.dumps(plugins()))


def cmd_folder(plugin):
    print(folder_of(plugin))


def cmd_touched(plugin, base, head="HEAD"):
    """Whether a change reaches the plugin. An unreadable base (a new branch,
    a first push) counts as touched, so nothing slips through unchecked."""
    folder, plugin = folder_of(plugin), name_of(plugin)
    try:
        names = git("diff", "--name-only", base, head).split()
    except subprocess.CalledProcessError:
        print("true")
        return
    mine = (f"plugins/{folder}/", f"store/{plugin}/", f"tools/{plugin}/")
    print("true" if any(n.startswith(SHARED + mine) for n in names) else "false")


def deps_of(fields):
    out = []
    for key in ("Dependencies", "RequiredDeps", "Dep", "OptionalDeps"):
        out += [d.strip() for d in fields.get(key, "").split(",") if d.strip()]
    return out


def cmd_check(plugin):
    folder, plugin = folder_of(plugin), name_of(plugin)
    fields, files = toc_fields(plugin)
    problems = []
    for key in ("Interface", "Title", "Version", "Author", "Notes"):
        if not fields.get(key):
            problems.append(f"the .toc has no ## {key}")
    title = re.sub(r"\|c\w{8}|\|r", "", fields.get("Title", ""))
    if not title.endswith(PLUGIN_TAG):
        problems.append(f"the .toc Title must end with {PLUGIN_TAG} (DaylightUI refuses the plugin otherwise)")
    if fields.get("Version") and not VERSION.match(fields["Version"]):
        problems.append(f"## Version {fields['Version']!r} isn't MAJOR.MINOR.PATCH")
    if fields.get("Group") != folder:
        problems.append(f"## Group must be the folder name, {folder}")
    # Daylight UI must load first, except for a plugin that loads before every
    # addon on purpose: any dependency would make it load after.
    deps = [d.lower() for d in deps_of(fields)]
    if folder.startswith(EARLY):
        if deps:
            problems.append(f"{folder} loads before every addon, so its .toc lists no dependencies "
                            "(it joins Daylight UI at login)")
    elif fields.get("Dependencies", "").strip() != "DaylightUI":
        problems.append("## Dependencies must be DaylightUI, so Daylight UI loads first")
    if fields.get("Category") != CATEGORY:
        problems.append(f"## Category must be {CATEGORY}")
    if not files or files[0] != LIB_AT + "/DaylightVault.lua":
        problems.append(f"the .toc must list {LIB_AT}/DaylightVault.lua first: the hub loads before the plugin")
    for f in files:
        if not os.path.isfile(source_of(plugin, f)):
            problems.append(f"the .toc lists {f}, which isn't there")
    for name in ("README.md", "CHANGELOG.md"):
        if not os.path.isfile(os.path.join(plugin_dir(plugin), name)):
            problems.append(f"plugins/{folder}/{name} is missing")
    # The hub's link (link-lib) is the only link allowed; any other would loop
    # or ship by mistake.
    for folder, dirs, names in os.walk(plugin_dir(plugin)):
        for name in dirs + names:
            path = os.path.join(folder, name)
            if os.path.islink(path) and path != lib_link(plugin):
                problems.append(f"{os.path.relpath(path, ROOT)} is a link; remove it (rm removes just the link)")
    if problems:
        fail(f"{plugin}:\n  " + "\n  ".join(problems))
    print(f"{plugin} {fields['Version']}: {len(files)} files, ok")


def tags(plugin):
    return git("tag", "--list", f"{name_of(plugin)}/v*").split()


def cmd_released(plugin):
    plugin = name_of(plugin)
    fields, _ = toc_fields(plugin)
    print("true" if f"{plugin}/v{fields['Version']}" in tags(plugin) else "false")


def cmd_set_version(plugin, version):
    plugin = name_of(plugin)
    if not VERSION.match(version):
        fail(f"{version!r} isn't MAJOR.MINOR.PATCH")
    if f"{plugin}/v{version}" in tags(plugin):
        fail(f"{plugin} {version} is released already")
    path = toc_path(plugin)
    text = open(path, encoding="utf-8").read()
    text, n = re.subn(r"^## Version:.*$", f"## Version: {version}", text, count=1, flags=re.M)
    if n != 1:
        fail(f"{folder_of(plugin)}.toc has no ## Version line")
    open(path, "w", encoding="utf-8").write(text)
    print(f"{folder_of(plugin)}.toc: ## Version: {version}")


def cmd_notes(plugin, version):
    """The changelog section headed by the version (## 1.2.0 ...), or the one
    headed ## Unreleased when the version has none yet."""
    path = os.path.join(plugin_dir(plugin), "CHANGELOG.md")
    sections, current = {}, None
    for line in open(path, encoding="utf-8"):
        m = re.match(r"^##\s+(\S+)", line)
        if m:
            current = m.group(1).lower()
            sections.setdefault(current, [])
            continue
        if current:
            sections[current].append(line)
    body = sections.get(version) or sections.get("unreleased")
    print("".join(body).strip() if body else f"{name_of(plugin)} {version}")


def cmd_package(plugin):
    cmd_check(plugin)
    top, plugin = folder_of(plugin), name_of(plugin)
    fields, _ = toc_fields(plugin)
    version = fields["Version"]
    os.makedirs(DIST, exist_ok=True)
    out = os.path.join(DIST, f"{plugin}-{version}.zip")
    base = plugin_dir(plugin)
    count = 0
    with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
        for folder, dirs, files in os.walk(base):
            dirs[:] = sorted(d for d in dirs if not d.startswith(".")
                             and os.path.join(folder, d) != lib_link(plugin))
            for f in sorted(files):
                if not f.startswith("."):
                    path = os.path.join(folder, f)
                    z.write(path, os.path.join(top, os.path.relpath(path, base)))
                    count += 1
        for folder, dirs, files in os.walk(LIB):
            dirs[:] = sorted(d for d in dirs if not d.startswith("."))
            for f in sorted(files):
                if not f.startswith("."):
                    path = os.path.join(folder, f)
                    z.write(path, os.path.join(top, *LIB_AT.split("/"), os.path.relpath(path, LIB)))
                    count += 1
        z.write(os.path.join(ROOT, "LICENSE"), os.path.join(top, "LICENSE"))
        count += 1
    print(f"{os.path.relpath(out, ROOT)}: {count} files")
    if os.environ.get("GITHUB_OUTPUT"):
        with open(os.environ["GITHUB_OUTPUT"], "a") as gh:
            gh.write(f"zip={os.path.relpath(out, ROOT)}\n")


def cmd_link_lib():
    for plugin in plugins():
        link = lib_link(plugin)
        if os.path.islink(link):
            continue
        if os.path.exists(link):
            fail(f"{os.path.relpath(link, ROOT)} exists and isn't a link; move it away first")
        os.makedirs(os.path.dirname(link), exist_ok=True)
        os.symlink(os.path.relpath(LIB, os.path.dirname(link)), link)
        print(f"{os.path.relpath(link, ROOT)} -> lib/DaylightVault")


COMMANDS = {
    "plugins": (cmd_plugins, 0, 0),
    "folder": (cmd_folder, 1, 1),
    "touched": (cmd_touched, 2, 3),
    "check": (cmd_check, 1, 1),
    "released": (cmd_released, 1, 1),
    "set-version": (cmd_set_version, 2, 2),
    "notes": (cmd_notes, 2, 2),
    "package": (cmd_package, 1, 1),
    "link-lib": (cmd_link_lib, 0, 0),
}


def main():
    if len(sys.argv) < 2 or sys.argv[1] not in COMMANDS:
        sys.exit(__doc__)
    fn, least, most = COMMANDS[sys.argv[1]]
    args = sys.argv[2:]
    if not least <= len(args) <= most:
        sys.exit(__doc__)
    fn(*args)


if __name__ == "__main__":
    main()
