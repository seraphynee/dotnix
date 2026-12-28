import { focused, notify, openOverlay, panes, run, setShared, shared, spaces } from "herdr";

// A popup only sees focus when opened. Remember the last two distinct
// targets in each workspace/tab and prune closed targets on the next open.
export function history() {
  const f = focused();
  if (!f) return {};
  const old = shared("prefix.history") ?? {};
  const next = {};
  function previous(scope, current, ids) {
    const pair = (old[scope] ?? []).filter(id => ids.includes(id));
    if (current && current !== pair[0]) pair.unshift(current);
    if (pair.length) next[scope] = pair.slice(0, 2);
    return pair[1];
  }
  const all = spaces();
  const last = { lastSpace: previous("spaces", f.space, all.map(s => s.id)) };
  const targets = panes();
  for (const space of all) {
    const active = space.id === f.space;
    const tab = previous("tabs/" + space.id, active && f.tab, space.tabs.map(t => t.id));
    if (active) last.lastTab = tab;
    for (const t of space.tabs) {
      const ids = targets.filter(p => p.tab === t.id).map(p => p.pane);
      const pane = previous("panes/" + t.id, t.id === f.tab && f.pane, ids);
      if (t.id === f.tab) last.lastPane = pane;
    }
  }
  if (JSON.stringify(old) !== JSON.stringify(next)) setShared("prefix.history", next);
  return last;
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
      const id = last[command];
      if (!id) return notify({ title: "No previous target in prefix history" });
      if (command === "lastPane") return run("pane.focus", { pane: id });
      return run(command === "lastTab" ? "tab.select" : "space.select", { id });
    }
    default:
      return run(command, args);
  }
}
