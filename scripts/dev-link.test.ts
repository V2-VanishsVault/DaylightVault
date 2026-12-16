import { afterEach, beforeEach, describe, expect, test } from "bun:test";
import {
  existsSync,
  lstatSync,
  mkdirSync,
  mkdtempSync,
  readFileSync,
  rmSync,
  writeFileSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { BACKUP_NAME, linkAll, unlinkAll } from "./dev-link.ts";

let dir: string;
let addons: string;
let root: string;
let fork: string;

function folder(path: string, toc: string, marker = "") {
  mkdirSync(path, { recursive: true });
  writeFileSync(join(path, toc), `## Title: ${marker}\n`);
}

beforeEach(() => {
  dir = mkdtempSync(join(tmpdir(), "dev-link-"));
  addons = join(dir, "Interface", "AddOns");
  root = join(dir, "repo");
  fork = join(dir, "fork");
  folder(join(root, "plugins", "BugVault"), "BugVault.toc");
  folder(join(root, "plugins", "LustreVault"), "LustreVault.toc");
  folder(fork, "DaylightUI.toc", "fork");
  folder(join(fork, "DaylightUI_Bags"), "DaylightUI_Bags.toc", "fork");
  folder(join(addons, "DaylightUI"), "DaylightUI.toc", "installed");
  folder(join(addons, "DaylightUI_Bags"), "DaylightUI_Bags.toc", "installed");
  folder(join(addons, "BigWigs"), "BigWigs.toc");
});
afterEach(() => rmSync(dir, { recursive: true, force: true }));

const isLink = (p: string) => lstatSync(p).isSymbolicLink();
const title = (p: string) => readFileSync(p, "utf8").trim();

describe("dev-link", () => {
  test("links the plugins, leaves Daylight UI alone without --fork", () => {
    linkAll(addons, { root });
    expect(isLink(join(addons, "BugVault"))).toBe(true);
    expect(isLink(join(addons, "LustreVault"))).toBe(true);
    expect(isLink(join(addons, "DaylightUI"))).toBe(false);
  });

  test("--fork moves Daylight UI's folders aside and unlink puts them back", () => {
    linkAll(addons, { root, fork });
    expect(title(join(addons, "DaylightUI", "DaylightUI.toc"))).toBe("## Title: fork");
    expect(title(join(addons, "DaylightUI_Bags", "DaylightUI_Bags.toc"))).toBe("## Title: fork");
    expect(existsSync(join(dir, "Interface", BACKUP_NAME, "DaylightUI"))).toBe(true);
    expect(isLink(join(addons, "BigWigs"))).toBe(false);

    linkAll(addons, { root, fork });
    unlinkAll(addons);
    expect(isLink(join(addons, "DaylightUI"))).toBe(false);
    expect(title(join(addons, "DaylightUI", "DaylightUI.toc"))).toBe("## Title: installed");
    expect(title(join(addons, "DaylightUI_Bags", "DaylightUI_Bags.toc"))).toBe(
      "## Title: installed",
    );
    expect(existsSync(join(addons, "BugVault"))).toBe(false);
    expect(existsSync(join(dir, "Interface", BACKUP_NAME))).toBe(false);
    expect(existsSync(join(addons, "BigWigs"))).toBe(true);
  });

  test("never touches a real folder with a plugin's name", () => {
    folder(join(addons, "BugVault"), "BugVault.toc", "someone else's");
    expect(() => linkAll(addons, { root })).toThrow("real folder");
    expect(title(join(addons, "BugVault", "BugVault.toc"))).toBe("## Title: someone else's");
  });
});
