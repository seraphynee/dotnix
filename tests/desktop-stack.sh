#!/usr/bin/env bash
set -euo pipefail

: "${MANGO_CONFIG_DIR:?set MANGO_CONFIG_DIR to the assembled Mango config directory}"
: "${MANGO_BIN:?set MANGO_BIN to the Mango executable}"
: "${NOCTALIA_BIN:?set NOCTALIA_BIN to the Noctalia executable}"
: "${NOCTALIA_CONFIG:?set NOCTALIA_CONFIG to the generated Noctalia config}"
: "${NOCTALIA_PLUGIN_SOURCE:?set NOCTALIA_PLUGIN_SOURCE to the pinned plugin directory}"
: "${MANGO_SESSION_ENABLED:?set MANGO_SESSION_ENABLED to true or false}"

mango_config_dir="${MANGO_CONFIG_DIR}"
if ! validation_output="$(cd "${mango_config_dir}" && "${MANGO_BIN}" -c config.conf -p 2>&1)"; then
  printf '%s\n' "${validation_output}" >&2
  exit 1
fi
if grep -q '\[ERROR\]' <<<"${validation_output}"; then
  printf '%s\n' "${validation_output}" >&2
  exit 1
fi

test -x "${NOCTALIA_BIN}"
command -v gpu-screen-recorder >/dev/null
command -v slurp >/dev/null
"${NOCTALIA_BIN}" plugins lint "${NOCTALIA_PLUGIN_SOURCE}/screen_recorder"
grep -Fqx 'enabled = ["noctalia/screen_recorder"]' "${NOCTALIA_CONFIG}"
grep -Fqx 'video_source = "region"' "${NOCTALIA_CONFIG}"
"${NOCTALIA_BIN}" --help | grep -q 'msg <command>'

if ! noctalia_validation_output="$("${NOCTALIA_BIN}" config validate "${NOCTALIA_CONFIG}" 2>&1)"; then
  printf '%s\n' "${noctalia_validation_output}" >&2
  exit 1
fi
if grep -q '^WARN ' <<<"${noctalia_validation_output}"; then
  printf '%s\n' "${noctalia_validation_output}" >&2
  exit 1
fi

grep -Fqx 'transparency_mode = "solid"' "${NOCTALIA_CONFIG}"

if grep -R -q 'noctalia-shell' "${mango_config_dir}"; then
  echo 'Mango config still invokes the removed Noctalia v4 executable' >&2
  exit 1
fi

grep -q '^exec_once=systemctl --user start mango-session.target$' "${mango_config_dir}/config.conf"
grep -q '^exec_once=noctalia$' "${mango_config_dir}/config.conf"
grep -Fqx 'layer_rule=no_shadow:1,no_blur:1,layer_name:^noctalia-panel$' "${mango_config_dir}/rules.conf"
grep -Fqx 'layer_rule=no_animation:1,no_shadow:1,no_blur:1,layer_name:^noctalia-panel-click-shield$' "${mango_config_dir}/rules.conf"

if [[ "${MANGO_SESSION_ENABLED}" != true ]]; then
  echo 'Mango Home Manager session integration is disabled' >&2
  exit 1
fi
