#!/usr/bin/env bun
/** Runs tools/build.py check for every plugin, as CI does. */
const list = Bun.spawnSync(["python3", "tools/build.py", "plugins"], { stderr: "inherit" });
if (list.exitCode !== 0) process.exit(list.exitCode);
const plugins: string[] = JSON.parse(list.stdout.toString());
let failed = 0;
for (const plugin of plugins) {
  const check = Bun.spawnSync(["python3", "tools/build.py", "check", plugin], {
    stdout: "inherit",
    stderr: "inherit",
  });
  if (check.exitCode !== 0) failed += 1;
}
process.exit(failed === 0 ? 0 : 1);
