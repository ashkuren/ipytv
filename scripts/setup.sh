#!/usr/bin/env bash

my_dir=$(dirname "$(readlink -f "${0}")")
# shellcheck source=scripts/common.sh
source "${my_dir}/common.sh"

function is_virtualenv() {
    [[ -n "${VIRTUAL_ENV}" ]]
    return $?
}

function create_venv() {
    echo "creating virtual env in ${VIRTUALENV_DIR}..."
    if [[ -d "${VIRTUALENV_DIR}" ]]; then
        echo "directory ${VIRTUALENV_DIR} already existing, skipping virtual env creation."
        echo "activating existing virtual env... "
        # shellcheck source=.venv/bin/activate
        source "${PWD}/${VIRTUALENV_DIR}/bin/activate" || abort "Failure while activating the virtual environment"
        echo "done"
    else
        python -m venv "${VIRTUALENV_DIR}" || abort "Failure while creating the virtual environment"
        echo "virtual env successfully created."
    fi
    echo "Please activate this virtual env by running the following command in your shell:"
    echo "source ${PWD}/${VIRTUALENV_DIR}/bin/activate"
    echo "activating virtual env..."
    source "${VIRTUALENV_DIR}/bin/activate"
    echo "done"
}

function install_requirements() {
    echo "installing python dependencies from pyproject.toml using uv..."
    uv sync --extra test --extra deploy || abort "Failure while installing dependencies from pyproject.toml"
    echo "done"
}

pushd "${my_dir}/.." >/dev/null || abort
install_requirements
popd >/dev/null || abort

exit "$TRUE"
