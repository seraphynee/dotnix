import { View, div } from "gpui-kit";
import { h_flex, v_flex } from "gpui-base";
import { checking, closeOverlay, nextCommand, props, run, settings, theme } from "herdr";
import { bindings, hints, leader } from "./bindings.js";
import { execute, history } from "./actions.js";

const directions = { h: "left", j: "down", k: "up", l: "right" };
const shifted = { "4": "$", "7": "&", "\\": "|", "/": "?" };
function chord(e) {
  const { key, modifiers: m } = e;
  if (m.control || m.alt || m.platform) return e.keystroke;
  if (key.length > 1) return key;
  if (m.shift) return shifted[key] ?? (e.key_char || key).toUpperCase();
  return e.key_char || key;
}

export default class Prefix extends View {
  init(_props, cx) {
    this.handle = cx.focus_handle();
    this.handle.focus();
    this.mode = "prefix";
    this.timer = 0;
    this.all = false;
    if (checking()) return;
    // Accept keystrokes immediately. Only draw the guide if the user pauses.
    cx.timer.after(120, cx => {
      this.visible = true;
      cx.notify();
    });
    // Herdr resolves mod-specific bindings before delivering raw events.
    cx.spawn(async cx => {
      while (true) {
        const command = await nextCommand();
        if (command === "literal") return this.press(leader, cx);
        if (this.mode === "copy" || this.mode === "resize") continue;
        return this.press(command, cx);
      }
    });
  }

  close() {
    this.timer++;
    closeOverlay(props().overlay);
  }

  press(key, cx, stroke = key) {
    if (key === "escape") return this.close();
    if (key === leader) {
      this.close();
      return run("terminal.send_key", { keys: leader });
    }
    if (this.mode === "resize" || this.mode === "copy") {
      const copy = this.mode === "copy";
      const direction = directions[key] ?? (Object.values(directions).includes(key) && key);
      if (direction) return run(copy ? "terminal.adjust_selection" : "pane.resize", { direction });
      if (key === "enter" || (copy && key === "y")) {
        if (copy) run("terminal.copy");
        this.close();
      }
      return;
    }
    if (key === "?") {
      this.timer++;
      this.mode = "prefix";
      this.visible = true;
      this.all = !this.all;
      return cx.notify();
    }

    const binding = bindings.get(key);
    // During repeats, ordinary typing (including x or g) must never close a pane or space.
    if (this.mode === "repeat" && !binding?.repeat) {
      this.close();
      return run("terminal.send_key", { keys: stroke });
    }
    if (!binding) return this.close();
    if (binding.command === "copy" || binding.command === "resize") {
      this.visible = true;
      this.mode = binding.command;
      if (this.mode === "copy") run("terminal.select");
      return cx.notify();
    }
    const last = history();
    if (!binding.repeat) this.close();
    execute(binding, last);
    if (binding.repeat) {
      this.mode = "repeat";
      const token = ++this.timer;
      cx.timer.after(500, () => {
        if (token === this.timer) this.close();
      });
      cx.notify();
    }
  }

  render() {
    const root = v_flex().id("prefix").track_focus(this.handle)
      .on_key_down((e, cx) => {
        cx.stop_propagation();
        this.press(chord(e), cx, e.keystroke);
      });
    if (!this.visible && !checking()) return root.h(1);

    const t = theme();
    const modes = {
      resize: [["hjkl / arrows", "Resize pane"], ["Enter", "Finish"]],
      copy: [["hjkl / arrows", "Extend selection"], ["y / Enter", "Copy"]],
    };
    const width = this.width ?? 960;
    const columns = Math.max(1, Math.min(8, Math.floor((width - 48) / 215)));
    const entries = modes[this.mode] ?? (this.all ? hints : hints.slice(0, Math.min(22, columns * 7)));
    const rows = [];
    for (let i = 0; i < entries.length; i += columns) {
      rows.push(h_flex().flex_none().h(23).children(entries.slice(i, i + columns).map(([key, label]) =>
        h_flex().w((width - 48) / columns).gap(8)
          .child(div().text_color(t.accent).font_semibold().child(key))
          .child(div().child(label)))));
    }
    // Herdr clamps the oversized top offset in mod.json to the lower window edge.
    const help = this.all ? "?  Fewer shortcuts" : "?  All shortcuts";
    return root.w_full().on_size_change(({ width }, cx) => {
      const logical = width / settings().zoom;
      if (this.width !== logical) {
        this.width = logical;
        cx.notify();
      }
    }).h(Math.min(240, 62 + 23 * rows.length)).p(14).gap(10)
      .bg(t.popover).text_size(13).text_color(t.foreground)
      .child(h_flex().justify_between()
        .child(div().font_semibold().child(leader + "   /   " + this.mode))
        .child(div().text_color(t.dim).child(modes[this.mode] ? "Esc  Exit mode" :
          help + "     " + leader + "  Send literal prefix     Esc  Cancel")))
      .child(v_flex().flex_1().min_h(0).overflow_y_scrollbar().children(rows));
  }
}
