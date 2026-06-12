#!/usr/bin/env bash
# rust_forge — Termux setup
set -e

DIR="$(cd "$(dirname "$0")" && pwd)"

echo ""
echo "  🦀 rust_forge setup"
echo "  ==================="
echo ""

# --- packages -------------------------------------------------------------
if [ -n "$TERMUX_VERSION" ] || [ -d "/data/data/com.termux/files/usr" ]; then
  echo "→ Termux detected. Installing packages: rust, git, python, curl ..."
  pkg install -y rust git python curl
else
  echo "⚠ This doesn't look like Termux."
  echo "  Make sure rust (rustc+cargo), git and python3 are installed, then re-run if needed."
fi

# --- executables + PATH ----------------------------------------------------
chmod +x "$DIR/bin/forge" "$DIR/bin/ferris"

# write PATH into every shell rc that matters (bash always; zsh when present)
add_path_to() {
  touch "$1"
  if ! grep -qF "$DIR/bin" "$1"; then
    printf '\n# rust_forge\nexport PATH="%s/bin:$PATH"\n' "$DIR" >> "$1"
    echo "→ Added $DIR/bin to PATH (in $1)"
  fi
}
add_path_to "$HOME/.bashrc"
if [ -f "$HOME/.zshrc" ] || [ "${SHELL##*/}" = "zsh" ]; then
  add_path_to "$HOME/.zshrc"
fi

# which rc file should the user source / put their key in?
RC_HINT="~/.bashrc"
[ "${SHELL##*/}" = "zsh" ] && RC_HINT="~/.zshrc"

# --- taskforge scaffold (capstone M0) ---------------------------------------
if [ ! -d "$HOME/taskforge" ]; then
  if command -v cargo >/dev/null 2>&1; then
    (cd "$HOME" && cargo new taskforge)
    echo "→ Scaffolded ~/taskforge with cargo new"
    echo "  M0 is YOURS to finish: edit ~/taskforge/src/main.rs to print your own"
    echo "  welcome banner, then:  cd ~/taskforge && git add -A && git commit -m 'M0: setup'"
  else
    echo "⚠ cargo not found — scaffold the capstone later with: cargo new ~/taskforge"
  fi
else
  echo "→ ~/taskforge already exists — leaving it alone"
fi

# --- Groq key ---------------------------------------------------------------
if [ -z "$GROQ_API_KEY" ]; then
  echo ""
  echo "→ ferris (the coach) needs a free Groq API key:"
  echo "   1. Create one at  https://console.groq.com/keys"
  echo "   2. Save it:       echo 'export GROQ_API_KEY=\"gsk_your_key\"' >> $RC_HINT"
  echo "   (forge + the dashboard work fine without it)"
fi

echo ""
echo "  Done! Now run:"
echo "  --------------"
echo "    source $RC_HINT"
echo "    forge status      # your chapter tracker"
echo "    forge serve       # dashboard → open http://127.0.0.1:8765 in your browser"
echo "    ferris            # your Rust coach (Groq compound)"
echo ""
echo "  Tip: long first compiles? keep the CPU awake with: termux-wake-lock"
echo ""
