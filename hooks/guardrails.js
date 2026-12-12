// PreToolUse guardrails, one script, dispatches on tool name (wire with matcher "Write|Edit|Bash"):
//  - Write/Edit: block content that looks like a secret (patterns from awesome-claude-code-toolkit, Apache-2.0)
//  - Bash: ask before force pushes and pushes that mention main/master
// Claude Code passes hook input as JSON on stdin; exit 2 blocks and feeds stderr back to Claude.
let s = ""; process.stdin.on("data", d => s += d).on("end", () => {
  const { tool_name: tool, tool_input: t = {} } = JSON.parse(s || "{}");

  if (tool === "Write" || tool === "Edit") {
    const text = [t.content, t.new_string].filter(Boolean).join("\n");
    const pats = {
      "AWS Access Key": /AKIA[0-9A-Z]{16}/, "AWS Secret Key": /aws_secret_access_key\s*=\s*["']?[A-Za-z0-9/+=]{40}/i,
      "GitHub Token": /(ghp|gho|ghu|ghs|ghr)_[A-Za-z0-9_]{36,}/, "Private Key": /-----BEGIN (RSA|EC|OPENSSH|PGP) PRIVATE KEY-----/,
      "Generic API Key": /api[_-]?key\s*[:=]\s*["'][a-zA-Z0-9]{20,}["']/i, "Slack Token": /xox[bpors]-[0-9a-zA-Z-]{10,}/,
      "Database URL with password": /(postgres|mysql|mongodb|redis):\/\/[^:\s]+:[^@\s]+@/, "JWT": /eyJ[A-Za-z0-9_-]{10,}\.eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}/,
    };
    const hit = Object.keys(pats).filter(k => pats[k].test(text));
    if (hit.length) { console.error(`Blocked: possible secret(s) in ${t.file_path || "file"}: ${hit.join(", ")}. Use an env var or placeholder.`); process.exit(2); }
  }

  if (tool === "Bash") {
    const cmd = t.command || "";
    const push = /\bgit\s+push\b/.test(cmd);
    const force = /\s(--force(-with-lease)?|-f)(\s|$)/.test(cmd);
    const main = /\b(main|master)\b/.test(cmd);
    if (push && (force || main)) console.log(JSON.stringify({ hookSpecificOutput: { hookEventName: "PreToolUse", permissionDecision: "ask",
      permissionDecisionReason: (force ? "Force push rewrites remote history. " : "") + (main ? "Pushing to main/master: use a branch + PR. " : "") } }));
  }
});
