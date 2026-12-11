#!/usr/bin/env zsh
set -euo pipefail

cd "${0:A:h}"
script=../executable_git-www

assert_eq() {
  local got="$1" want="$2" label="$3"
  if [[ "$got" != "$want" ]]; then
    print -u2 "FAIL $label"
    print -u2 "  want: $want"
    print -u2 "  got:  $got"
    return 1
  fi
}

git() {
  case "$1" in
    remote)
      [[ "$2" == get-url && "$3" == origin ]] && print -r -- 'git@github.com:blehrer/dotfiles.git' && return 0
      [[ "$2" == get-url && "$3" == gitlab ]] && print -r -- 'git@gitlab.com:group/sub/repo.git' && return 0
      ;;
    symbolic-ref)
      if [[ "$2" == -q && "$3" == --short && "$4" == HEAD ]]; then
        print -r -- feature/www
        return 0
      fi
      if [[ "$2" == -q && "$3" == --short && "$4" == refs/remotes/origin/HEAD ]]; then
        print -r -- origin/main
        return 0
      fi
      ;;
    rev-parse)
      [[ "$2" == HEAD ]] && print -r -- deadbeefdeadbeefdeadbeefdeadbeefdeadbeef && return 0
      ;;
  esac
  return 1
}

export WWW_GIT_WWW_LIB_ONLY=1
export WWW_GIT=git
. "$script"

read -r host path < <(www_parse_remote_url 'git@github.com:blehrer/dotfiles.git')
assert_eq "$host" 'github.com' 'scp host'
assert_eq "$path" 'blehrer/dotfiles' 'scp path'

read -r host path < <(www_parse_remote_url 'https://x-access-token:secret@github.com/blehrer/dotfiles.git')
assert_eq "$host" 'github.com' 'https host with creds'
assert_eq "$path" 'blehrer/dotfiles' 'https path'

assert_eq "$(www_forge_kind github.com)" 'github' 'forge github.com'
assert_eq "$(www_forge_kind gitlab.disney.com)" 'gitlab' 'forge gitlab'

read -r base forge host < <(www_web_base origin)
assert_eq "$base" 'https://github.com/blehrer/dotfiles' 'web base'
assert_eq "$forge" 'github' 'web forge'
assert_eq "$host" 'github.com' 'web host'

assert_eq "$(www_build_url 'https://github.com/o/r' github tree main '')" \
  'https://github.com/o/r/tree/main' 'github tree'
assert_eq "$(www_build_url 'https://github.com/o/r' github blob main 'README.md')" \
  'https://github.com/o/r/blob/main/README.md' 'github blob'
assert_eq "$(www_build_url 'https://github.com/o/r' github commit deadbeef '')" \
  'https://github.com/o/r/commit/deadbeef' 'github commit'
assert_eq "$(www_build_url 'https://gitlab.com/g/r' gitlab blob main 'a/b.c')" \
  'https://gitlab.com/g/r/-/blob/main/a/b.c' 'gitlab blob'

assert_eq "$(www_default_ref origin 0)" 'feature/www' 'default ref on branch'

git() {
  case "$1" in
    symbolic-ref)
      if [[ "$2" == -q && "$3" == --short && "$4" == HEAD ]]; then
        return 1
      fi
      if [[ "$2" == -q && "$3" == --short && "$4" == refs/remotes/origin/HEAD ]]; then
        print -r -- origin/main
        return 0
      fi
      ;;
    rev-parse)
      [[ "$2" == HEAD ]] && print -r -- deadbeefdeadbeefdeadbeefdeadbeefdeadbeef && return 0
      ;;
  esac
  return 1
}
assert_eq "$(www_default_ref origin 0)" 'main' 'default ref detached uses origin/HEAD'

git() {
  case "$1" in
    symbolic-ref)
      return 1
      ;;
    rev-parse)
      [[ "$2" == HEAD ]] && print -r -- deadbeefdeadbeefdeadbeefdeadbeefdeadbeef && return 0
      ;;
  esac
  return 1
}
assert_eq "$(www_default_ref origin 1)" 'deadbeefdeadbeefdeadbeefdeadbeefdeadbeef' 'default ref --at-head'

print -r 'OK git-www_url tests'