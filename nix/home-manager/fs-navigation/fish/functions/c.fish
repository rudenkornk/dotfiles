set -l old_pwd $PWD
if test "$argv" = -
    or test "$argv" = ""
    popd; or return
    set -g -p __c_forward $old_pwd
else if test "$argv" = +
    if not set -q __c_forward[1]
        printf 'c: forward directory history is empty\n' >&2
        return 1
    end
    cd -- $__c_forward[1]; or return
    set -g -p dirstack $old_pwd
    set -e __c_forward[1]
else
    if not string match -rq '[@cyrillicKeys@]' -- $argv
        z $argv; or return
    else
        set -l errors (mktemp); or return
        if __c_z $errors $argv
            cat $errors >&2
        else
            set -l result $status
            set -l translated (@cyrillicQuery@ $argv | string split0)
            if not set -q translated[1]; or not __c_z /dev/null $translated
                cat $errors >&2
                rm -f -- $errors
                return $result
            end
        end
        rm -f -- $errors
    end
    set -g -p dirstack $old_pwd
    set -g __c_forward
end
l
