/**
 * Ring the terminal bell when omp needs you: an `ask` form waits for an
 * answer, or a turn ends. The terminal turns the bell into a sound (Ghostty
 * `bell-features = audio`, kitty's audio bell).
 *
 * Under tmux and zellij omp's own notifications (completion.notify,
 * ask.notify, pty.notify) already end in a BEL, which tmux passes on to the
 * terminal, and herdr plays its own sound; there this does nothing, so the
 * bell never rings twice. Elsewhere (plain kitty) omp only sends an OSC 9/99
 * desktop notification, without a bell. Main interactive session only:
 * subagents finishing their tasks stay quiet.
 */

import { writeFileSync } from "node:fs";
import type { ExtensionAPI, ExtensionContext } from "@oh-my-pi/pi-coding-agent";

export default function (pi: ExtensionAPI) {
  const env = process.env;
  if (env.TMUX || env.ZELLIJ || env.HERDR_PANE_ID) return;

  function ring(ctx: ExtensionContext) {
    if (ctx.mode !== "tui" || ctx.agent.kind !== "main") return;
    try {
      writeFileSync("/dev/tty", "\x07");
    } catch {}
  }

  pi.on("tool_call", (event, ctx) => {
    if (event.toolName === "ask") ring(ctx);
  });
  pi.on("agent_end", (_event, ctx) => ring(ctx));
}
