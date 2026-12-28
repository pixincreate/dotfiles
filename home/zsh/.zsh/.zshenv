typeset -U PATH path
path=(
  $path
  "$HOME/.local/bin"
  "$HOME/.cargo/bin"
)

export XDG_CONFIG_HOME=$HOME/.config
export XDG_CACHE_HOME=$HOME/.cache
export XDG_DATA_HOME=$HOME/.local/share

export XDG_DATA_DIRS=/usr/local/share:/usr/share
export XDG_CONFIG_DIRS=/etc/xdg

export EDITOR=nvim
export VISUAL=nvim

# Opt-out flags for tooling (npm/ads telemetry)
export DISABLE_OPENCOLLECTIVE=1
export ADBLOCK=1

# Read machine-local exports without executing the decrypted file.
() {
  emulate -L zsh
  unsetopt xtrace
  setopt extendedglob

  local id=$HOME/.config/age/key.txt file=$HOME/.zsh/.env.age
  local raw line key
  local -a fields pairs

  [[ -f $id && -f $file ]] || return 0
  raw=$(age -d -i "$id" "$file") || return 1

  for line in ${(f)raw}; do
    fields=( ${(Z:C:)line} )
    (( $#fields )) || continue

    # Accept one export per line. Do not overwrite special Zsh parameters.
    key=${fields[2]%%=*}
    if [[ $#fields != 2 || $fields[1] != export ||
          $fields[2] != [a-zA-Z_][a-zA-Z0-9_]#=* ||
          ( -n ${(tP)key} && ${(tP)key} != scalar-export ) ]]; then
      print -u2 'Invalid or reserved variable in .env.age'
      return 1
    fi

    pairs+=( "${(Q)fields[2]}" )
  done

  (( $#pairs )) || return 0
  typeset -gx -- "${pairs[@]}"
}

# Prevent OpenCode OTLP export. This also applies to other shell tools.
unset OTEL_EXPORTER_OTLP_ENDPOINT
