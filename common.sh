#!/bin/bash

log() {
  echo >&2 "${0##*/}: $*"
}

debug() {
  if [[ -n "${DEBUG:-}" ]] ; then
    log "$@"
  fi
}

__KHU_TEMPDIRS=()

__cleanup_tempdirs() {
  local __d
  for __d in ${__KHU_TEMPDIRS[@]+"${__KHU_TEMPDIRS[@]}"}; do
    if [[ -n "$__d" && -d "$__d" ]]; then
      rm -rf -- "$__d"
    fi
  done
}

tempdir() {
  local -r __khu_var="${1:-}"
  local __khu_tmpd
  __khu_tmpd="$(mktemp -d)"
  debug "tempdir: ${__khu_tmpd}"
  if [[ -n "$__khu_var" ]]; then
    if [[ -z "${DEBUG:-}" ]]; then
      __KHU_TEMPDIRS+=("$__khu_tmpd")
      trap '__cleanup_tempdirs' EXIT
    fi
    printf -v "$__khu_var" '%s' "$__khu_tmpd"
  else
    echo "$__khu_tmpd"
  fi
}

run_with_debug() {
  debug "$@"
  "$@"
}

find_version() {
  local __found=0
  for arg in "$@"; do
    if [[ "$__found" = "1" ]] ; then
      debug "--version is ${arg}"
      echo "$arg"
      return
    fi
    if [[ "$arg" = "--version" ]] ; then
      __found=1
    fi
  done
  debug "--version not found"
}

build_schema() {
  pushd "$1" > /dev/null || return 1
  if [[ -f "values.yaml" && ! -f "values.schema.json" ]] ; then
    log "build values.schema.json by helm-schema"
    helm-schema --skip-auto-generation required,additionalProperties --skip-dependencies-schema-validation
  fi
  popd > /dev/null || return 1
}
