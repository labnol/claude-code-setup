#!/bin/sh
input=$(cat)
cwd=$(echo "$input" | jq -r '.cwd // .workspace.current_dir // "."')
model=$(echo "$input" | jq -r '.model.display_name // ""')
used=$(echo "$input" | jq -r '.context_window.used_percentage // empty')

# ── Colors ─────────────────────────────────────────────────────────────────
RESET='\033[0m'
BOLD='\033[1m'
DIM='\033[2m'
# Palette: muted slate tones with accent pops
C_PATH='\033[38;5;110m'    # soft steel blue  — directory
C_SEP='\033[38;5;240m'     # dark gray         — separators / punctuation
C_BRANCH='\033[38;5;183m'  # soft lavender     — branch name
C_DIRTY='\033[38;5;215m'   # muted amber       — dirty indicator
C_CLEAN='\033[38;5;114m'   # soft sage green   — clean indicator
C_CTX_OK='\033[38;5;109m'  # muted teal        — context bar (healthy)
C_CTX_WARN='\033[38;5;179m' # muted gold        — context bar (>60%)
C_CTX_HOT='\033[38;5;167m' # muted rose        — context bar (>85%)
C_MODEL='\033[38;5;246m'   # medium gray       — model name

# ── Directory ──────────────────────────────────────────────────────────────
home="$HOME"
case "$cwd" in
  "$home") pretty_cwd="~" ;;
  "$home"/*) pretty_cwd="~/$(echo "$cwd" | sed "s|^$home/||")" ;;
  *) pretty_cwd="$cwd" ;;
esac

# ── Git ────────────────────────────────────────────────────────────────────
branch=$(git -C "$cwd" -c gc.auto=0 symbolic-ref --short HEAD 2>/dev/null)
if [ -n "$branch" ]; then
  porcelain=$(git -C "$cwd" -c gc.auto=0 status --porcelain 2>/dev/null)
  staged=$(echo "$porcelain" | grep -c '^[MADRC]')
  unstaged=$(echo "$porcelain" | grep -c '^.[MDAU?]')
  if [ -n "$porcelain" ]; then
    dot_color="$C_DIRTY"
    dot="●"
  else
    dot_color="$C_CLEAN"
    dot="●"
  fi
  git_part="$(printf "${C_SEP}on ${C_BRANCH}${branch}${C_SEP} ${dot_color}${dot}${RESET}")"
else
  git_part=""
fi

# ── Context bar ────────────────────────────────────────────────────────────
if [ -n "$used" ]; then
  # Pick color based on usage level
  used_int=$(printf '%.0f' "$used")
  if [ "$used_int" -ge 85 ]; then
    bar_color="$C_CTX_HOT"
  elif [ "$used_int" -ge 60 ]; then
    bar_color="$C_CTX_WARN"
  else
    bar_color="$C_CTX_OK"
  fi
  # 8-segment block bar (▏▎▍▌▋▊▉█)
  filled=$(( used_int * 8 / 100 ))
  empty=$(( 8 - filled ))
  bar=""
  i=0
  while [ $i -lt $filled ]; do bar="${bar}█"; i=$(( i + 1 )); done
  while [ $i -lt 8 ];       do bar="${bar}░"; i=$(( i + 1 )); done
  ctx_part="$(printf "${C_SEP}ctx ${bar_color}${bar}${C_SEP} ${bar_color}${used_int}%%${RESET}")"
else
  ctx_part=""
fi

# ── Model ──────────────────────────────────────────────────────────────────
if [ -n "$model" ]; then
  model_part="$(printf "${C_SEP}· ${C_MODEL}${model}${RESET}")"
else
  model_part=""
fi

# ── Compose ────────────────────────────────────────────────────────────────
# Build the right-side cluster only with present pieces
right=""
if [ -n "$git_part" ] && [ -n "$ctx_part" ] && [ -n "$model_part" ]; then
  right="  ${git_part}  ${ctx_part}  ${model_part}"
elif [ -n "$git_part" ] && [ -n "$ctx_part" ]; then
  right="  ${git_part}  ${ctx_part}"
elif [ -n "$git_part" ] && [ -n "$model_part" ]; then
  right="  ${git_part}  ${model_part}"
elif [ -n "$ctx_part" ] && [ -n "$model_part" ]; then
  right="  ${ctx_part}  ${model_part}"
elif [ -n "$git_part" ]; then
  right="  ${git_part}"
elif [ -n "$ctx_part" ]; then
  right="  ${ctx_part}"
elif [ -n "$model_part" ]; then
  right="  ${model_part}"
fi

printf '%b\n' "${C_PATH}${pretty_cwd}${RESET}${right}"
