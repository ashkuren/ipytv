#!/usr/bin/env bash

my_dir=$(dirname "$(readlink -f "${0}")")
# shellcheck source=scripts/common.sh
source "${my_dir}/common.sh"

function cleanup() {
    local egg_info_dirs=''
    egg_info_dirs=$(
        find . -type d \
        \( -path "./${VIRTUALENV_DIR}" -o -path "./${MYPY_CACHE_DIR}" -o -path ./.git -o -path ./.idea \) \
        -prune -false -o -name '*.egg-info'
    )
    local dirs_to_cleanup="${DIST_DIR:?} ${MYPY_CACHE_DIR:?} ${egg_info_dirs}"
    for dir in ${dirs_to_cleanup}; do
        [[ -d "${dir}" ]] && rm -rf "${dir}"
    done
}

function installation_test() {
    # shellcheck disable=SC2155
    local TEMP_DIR=$(mktemp -dt)
    [[ -z "$TEMP_DIR" ]] && abort "Failure while creating a temporary directory (${TEMP_DIR})"
    # Use uv to create a venv and install the package
    uv venv "${TEMP_DIR}/.testvenv" || abort "Failure while creating virtual environment (.testvenv)"
    source "${TEMP_DIR}/.testvenv/bin/activate" || abort "Failure while activating the test virtual environment"
    uv pip install "${DIST_DIR}/${PACKAGE_PREFIX}-${PACKAGE_VERSION}.tar.gz[deploy]" || abort "Failure while installing the package"
    # shellcheck disable=SC2155
    local SHOW_OUTPUT=$(uv pip show "${APP_NAME}")
    echo "$SHOW_OUTPUT" | grep -q "Version: ${PACKAGE_VERSION}" || abort "Package is not installed"
    deactivate
    rm -rf "${TEMP_DIR}"
}

function get_package_version() {
    # Read version from pyproject.toml
    grep -E '^version = ' pyproject.toml | sed 's/version = "\(.*\)"/\1/'
}

REPO_DIR=$(realpath "${my_dir}/..")
# Always use version from pyproject.toml
export PACKAGE_VERSION=$(get_package_version)
pushd "${REPO_DIR}" >/dev/null || abort
cleanup
uv build --sdist || abort "Failure while building the package"
uv run twine check "${DIST_DIR}/*" || abort "twine reported an error"
installation_test
popd >/dev/null || abort

exit "$TRUE"
