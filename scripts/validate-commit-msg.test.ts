import { describe, expect, test } from "bun:test";
import { problemWith } from "./validate-commit-msg.ts";

describe("commit subjects", () => {
  test.each([
    "feat(lustre): let glows follow the accent color",
    "fix(bug): keep the bug button in place after a reload",
    "feat(hub)!: rename Join's ready to start",
    "docs: explain the overview cards",
    "Merge pull request #3 from V2-VanishsVault/tooling/husky-lint",
    'Revert "feat(rare): chime when a rare is near"',
  ])("accepts %s", (subject) => {
    expect(problemWith(subject)).toBeNull();
  });

  test.each([
    ["Let glows follow the accent color", "Conventional"],
    ["feat(lustre): Let glows follow the accent color", "Conventional"],
    ["feat(display): let glows follow the accent color", "Conventional"],
    ["feat(lustre): let glows follow the accent color.", "period"],
    [`feat(lustre): ${"a".repeat(100)}`, "exceeds"],
  ])("refuses %s", (subject, why) => {
    expect(problemWith(subject)).toContain(why);
  });
});
