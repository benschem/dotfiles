#!/usr/bin/env bash
input=$(cat)

cwd=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // empty')
model=$(echo "$input" | jq -r '.model.display_name // empty')
effort_level=$(echo "$input" | jq -r '.effort.level // empty')
input_tokens=$(echo "$input" | jq -r '.context_window.total_input_tokens // empty')
cache_expires_at=$(echo "$input" | jq -r '.prompt_cache.expires_at // empty')
cache_warm_until=$(echo "$input" | jq -r '.prompt_cache.expires_at // empty | strflocaltime("%H:%M")')

# Shorten home directory to ~
home="$HOME"
short_cwd="${cwd/#$home/\~}"

# Git branch (skip optional locks)
git_branch=""
if git -C "$cwd" rev-parse --git-dir > /dev/null 2>&1; then
  branch=$(git -C "$cwd" --no-optional-locks symbolic-ref --short HEAD 2>/dev/null)
  if [ -n "$branch" ]; then
    git_branch="$branch"
  fi
fi

# Format token count (e.g. 12345 -> 12.3k, 1234567 -> 1.2M)
format_tokens() {
  local n=$1
  if [ -z "$n" ] || [ "$n" = "null" ] || [ -z "$n" ]; then echo ""; return; fi
  if [ "$n" -ge 1000000 ]; then
    printf '%.1fM' "$(echo "$n / 1000000" | bc -l)"
  elif [ "$n" -ge 1000 ]; then
    printf '%.1fk' "$(echo "$n / 1000" | bc -l)"
  else
    echo "$n"
  fi
}

# Brighter colors: normal intensity, subtle hues
# 90=gray, 36=cyan, 35=magenta, 33=yellow, 31=red
pipe="\033[90m | \033[0m"
parts=()
[ -n "$short_cwd" ] && parts+=("\033[36m${short_cwd}\033[0m")
[ -n "$git_branch" ] && parts+=("\033[35m${git_branch}\033[0m")
model_label="$model"
[ -n "$effort_level" ] && model_label+=" (${effort_level})"
[ -n "$model" ] && parts+=("\033[90m${model_label}\033[0m")

# Join with pipes
result=""
for i in "${!parts[@]}"; do
  if [ "$i" -gt 0 ]; then
    result+="$pipe"
  fi
  result+="${parts[$i]}"
done

# Context gets its own row so a narrow window can't cut it off. The thresholds are
# absolute token counts because, as a share of the 1M window, 300k looks roomy.
context_line=""
if [ -n "$input_tokens" ]; then
  context_colour="\033[90m"
  if [ "$input_tokens" -ge 200000 ]; then
    context_colour="\033[31m"
  elif [ "$input_tokens" -ge 150000 ]; then
    context_colour="\033[33m"
  fi
  context_text="ctx $(format_tokens "$input_tokens")"
  # Once the cache is cold, the next message writes the whole context to it again. Claude Code
  # reruns this script when expires_at passes, so it flips to cold while the session is idle.
  if [ -n "$cache_expires_at" ]; then
    if [ "$(date +%s)" -ge "$cache_expires_at" ]; then
      context_text+=" · cold"
    else
      context_text+=" · warm till ${cache_warm_until}"
    fi
  fi
  context_line="${context_colour}${context_text}\033[0m"
fi

printf "%b" "$result"
if [ -n "$context_line" ]; then
  printf "\n%b" "$context_line"
fi
