/**
 * Neovim as omp's external editor (Ctrl+E edits the prompt draft, see
 * keybindings.yml; Alt+G a local:// file).
 *
 * ~/.config/nvim/scripts/omp-editor opens the draft as a new buffer in the
 * tmux session's Neovim (this window's first), or in a Neovim split off
 * omp's pane when none runs, and returns once the buffer is closed; see
 * ~/.config/nvim/lua/config/omp_editor.lua.
 *
 * omp opens $VISUAL, else $EDITOR, which stay plain nvim for everything else
 * (fish conf.d/10-env.fish). Setting it here, in omp's own process, covers
 * every way omp starts: a fish prompt, tmux splits and popups, workmux panes.
 */

import * as os from "node:os";
import * as path from "node:path";
import type { ExtensionAPI } from "@oh-my-pi/pi-coding-agent";

export default function (_pi: ExtensionAPI) {
  process.env.VISUAL = path.join(os.homedir(), ".config/nvim/scripts/omp-editor");
}
