c() {
  emulate -LR zsh
  local old_pwd=$PWD
  if [[ $# -eq 0 || ( $# -eq 1 && "$1" == - ) ]]; then
    popd -q || return
    typeset -ga __c_forward
    __c_forward=("$old_pwd" "${__c_forward[@]}")
  elif [[ $# -eq 1 && "$1" == + ]]; then
    if (( ${#__c_forward[@]} == 0 )); then
      print -u2 'c: forward directory history is empty'
      return 1
    fi
    cd -- "$__c_forward[1]" || return
    dirstack=("$old_pwd" "${dirstack[@]}")
    shift __c_forward
  else
    if [[ ! "$*" =~ [@cyrillicKeys@] ]]; then
      z "$@" || return
    else
      local errors result
      errors=$(mktemp) || return
      if z "$@" 2>"$errors"; then
        cat "$errors" >&2
      else
        result=$?
        local -a translated
        translated=("${(@0)$(@cyrillicQuery@ "$@")}")
        translated[-1]=()
        if (( ${#translated[@]} == 0 )) || ! z "${translated[@]}" 2>/dev/null; then
          cat "$errors" >&2
          rm -f -- "$errors"
          return "$result"
        fi
      fi
      rm -f -- "$errors"
    fi
    dirstack=("$old_pwd" "${dirstack[@]}")
    typeset -ga __c_forward=()
  fi
  eza --classify=always --icons=always --all --group-directories-first
}
compdef -e 'words[1]=z; _normal' c
