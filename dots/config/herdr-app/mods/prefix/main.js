import { View, div } from "gpui-kit";
import { h_flex, v_flex } from "gpui-base";
import { checking, closeOverlay, nextCommand, props, run, theme } from "herdr";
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
    this.last = history();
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
      this.mode = binding.command;
      if (this.mode === "copy") run("terminal.select");
      return cx.notify();
    }
    if (!binding.repeat) this.close();
    execute(binding, this.last);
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
    const t = theme();
    const modes = {
      resize: [["hjkl / arrows", "Resize pane"], ["Enter", "Finish"]],
      copy: [["hjkl / arrows", "Extend selection"], ["y / Enter", "Copy"]],
    };
    const rows = modes[this.mode] ?? (this.all ? hints : hints.slice(0, 22));
    const column = entries => v_flex().flex_1().gap(5).children(entries.map(([key, label]) =>
      h_flex().h(18).gap(6)
        .child(div().w(88).text_color(t.accent).child(key))
        .child(div().child(label))));
    const middle = Math.ceil(rows.length / 2);
    return v_flex().id("prefix").track_focus(this.handle)
      .on_key_down((e, cx) => {
        cx.stop_propagation();
        this.press(chord(e), cx, e.keystroke);
      })
      .size_full().p(16).gap(12).bg(t.popover).text_size(13).text_color(t.foreground)
      .child(h_flex().justify_between()
        .child(div().font_semibold().child(leader + "   /   " + this.mode))
        .child(div().text_color(t.dim).child("Esc  Cancel")))
      .child(v_flex().flex_1().min_h(0).overflow_y_scrollbar()
        .child(h_flex().flex_none().gap(10).child(column(rows.slice(0, middle))).child(column(rows.slice(middle)))))
      .child(div().text_color(t.dim).child(modes[this.mode] ? "Esc  Exit mode" :
        (this.all ? "?  Fewer shortcuts" : "?  All shortcuts") + "     " + leader + "  Send literal prefix"));
  }
}
