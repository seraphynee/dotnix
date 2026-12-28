import keys from "./keys.js";

export const leader = keys.prefix.replaceAll("+", "-");
const names = { minus: "-", comma: ",", ampersand: "&" };
const plugins = Object.fromEntries(keys.command.map(({ command, key }) => [command, key]));

// Keep the shortcut labels and event lookup together. Only the GUI actions
// live here. Home Manager supplies the chords from the TUI configuration.
export const bindings = new Map();
export const hints = [];
function bind(action, label, command, args, repeat = false) {
  const chord = keys[action] ?? plugins[action];
  if (!chord?.startsWith("prefix+")) return;
  const suffix = chord.slice(7);
  const key = names[suffix] ?? suffix.replace(/^shift\+(.)$/, (_, c) => c.toUpperCase())
    .replace(/^(ctrl|alt)\+/, "$1-");
  hints.push([key.replace("1..9", "1–9"), label]);
  if (key.endsWith("1..9")) {
    for (let index = 1; index <= 9; index++) {
      bindings.set(key.replace("1..9", index), { command, args: { index } });
    }
  } else {
    bindings.set(key, { command, args, repeat });
  }
}

for (const direction of ["left", "down", "up", "right"]) {
  bind("focus_pane_" + direction, "Focus " + direction, "pane.go", { direction });
}
bind("new_tab", "New tab", "tab.new");
bind("next_tab", "Next tab", "tab.next");
bind("previous_tab", "Previous tab", "tab.prev");
bind("switch_tab", "Select tab", "tab.select");
bind("rename_tab", "Rename tab", "tab.rename");
bind("close_tab", "Close tab", "tab.close");
bind("split_horizontal", "Split below", "pane.split", { direction: "down" });
bind("split_vertical", "Split right", "pane.split", { direction: "right" });
bind("zoom", "Zoom pane", "pane.zoom");
bind("close_pane", "Close pane", "pane.close");
bind("rename_pane", "Rename pane", "pane.rename");
bind("last_pane", "Last pane", "lastPane");
bind("resize_mode", "Resize mode", "resize");
bind("copy_mode", "Copy mode", "copy");
bind("new_workspace", "New workspace", "space.new");
bind("switch_workspace", "Select workspace", "space.select");
bind("rename_workspace", "Rename workspace", "space.rename");
bind("close_workspace", "Close workspace", "space.close");
bind("focus_agent", "Select agent", "agent.select");
bind("goto", "Go to", "mod.open", { name: "picker" });
bind("toggle_sidebar", "Toggle sidebar", "layout.toggle", { id: "sidebar" });
bind("detach", "Minimize window", "window.minimize");
for (const direction of ["left", "down", "up", "right"]) {
  bind("swap_pane_" + direction, "Swap " + direction, "pane.swap", { direction }, true);
  bind("resize_pane_" + direction, "Resize " + direction, "pane.resize", { direction }, true);
}
for (const action of ["new", "open", "remove"]) {
  bind(action + "_worktree", action + " worktree", "worktree", { action });
}
bind("herdr-last.toggle-workspace", "Last workspace", "lastSpace");
bind("herdr-last.toggle-tab", "Last tab", "lastTab");
bind("cloudmanic.herdr-plus.projects", "Workspace picker", "mod.open", { name: "picker" });
bind("youguanxinqing.herdr-flash.flash", "Terminal search", "terminal.search");
bind("chmarax.herdr-nvim.pick-file", "File browser", "files");
bind("reload_config", "Automatic reload", "reload");
