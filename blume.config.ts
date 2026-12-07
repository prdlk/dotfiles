import { defineConfig } from "blume";

export default defineConfig({
  title: "dots",
  description:
    "prdlk's dotfiles, managed with chezmoi: shells, editors, tmux and TUI tools for Arch, macOS and Ubuntu.",
  github: {
    owner: "prdlk",
    repo: "dotfiles",
    branch: "main",
  },
  deployment: {
    site: "https://dots.prd.lk",
  },
});
