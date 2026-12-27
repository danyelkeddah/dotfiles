#!/usr/bin/env bash
# rex comes from its own installer; this package links its config

configure() {
  symlink "$DOTS/rex/config" "$HOME/.config/rex"
  rex --autostart=false config reload >/dev/null 2>&1 || true   # only if a server is running
}

unconfigure() {
  unlink_dot "$HOME/.config/rex"
}
