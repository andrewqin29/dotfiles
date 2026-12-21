// Coding agents that notify through the terminal. The terminal is the sender,
// so an agent is known by the title or text it writes:
//   Claude Code  title "Claude Code" or "Claude Code · <session>"
//   Codex        title "Codex" (needs tui.notification_method = "osc777")
//   Antigravity  text "Antigravity CLI is ready for input"
.pragma library

var NAMES = ["claude", "codex", "agy"]
var TERMINAL = /ghostty|kitty|alacritty|^foot$/i

function known(name) { return NAMES.indexOf(name) >= 0 ? name : "" }

function identify(appIcon, summary, body) {
  if (!TERMINAL.test(String(appIcon || ""))) return ""
  if (/^Claude Code(?: · |$)/.test(summary)) return "claude"
  if (summary === "Codex") return "codex"
  if (/^Antigravity CLI\b/.test(body)) return "agy"
  return ""
}

// The whole card: no preview of the response. An agent stopped on a question
// or a permission prompt has not responded, so it says that instead.
var BLOCKED = {
  claude: /^Claude(?: Code)? needs your\b/,
  codex: /^(?:Approval requested|Codex wants to edit|Plan mode prompt:|Question:)/,
  agy: /^Antigravity CLI (?!is ready for input)/
}
function message(agent, body) {
  return BLOCKED[agent].test(body) ? "Agent needs input." : "Agent responded."
}

// Whether the window you are in is the session a notification names: Claude
// Code notifies even then, as "Claude Code · <session>" from a window titled
// "✳ <session>". Codex and Antigravity keep quiet themselves.
function watching(summary, windowClass, windowTitle) {
  if (!TERMINAL.test(String(windowClass || ""))) return false
  var named = /^Claude Code(?: · (.+))?$/.exec(String(summary || ""))
  return !!named && String(windowTitle || "").replace(/^[^\w\s] /, "") === (named[1] || "Claude Code")
}
