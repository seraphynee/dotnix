import { focused, notify, openOverlay, run } from "herdr";

export function execute({ command, args = {} }) {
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
    default:
      return run(command, args);
  }
}
