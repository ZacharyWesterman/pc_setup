#!/usr/bin/env bash
cd "${BASH_SOURCE%/*}" || exit 1

! which zed &>/dev/null && echo -e "\033[0;31mERROR: Zed editor is not installed, so settings were not updated for it.\033[0m" && exit 1

# Adjust preferences how I like.
cat <<EOF
// Zed settings
//
// For information on how to configure Zed, see the Zed
// documentation: https://zed.dev/docs/configuring-zed
//
// To see all of Zed's default settings without changing your
// custom settings, run \`zed: open default settings\` from the
// command palette (cmd-shift-p / ctrl-shift-p)
{
  "use_system_path_prompts": false,
  "on_new_window": "readme",
  "format_on_save": "on",
  "disable_ai": true,
  "project_panel": {
    "dock": "left"
  },
  "outline_panel": {
    "dock": "left"
  },
  "collaboration_panel": {
    "dock": "left"
  },
  "agent": {
    "dock": "right",
    "favorite_models": [],
    "model_parameters": []
  },
  "git_panel": {
    "dock": "left"
  },
  "ui_font_size": 16,
  "buffer_font_size": 15,
  "theme": {
    "mode": "system",
    "light": "One Light",
    "dark": "Ayu Dark",
  },
}
EOF > ~/.var/app/dev.zed.Zed/config/zed/settings.json
