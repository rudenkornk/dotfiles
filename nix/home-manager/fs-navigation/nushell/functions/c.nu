use std/dirs

def --env __c_add [args: list<string>, errors?: string] {
  let target = if ($args | length) == 1 and ($args.0 | path type) == dir {
    $args.0
  } else if $errors == null {
    ^zoxide query -- ...$args | str trim
  } else {
    ^zoxide query -- ...$args e> $errors | str trim
  }
  let old_list = $env.DIRS_LIST
  let old_position = $env.DIRS_POSITION
  try {
    dirs add $target
  } catch {|err|
    $env.DIRS_LIST = $old_list
    $env.DIRS_POSITION = $old_position
    error make $err
  }
}

def --env --wrapped c [...args: string] {
  if ($args | is-empty) or $args == ['-'] {
    let old_pwd = $env.PWD
    dirs drop
    $env.__C_FORWARD = (($env.__C_FORWARD? | default []) | append $old_pwd)
  } else if $args == ['+'] {
    let forward = $env.__C_FORWARD? | default []
    if ($forward | is-empty) {
      error make {msg: 'c: forward directory history is empty'}
    }
    let old_list = $env.DIRS_LIST
    let old_position = $env.DIRS_POSITION
    try {
      dirs add ($forward | last)
    } catch {|err|
      $env.DIRS_LIST = $old_list
      $env.DIRS_POSITION = $old_position
      error make $err
    }
    $env.__C_FORWARD = ($forward | drop)
  } else {
    if not ($args | any {|arg| $arg =~ '[@cyrillicKeys@]'}) {
      __c_add $args
    } else {
      let errors = (^mktemp | str trim)
      try {
        try {
          __c_add $args $errors
          print -e -n (open --raw $errors)
        } catch {|err|
          let translated = (^@cyrillicQuery@ ...$args | split row (char nul) | drop)
          let succeeded = if ($translated | is-empty) {
            false
          } else {
            try {
              __c_add $translated /dev/null
              true
            } catch { false }
          }
          if not $succeeded {
            print -e -n (open --raw $errors)
            error make $err
          }
        }
      } finally {
        rm -f $errors
      }
    }
    $env.__C_FORWARD = []
  }
  eza --classify=always --icons --all --group-directories-first
}
