set -l errors $argv[1]
set -e argv[1]
if test (count $argv) -eq 1 -a -d "$argv[1]"
    or test (count $argv) -eq 2 -a "$argv[1]" = --
    z $argv 2>$errors
else
    set -l target (command zoxide query --exclude (builtin pwd -L) -- $argv 2>$errors)
    and z -- $target 2>>$errors
end
