#!/bin/bash
# Generate a commit-based changelog for a release body.
#
# Usage: generate-changelog.sh [FROM_TAG] TO_REF [REPO_SLUG] [LANG]
# LANG is "en" (default) or "vi".
#
# Commits brought in by "chore: sync upstream" merges are already excluded by
# --no-merges; the subject filter also drops non-merge sync/release commits.
set -euo pipefail

FROM_TAG="${1:-}"
TO_REF="${2:-HEAD}"
REPO="${3:-${GITHUB_REPOSITORY:-}}"
LANG_CODE="${4:-en}"

if [[ "${LANG_CODE}" == "vi" ]]; then
	HEADING="## Thay đổi"
	EMPTY="_Không có thay đổi nào người dùng thấy được._"
	COMPARE_LABEL="**Toàn bộ thay đổi**"
else
	HEADING="## Changes"
	EMPTY="_No user-visible changes._"
	COMPARE_LABEL="**Full Changelog**"
fi

if [[ -n "${FROM_TAG}" ]]; then
	RANGE="${FROM_TAG}..${TO_REF}"
	COMPARE="${FROM_TAG}...${TO_REF}"
else
	RANGE="${TO_REF}"
	COMPARE=""
fi

echo "${HEADING}"
echo

entries="$(git log --no-merges --format='%h%x09%s' "${RANGE}" | while IFS=$'\t' read -r sha subject; do
	case "${subject}" in
		"chore: sync upstream"* | "chore(release):"*) continue ;;
	esac
	if [[ -n "${REPO}" ]]; then
		printf -- '- %s ([`%s`](https://github.com/%s/commit/%s))\n' \
			"${subject}" "${sha}" "${REPO}" "${sha}"
	else
		printf -- '- %s (`%s`)\n' "${subject}" "${sha}"
	fi
done)"

if [[ -n "${entries}" ]]; then
	printf '%s\n' "${entries}"
else
	echo "${EMPTY}"
fi

if [[ -n "${COMPARE}" && -n "${REPO}" ]]; then
	echo
	echo "${COMPARE_LABEL}: https://github.com/${REPO}/compare/${COMPARE}"
fi
