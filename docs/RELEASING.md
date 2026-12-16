# Releasing

Each plugin is versioned and released on its own. Its tags are `<Plugin>/v<version>` (`LustreVault/v1.0.0`), so every plugin keeps its own version line. Versions are `MAJOR.MINOR.PATCH`; anything below 1.0.0 is released as a GitHub pre-release.

## The workflows

| File | Does |
|---|---|
| `<plugin>.yml` (one per plugin) | On pull requests and pushes to `main`: checks the plugin when the change reaches it (its folders, or a shared file). On Run workflow or a tag: releases it. |
| `_check.yml` | The checks: the `.toc` and its files, luacheck, a Lua 5.1 parse of every file, a package uploaded as a build artifact. |
| `_release.yml` | Check, tag, package, GitHub release with the changelog section. |
| `repo.yml` | Lints everything, checks every plugin, and makes sure every plugin has its own workflow. |

Every plugin workflow ends in a job named `<Plugin> CI` that always reports, passing when the plugin wasn't touched. Branch rules require those jobs and `Repository checks`.

## Releasing a plugin

1. **Pick the version** in a pull request: `python3 tools/build.py set-version LustreVault 1.2.0`, and rename the CHANGELOG's `## Unreleased` to `## 1.2.0`. Merge it.
2. **Release it:** Actions › Lustre Vault › Run workflow (on `main`). The workflow checks the plugin, tags the commit `LustreVault/v1.2.0`, packages it and makes the GitHub release with the zip and the changelog section.

   Or tag it yourself: push a tag `LustreVault/v1.2.0` on a commit whose `.toc` says 1.2.0.

The workflow refuses a version that's released already, and a tag that doesn't match the `.toc`. It never pushes commits, so `main` can stay protected.

## Store uploads

After 1.0, each plugin gets a CurseForge project and a Wago project. Then `_release.yml` gains two steps after the GitHub release, both skipped while a plugin's project isn't set:

- **CurseForge:** upload the zip to the plugin's project with the changelog, for the WoW: Forever game version. Needs the repository secret `CURSEFORGE_TOKEN` and a variable `CURSEFORGE_ID_<PLUGIN>` per plugin.
- **Wago:** upload the zip with the changelog, for the Forever patch. Needs the secret `WAGO_TOKEN` and a variable `WAGO_ID_<PLUGIN>`.

The store pages' descriptions are `store/<Plugin>/curseforge.md` and `wago.md`; their images come from `store/<Plugin>/gallery/` on `main`, so the description and the gallery match. Upload the gallery to each site's image gallery with the captions from the gallery's README.
