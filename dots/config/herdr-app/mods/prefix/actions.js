import { focused, notify, openOverlay, panes, run, setShared, shared, spaces } from "herdr";

// Keep only IDs. Opening a prefix must not enumerate all workspaces and panes.
export function history() {
  const f = focused();
  if (!f) return {};
  const recent = shared("prefix.recent") ?? [];
  const { space, tab, pane } = f;
  const current = recent[0];
  if (current?.space !== space || current?.tab !== tab || current?.pane !== pane) {
    setShared("prefix.recent", [{ space, tab, pane }, ...recent.slice(0, 31)]);
  }
  return { recent, space, tab, pane };
}

// Only query live targets for a history shortcut, so closed panes are skipped.
function previous(command, { recent = [], space, tab, pane }) {
  if (command === "lastPane") {
    const live = new Set(panes().filter(p => p.tab === tab).map(p => p.pane));
    return recent.find(r => r.tab === tab && r.pane !== pane && live.has(r.pane))?.pane;
  }
  const all = spaces();
  if (command === "lastTab") {
    const live = new Set(all.find(s => s.id === space)?.tabs.map(t => t.id));
    return recent.find(r => r.space === space && r.tab !== tab && live.has(r.tab))?.tab;
  }
  return recent.find(r => r.space !== space && all.some(s => s.id === r.space))?.space;
}

export function execute({ command, args = {} }, last) {
  switch (command) {
    case "worktree": {
      const f = focused();
      return openOverlay({
        mod: "worktree", kind: "dialog", width: 560, height: args.action === "open" ? 480 : 280,
        props: { ...args, space: f?.space, folder: f?.cwd },
      });
    }
    case "files":
      return openOverlay({ mod: "files", kind: "dialog", width: 680, height: 480 });
    case "reload":
      return notify({ title: "Herdr automatically reloads keys and settings" });
    case "lastPane":
    case "lastTab":
    case "lastSpace": {
      const id = previous(command, last);
      if (!id) return notify({ title: "No previous target in prefix history" });
      if (command === "lastPane") return run("pane.focus", { pane: id });
      return run(command === "lastTab" ? "tab.select" : "space.select", { id });
    }
    default:
      return run(command, args);
  }
}
