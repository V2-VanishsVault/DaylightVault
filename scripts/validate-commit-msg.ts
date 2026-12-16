#!/usr/bin/env bun
/**
 * Husky commit-msg, and CI's pull request title check: Conventional Commits
 * (https://www.conventionalcommits.org) with this repository's scopes.
 *
 * Format: type(scope)!?: subject
 * The subject reads like Daylight UI's own: one plain sentence, lower-case first word,
 * saying what changes for the player.
 *   feat(lustre): let glows follow the accent color
 *   fix(bug): keep the bug button in place after a reload
 *
 * Usage: bun scripts/validate-commit-msg.ts <message file>
 *        bun scripts/validate-commit-msg.ts --subject "<text>"
 */
import { readFileSync } from "node:fs";

export const COMMIT_TYPES = [
  "feat",
  "fix",
  "docs",
  "style",
  "refactor",
  "perf",
  "test",
  "build",
  "ci",
  "chore",
  "revert",
] as const;

/** One scope per plugin, then the shared parts. */
export const SCOPES = [
  "lustre",
  "bug",
  "beacon",
  "rare",
  "guided",
  "hub",
  "tools",
  "ci",
  "docs",
  "store",
  "deps",
  "repo",
] as const;

export const MAX_SUBJECT_LENGTH = 100;

/** Git's own merge, revert, fixup and squash subjects. */
const ALLOWED_EXCEPTIONS: RegExp[] = [
  /^Merge /,
  /^Revert "/,
  /^(fixup|squash)! /,
  /^Initial commit$/i,
];

const CONVENTIONAL_SUBJECT = new RegExp(
  `^(${COMMIT_TYPES.join("|")})(\\((${SCOPES.join("|")})\\))?(!)?: [^\\sA-Z].*$`,
);

/** Why a subject is refused, or null when it passes. */
export function problemWith(subject: string): string | null {
  if (ALLOWED_EXCEPTIONS.some((pattern) => pattern.test(subject))) return null;
  if (subject.length > MAX_SUBJECT_LENGTH) {
    return `subject exceeds ${MAX_SUBJECT_LENGTH} characters (${subject.length})`;
  }
  if (subject.endsWith(".")) return "subject must not end with a period";
  if (!CONVENTIONAL_SUBJECT.test(subject)) {
    return [
      "message must follow Conventional Commits",
      "",
      "  type(scope)!?: subject     (subject starts lower-case)",
      "",
      `  Types:  ${COMMIT_TYPES.join(", ")}`,
      `  Scopes: ${SCOPES.join(", ")}`,
      "",
      "  Examples:",
      "    feat(lustre): let glows follow the accent color",
      "    fix(bug): keep the bug button in place after a reload",
      "    ci(repo): check pull request titles",
    ].join("\n");
  }
  return null;
}

function subjectOf(raw: string): string {
  return (
    raw
      .split("\n")
      .find((line) => line.trim() && !line.startsWith("#"))
      ?.trim() ?? ""
  );
}

if (import.meta.main) {
  const args = process.argv.slice(2);
  const subject =
    args[0] === "--subject"
      ? (args[1] ?? "").trim()
      : subjectOf(readFileSync(args[0] ?? "", "utf8"));
  if (!subject) {
    console.error("commit-msg: empty commit message");
    process.exit(1);
  }
  const problem = problemWith(subject);
  if (problem) {
    console.error(`commit-msg: ${problem}`);
    console.error(`\n  Got: ${subject}`);
    process.exit(1);
  }
}
