#!/bin/bash

# Kernel options needed by dae (https://github.com/daeuniverse/dae#linux-kernel-requirements)
# plus the options used by FriendlyWrt. Options that Kconfig auto-selects
# (CONFIG_BPF, CONFIG_NET_INGRESS, CONFIG_NET_EGRESS, CONFIG_BPF_EVENTS,
# CONFIG_DEBUG_INFO) are enabled through these options.
CONFIGS=(
  "CONFIG_BPF_SYSCALL=y"
  "CONFIG_BPF_JIT=y"
  "CONFIG_CGROUPS=y"
  "CONFIG_KPROBES=y"
  "CONFIG_KPROBE_EVENTS=y"
  "CONFIG_BPF_STREAM_PARSER=y"
  "CONFIG_PERF_EVENTS=y"
  "CONFIG_DEBUG_INFO_BTF=y"
  "CONFIG_NET_SCH_INGRESS=m"
  "CONFIG_NET_CLS_BPF=m"
  "CONFIG_NET_CLS_ACT=y"
  "CONFIG_NET_ACT_CT=m"
  "CONFIG_NET_ACT_CTINFO=m"
)

# dae requires CONFIG_DEBUG_INFO_REDUCED to be disabled.
UNSET_CONFIGS=(
  "CONFIG_DEBUG_INFO_REDUCED"
)

source .current_config.mk
KCFG=kernel/arch/arm64/configs/$(awk '{print $1}' <<< "$TARGET_KERNEL_CONFIG")

for CFG in "${CONFIGS[@]}"; do
  KEY=${CFG%%=*}
  if grep -qE "^# ${KEY} is not set$" "${KCFG}"; then
    sed -i "s@^# ${KEY} is not set\$@${CFG}@" "${KCFG}"
  elif grep -qE "^(# )?${KEY}=" "${KCFG}"; then
    sed -i "s@^\(# \)\?${KEY}=.*@${CFG}@" "${KCFG}"
  else
    echo "${CFG}" >> "${KCFG}"
  fi
done

for KEY in "${UNSET_CONFIGS[@]}"; do
  if grep -qE "^# ${KEY} is not set$" "${KCFG}"; then
    continue
  elif grep -qE "^#?${KEY}=" "${KCFG}"; then
    sed -i "s@^#\?${KEY}=.*@# ${KEY} is not set@" "${KCFG}"
  else
    echo "# ${KEY} is not set" >> "${KCFG}"
  fi
done
