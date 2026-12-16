#!/usr/bin/env bun
/**
 * Puts this checkout into the game, so /reload plays what's on disk.
 *
 *   bun run dev:link                    link every plugin into AddOns
 *   bun run dev:link --fork <checkout>  also run Daylight UI from a checkout of it (our fork)
 *   bun run dev:unlink                  take every link away and put back what was there
 *
 * The game's AddOns folder: --addons <path>, else $WOW_ADDONS.
 *
 * Plugins are linked as AddOns/<Plugin> -> plugins/<Plugin>, with the hub linked into
 * each one's Libs (tools/build.py link-lib). A real folder of the same name is never
 * touched: move it away first.
 *
 * With --fork, Daylight UI's own folders (DaylightUI and every DaylightUI_<Module> the
 * checkout has) are moved out of AddOns into a backup folder beside it, where the game
 * doesn't look, and linked to the checkout instead. The modules come from the checkout
 * too, so they always match its core. dev:unlink moves the originals back.
 *
 * Whatever branch is checked out is what the game loads: switch branches, then /reload.
 */
import { spawnSync } from "node:child_process";
import {
  existsSync,
  lstatSync,
  mkdirSync,
  readdirSync,
  readFileSync,
  readlinkSync,
  renameSync,
  rmdirSync,
  symlinkSync,
  unlinkSync,
  writeFileSync,
} from "node:fs";
import { basename, dirname, join, resolve } from "node:path";

const ROOT = resolve(import.meta.dir, "..");
export const BACKUP_NAME = "AddOns.daylight-vault-backup";
const STATE = "links.json";

type State = { links: string[]; moved: string[] };

function isLink(path: string): boolean {
  try {
    return lstatSync(path).isSymbolicLink();
  } catch {
    return false;
  }
}

function exists(path: string): boolean {
  return isLink(path) || existsSync(path);
}

export function backupDir(addons: string): string {
  return join(dirname(addons), BACKUP_NAME);
}

function readState(addons: string): State {
  const file = join(backupDir(addons), STATE);
  if (!existsSync(file)) return { links: [], moved: [] };
  return JSON.parse(readFileSync(file, "utf8")) as State;
}

function writeState(addons: string, state: State): void {
  mkdirSync(backupDir(addons), { recursive: true });
  writeFileSync(join(backupDir(addons), STATE), `${JSON.stringify(state, null, 2)}\n`);
}

/** Links name in AddOns to target. A link elsewhere is remade; a real folder is refused. */
function link(addons: string, name: string, target: string, state: State, log: string[]): void {
  const at = join(addons, name);
  if (isLink(at)) {
    if (readlinkSync(at) === target) {
      log.push(`already linked: ${name}`);
      if (!state.links.includes(name)) state.links.push(name);
      return;
    }
    unlinkSync(at);
  } else if (exists(at)) {
    throw new Error(
      `${at} is a real folder, not a link. Move it out of AddOns, then run this again.`,
    );
  }
  symlinkSync(target, at);
  if (!state.links.includes(name)) state.links.push(name);
  log.push(`linked: ${name} -> ${target}`);
}

/** Moves a real folder out of AddOns into the backup, once. */
function moveAside(addons: string, name: string, state: State, log: string[]): void {
  const at = join(addons, name);
  if (isLink(at) || !exists(at)) return;
  const to = join(backupDir(addons), name);
  if (exists(to)) throw new Error(`${to} already holds a backup of ${name}. Run dev:unlink first.`);
  mkdirSync(backupDir(addons), { recursive: true });
  renameSync(at, to);
  state.moved.push(name);
  log.push(`moved aside: ${name}`);
}

export function plugins(root = ROOT): string[] {
  const dir = join(root, "plugins");
  return readdirSync(dir).filter((name) => existsSync(join(dir, name, `${name}.toc`)));
}

/** Daylight UI's folders in a checkout: the core and each DaylightUI_<Module>. */
export function forkFolders(fork: string): Map<string, string> {
  if (!existsSync(join(fork, "DaylightUI.toc"))) {
    throw new Error(`${fork} isn't a Daylight UI checkout: no DaylightUI.toc in it.`);
  }
  const folders = new Map([["DaylightUI", fork]]);
  for (const name of readdirSync(fork)) {
    if (name.startsWith("DaylightUI_") && existsSync(join(fork, name, `${name}.toc`))) {
      folders.set(name, join(fork, name));
    }
  }
  return folders;
}

export function linkAll(addons: string, opts: { fork?: string; root?: string } = {}): string[] {
  const root = opts.root ?? ROOT;
  const log: string[] = [];
  const state = readState(addons);
  for (const name of plugins(root)) link(addons, name, join(root, "plugins", name), state, log);
  if (opts.fork) {
    for (const [name, target] of forkFolders(resolve(opts.fork))) {
      moveAside(addons, name, state, log);
      link(addons, name, target, state, log);
    }
  }
  writeState(addons, state);
  return log;
}

export function unlinkAll(addons: string): string[] {
  const log: string[] = [];
  const state = readState(addons);
  for (const name of state.links) {
    const at = join(addons, name);
    if (isLink(at)) {
      unlinkSync(at);
      log.push(`unlinked: ${name}`);
    }
  }
  for (const name of state.moved) {
    const from = join(backupDir(addons), name);
    const at = join(addons, name);
    if (!exists(from)) continue;
    if (exists(at)) {
      log.push(`left in the backup: ${name} (AddOns already has one)`);
      continue;
    }
    renameSync(from, at);
    log.push(`put back: ${name}`);
  }
  const dir = backupDir(addons);
  if (existsSync(join(dir, STATE))) unlinkSync(join(dir, STATE));
  if (existsSync(dir) && readdirSync(dir).length === 0) rmdirSync(dir);
  return log;
}

function arg(args: string[], flag: string): string | undefined {
  const i = args.indexOf(flag);
  return i >= 0 ? args[i + 1] : undefined;
}

if (import.meta.main) {
  const args = process.argv.slice(2);
  const addons = arg(args, "--addons") ?? process.env.WOW_ADDONS;
  if (!addons || basename(addons) !== "AddOns" || !existsSync(addons)) {
    console.error(
      "dev-link: give the game's Interface/AddOns folder: --addons <path>, or set WOW_ADDONS.",
    );
    process.exit(1);
  }
  try {
    if (args[0] === "unlink") {
      for (const line of unlinkAll(addons)) console.log(line);
    } else {
      const lib = spawnSync("python3", [join(ROOT, "tools", "build.py"), "link-lib"], {
        stdio: "inherit",
      });
      if (lib.status !== 0) process.exit(lib.status ?? 1);
      for (const line of linkAll(addons, { fork: arg(args, "--fork") })) console.log(line);
    }
    console.log("\nIn the game: /reload (or log in again if the list of addons changed).");
  } catch (error) {
    console.error(`dev-link: ${(error as Error).message}`);
    process.exit(1);
  }
}
