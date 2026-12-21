#!/bin/bash

# Clone the em* repositories and install them in the active conda environment
# or Python venv, using ONLY pre-built wheels for every dependency. pip never
# builds a dependency from source: if a package has no compatible wheel, the
# newest older release that has one is used, and if there is none at all the
# installation fails before touching the environment.
#
# Optional environment variables:
#
#   TARGET_PLATFORM  pip platform tag the environment must run on. Defaults to
#                    the current machine. When the environment is shared by
#                    machines with different OS versions, set it to the oldest
#                    one, e.g. for a cluster with RHEL8 (glibc 2.28) and RHEL9
#                    (glibc 2.34) nodes:
#                        TARGET_PLATFORM=manylinux_2_28_x86_64 ./install.sh
#
#   PIN_MODE         How '==' pins in the repos' requirements.txt are used:
#                      latest  ignore them, newest compatible wheel (default)
#                      cap     never newer than the pin, older if needed
#                      exact   use them as they are, fail if there is no wheel
#
#   LOCK_FILE        Requirements file with exact versions (e.g. the
#                    'requirements-lock.txt' written by a previous run) to
#                    reproduce an installation. Overrides PIN_MODE.
#
#   BRANCH           Git branch to clone for all repos (default: devel);
#                    the repos without it use devel.
#
#   EMTOOLS_BRANCH   Git branch for a single repo, overriding BRANCH. The
#   EMHUB_BRANCH     branch must exist, otherwise the installation fails
#   EMWRAP_BRANCH    before anything is installed, e.g.:
#                        EMHUB_BRANCH=jm_dashboard ./install.sh
#
#   REDIS_SERVER     Install the Redis server ('redis-server' from conda-forge)
#                    in the conda environment: 1 (default) or 0 to skip it.
#                    There are no usable pip wheels of the server, so with a
#                    venv it must be installed separately (e.g. dnf, apt, brew).

set -e

RED='\033[91m'
GREEN='\033[92m'
BOLD='\033[1m'
NORMAL='\033[0m'

SOURCE="source"
REPOS="emtools emhub emwrap"
BRANCH="${BRANCH:-devel}"
PIN_MODE="${PIN_MODE:-latest}"
REDIS_SERVER="${REDIS_SERVER:-1}"
MIN_PY="3.10"
CURRENT_STEP=""
PATCHED_REPOS=""

error_handler() {
  restore_version_files
  echo -e "\n${RED}${BOLD}======================================${NORMAL}"
  echo -e "${RED}${BOLD}ERROR:${NORMAL} Installation failed during: ${GREEN}${CURRENT_STEP}${NORMAL}"
  echo -e "${RED}Script terminated at line $1${NORMAL}"
  echo -e "${RED}${BOLD}======================================${NORMAL}"
  exit 1
}
trap 'error_handler ${LINENO}' ERR

run_cmd() {
  echo -e "- ${BOLD} $@ ${NORMAL}"
  "$@"
}

step() {
  CURRENT_STEP="$1"
  echo -e ">>> ${CURRENT_STEP}..."
}

# ============================================================================
# Python environment
# ============================================================================

detect_python_env() {
  step "Detecting Python environment"
  ENV_TYPE=""
  if command -v conda &> /dev/null && [ -n "$CONDA_DEFAULT_ENV" ]; then
    ENV_TYPE="conda"
    CONDA_BASE=$(conda info --base)
    CONDA_ENV="$CONDA_DEFAULT_ENV"
    echo -e "    Conda environment: ${GREEN}${CONDA_ENV}${NORMAL} (${CONDA_PREFIX})"
  elif [ -n "$VIRTUAL_ENV" ]; then
    ENV_TYPE="venv"
    VENV_PATH="$VIRTUAL_ENV"
    echo -e "    Python venv: ${GREEN}${VENV_PATH}${NORMAL}"
  else
    echo -e "    ${RED}No active conda environment or Python venv${NORMAL}"
    return 1
  fi

  PYTHON=$(command -v python || command -v python3)
  PY_VERSION=$("$PYTHON" -c 'import sys; print("%d.%d" % sys.version_info[:2])')
  if ! "$PYTHON" -c "import sys; sys.exit(sys.version_info[:2] < tuple(map(int, '${MIN_PY}'.split('.'))))"; then
    echo -e "    ${RED}Python ${MIN_PY}+ is required, found ${PY_VERSION}${NORMAL}"
    return 1
  fi
  echo -e "    Python: ${GREEN}${PY_VERSION}${NORMAL} ($PYTHON)"
  echo -e "    pip: ${GREEN}$("$PYTHON" -m pip --version)${NORMAL}"
}

# glibc version of this machine (empty on non-Linux systems)
host_glibc() {
  "$PYTHON" -c "import platform; l, v = platform.libc_ver(); print(v if l == 'glibc' else '')"
}

# Set PLATFORM_ARGS (extra 'pip download' arguments) and TARGET_GLIBC (the
# glibc version the environment must run with, empty if not on Linux).
setup_platform() {
  step "Setting up target platform"
  PLATFORM_ARGS=()
  local HOST_GLIBC
  HOST_GLIBC=$(host_glibc)
  TARGET_GLIBC="$HOST_GLIBC"

  if [ -z "$TARGET_PLATFORM" ]; then
    echo -e "    Target: ${GREEN}this machine${NORMAL} ($(uname -s) $(uname -m)${HOST_GLIBC:+, glibc $HOST_GLIBC})"
    return 0
  fi

  if [[ "$TARGET_PLATFORM" =~ ^manylinux_([0-9]+)_([0-9]+)_ ]]; then
    TARGET_GLIBC="${BASH_REMATCH[1]}.${BASH_REMATCH[2]}"
    if [ -z "$HOST_GLIBC" ]; then
      echo -e "    ${RED}Target ${TARGET_PLATFORM} can only be installed from a Linux machine${NORMAL}"
      return 1
    fi
    # The wheels must also be installable here, so the target can not
    # require a newer glibc than this machine has
    if ! "$PYTHON" -c "import sys; v = lambda s: tuple(map(int, s.split('.'))); sys.exit(v('$TARGET_GLIBC') > v('$HOST_GLIBC'))"; then
      echo -e "    ${RED}Target glibc ${TARGET_GLIBC} is newer than this machine's (${HOST_GLIBC})${NORMAL}"
      return 1
    fi
  fi

  # pip only accepts wheels whose tag matches one of the given platforms
  # exactly, so a manylinux target also lists every older glibc (and the
  # legacy manylinux1/2010/2014 aliases) that its wheels may be tagged with
  local PLATFORMS
  PLATFORMS=$("$PYTHON" - "$TARGET_PLATFORM" << 'EOF'
import re
import sys

platform = sys.argv[1]
m = re.match(r'manylinux_(\d+)_(\d+)_(\w+)$', platform)
if not m:
    print(platform)
    sys.exit(0)
major, minor, arch = int(m.group(1)), int(m.group(2)), m.group(3)
legacy = {17: 'manylinux2014', 12: 'manylinux2010', 5: 'manylinux1'}
tags = []
for v in range(minor, -1, -1):
    tags.append(f'manylinux_{major}_{v}_{arch}')
    if v in legacy:
        tags.append(f'{legacy[v]}_{arch}')
print(' '.join(tags))
EOF
)
  local P
  for P in $PLATFORMS; do
    PLATFORM_ARGS+=(--platform "$P")
  done
  PLATFORM_ARGS+=(--python-version "$PY_VERSION" --implementation cp)
  echo -e "    Target: ${GREEN}${TARGET_PLATFORM}${NORMAL}${TARGET_GLIBC:+ (glibc <= $TARGET_GLIBC)}"
}

# ============================================================================
# Sources
# ============================================================================

# setuptools refuses to build a package whose __version__ is not PEP 440
# compliant (e.g. '2.0.0-rc261027b'), so it is temporarily rewritten to its
# longest valid prefix (e.g. '2.0.0rc261027') and restored after installing.
# Prints "OLD -> NEW" if the file was rewritten. Kept out of a $(...) because
# bash 3.2 can not parse the quotes of this here-document inside one.
rewrite_version() {
  "$PYTHON" - "$1" << 'EOF'
import re
import sys
from pip._vendor.packaging.version import Version, InvalidVersion

path = sys.argv[1]
with open(path) as f:
    text = f.read()
m = re.search(r'''^__version__\s*=\s*['"]([^'"]+)['"]''', text, re.M)
if not m:
    sys.exit(0)
version = m.group(1)
try:
    Version(version)
    sys.exit(0)
except InvalidVersion:
    pass
for i in range(len(version), 0, -1):
    try:
        fixed = str(Version(version[:i]))
        break
    except InvalidVersion:
        continue
else:
    sys.exit(f"Can not derive a valid version from '{version}'")
with open(path, 'w') as f:
    f.write(text[:m.start(1)] + fixed + text[m.end(1):])
print(f"{version} -> {fixed}")
EOF
}

fix_version_file() {
  local REPO="$1"
  local INIT_FILE="${SOURCE}/${REPO}/${REPO}/__init__.py"
  [ -f "$INIT_FILE" ] || return 0

  local RESULT
  RESULT=$(rewrite_version "$INIT_FILE")
  if [ -n "$RESULT" ]; then
    PATCHED_REPOS="$PATCHED_REPOS $REPO"
    echo -e "    Invalid version in ${INIT_FILE}, installing as: ${GREEN}${RESULT}${NORMAL}"
  fi
}

restore_version_files() {
  local REPO
  for REPO in $PATCHED_REPOS; do
    (cd "${SOURCE}/${REPO}" && git checkout -- "${REPO}/__init__.py")
  done
  PATCHED_REPOS=""
}

repo_url() {
  echo "https://github.com/3dem/${1}.git"
}

branch_exists() {
  git ls-remote --exit-code --heads "$(repo_url "$1")" "$2" > /dev/null 2>&1
}

# Set REPO_BRANCHES (one "repo:branch" per repo) before anything is installed.
# A per-repo variable (e.g. EMHUB_BRANCH) must name an existing branch. With
# BRANCH, a feature branch may exist only in some repos: devel for the others.
resolve_branches() {
  step "Resolving branches"
  REPO_BRANCHES=""
  local REPO VAR REPO_BRANCH MISSING=""
  for REPO in $REPOS; do
    VAR="$(echo "$REPO" | tr '[:lower:]' '[:upper:]')_BRANCH"
    REPO_BRANCH="${!VAR}"
    if [ -n "$REPO_BRANCH" ]; then
      if ! branch_exists "$REPO" "$REPO_BRANCH"; then
        echo -e "    ${RED}No '${REPO_BRANCH}' branch in ${REPO} (${VAR})${NORMAL}"
        MISSING="$MISSING $REPO"
        continue
      fi
    else
      REPO_BRANCH="$BRANCH"
      if [ "$BRANCH" != "devel" ] && ! branch_exists "$REPO" "$BRANCH"; then
        echo "    No '${BRANCH}' branch in ${REPO}, using devel"
        REPO_BRANCH="devel"
      fi
    fi
    echo -e "    ${REPO}: ${GREEN}${REPO_BRANCH}${NORMAL}"
    REPO_BRANCHES="$REPO_BRANCHES ${REPO}:${REPO_BRANCH}"
  done
  [ -z "$MISSING" ]
}

clone_repos() {
  run_cmd mkdir "$SOURCE"
  local ENTRY REPO REPO_BRANCH
  for ENTRY in $REPO_BRANCHES; do
    REPO="${ENTRY%%:*}"
    REPO_BRANCH="${ENTRY#*:}"
    step "Cloning ${REPO} (${REPO_BRANCH})"
    run_cmd git clone --branch "$REPO_BRANCH" "$(repo_url "$REPO")" "${SOURCE}/${REPO}"
  done
}

# ============================================================================
# Dependencies
# ============================================================================

# Merge the requirements.txt of all repos into a single file, dropping the
# repos themselves (installed from source) and applying PIN_MODE to '=='
# pins. Resolving everything at once gives a single consistent set of
# versions instead of one per repo.
merge_requirements() {
  local OUT_FILE="$1"
  shift
  "$PYTHON" - "$PIN_MODE" "$OUT_FILE" "$REPOS" "$@" << 'EOF'
import sys
from pip._vendor.packaging.requirements import Requirement
from pip._vendor.packaging.specifiers import Specifier, SpecifierSet
from pip._vendor.packaging.utils import canonicalize_name

pin_mode, out_file, repos, *req_files = sys.argv[1:]
if pin_mode not in ('latest', 'cap', 'exact'):
    sys.exit(f"Invalid PIN_MODE '{pin_mode}', use: latest, cap or exact")
local = {canonicalize_name(r) for r in repos.split()}

lines = []
for req_file in req_files:
    with open(req_file) as f:
        for line in f:
            line = line.split('#', 1)[0].strip()
            if not line:
                continue
            req = Requirement(line)
            if canonicalize_name(req.name) in local:
                continue
            if pin_mode != 'exact':
                specs = []
                for s in req.specifier:
                    if s.operator in ('==', '==='):
                        if pin_mode == 'cap':
                            specs.append(Specifier(f'<={s.version}'))
                    else:
                        specs.append(s)
                req.specifier = SpecifierSet(','.join(str(s) for s in specs))
            if str(req) not in lines:
                lines.append(str(req))

with open(out_file, 'w') as f:
    f.write(f"# Generated by install.sh (PIN_MODE={pin_mode})\n")
    f.write('\n'.join(lines) + '\n')
EOF
}

# Download wheels for every dependency into WHEELHOUSE and install them from
# there. '--only-binary=:all:' makes the resolver skip any release without a
# compatible wheel, so it naturally ends up with the newest versions that
# have one. Installing with '--no-index' from the wheelhouse guarantees that
# exactly those wheels are used, even if this machine could run newer ones.
install_dependencies() {
  local REQ_FILE="${SOURCE}/requirements-all.txt"
  local WHEELHOUSE="${SOURCE}/wheelhouse"

  if [ -n "$LOCK_FILE" ]; then
    step "Using locked requirements from ${LOCK_FILE}"
    run_cmd cp "$LOCK_FILE" "$REQ_FILE"
  else
    step "Merging requirements (PIN_MODE=${PIN_MODE})"
    local REQ_FILES=()
    local REPO
    for REPO in $REPOS; do
      [ -f "${SOURCE}/${REPO}/requirements.txt" ] && REQ_FILES+=("${SOURCE}/${REPO}/requirements.txt")
    done
    merge_requirements "$REQ_FILE" "${REQ_FILES[@]}"
  fi
  # Needed to install the em* repos in editable mode without build isolation
  echo "setuptools>=77" >> "$REQ_FILE"
  # Redis client (redis-py), used by EMhub workers and the emwrap Redis
  # project lock. Added here so it is also installed from older lock files.
  echo "redis" >> "$REQ_FILE"

  step "Downloading wheels"
  rm -rf "$WHEELHOUSE"
  run_cmd "$PYTHON" -m pip download --only-binary=:all: "${PLATFORM_ARGS[@]}" \
      --dest "$WHEELHOUSE" -r "$REQ_FILE"

  step "Installing dependencies from ${WHEELHOUSE}"
  run_cmd "$PYTHON" -m pip install --only-binary=:all: --no-index --find-links "$WHEELHOUSE" -r "$REQ_FILE"
}

# The Redis server has no usable pip wheels, so it comes from conda-forge
# (glibc >= 2.17, fine for RHEL8). Installed before the pip packages, as conda
# recommends. With a target glibc, conda solves as if the machine had it.
install_redis_server() {
  [ "$REDIS_SERVER" = "1" ] || return 0
  step "Installing Redis server"
  if [ "$ENV_TYPE" != "conda" ]; then
    echo -e "    ${RED}Not a conda environment, install redis-server separately (e.g. dnf, apt or brew)${NORMAL}"
    return 0
  fi
  local ENV_ARGS=()
  if [ -n "$TARGET_GLIBC" ]; then
    ENV_ARGS=(env "CONDA_OVERRIDE_GLIBC=${TARGET_GLIBC}")
  fi
  run_cmd "${ENV_ARGS[@]}" "${CONDA_EXE:-conda}" install -y -p "$CONDA_PREFIX" -c conda-forge redis-server
  echo -e "    ${GREEN}$("${CONDA_PREFIX}/bin/redis-server" --version)${NORMAL}"
}

# The em* repos are pure Python. Installing them without dependencies and
# without build isolation only runs the already installed setuptools, so
# pip does not download or build anything else.
install_repos() {
  local REPO
  for REPO in $REPOS; do
    step "Installing ${REPO} from source"
    fix_version_file "$REPO"
    run_cmd "$PYTHON" -m pip install --no-deps --no-index --no-build-isolation -e "${SOURCE}/${REPO}"
  done
  restore_version_files
}

# ============================================================================
# Verification
# ============================================================================

# Run 'pip check'. Unless PIN_MODE=exact, the em* packages' own '==' pins
# are expected to differ from what was installed and are only reported.
check_consistency() {
  step "Checking installed packages are consistent"
  local OUT
  OUT=$("$PYTHON" -m pip check 2>&1) && { echo -e "    ${GREEN}OK${NORMAL}"; return 0; }
  if [ "$PIN_MODE" = "exact" ] && [ -z "$LOCK_FILE" ]; then
    echo "$OUT"
    return 1
  fi
  local PATTERN="^($(echo $REPOS | tr ' ' '|')) "
  local IGNORED OTHERS
  IGNORED=$(echo "$OUT" | grep -E "$PATTERN" || true)
  OTHERS=$(echo "$OUT" | grep -v -E "$PATTERN" || true)
  [ -n "$IGNORED" ] && echo -e "    Versions differing from the em* pins:\n$(echo "$IGNORED" | sed 's/^/      /')"
  if [ -n "$OTHERS" ]; then
    echo "$OTHERS"
    return 1
  fi
}

# Fail if any compiled library in the environment requires a newer glibc
# than the target, e.g. a dependency installed by hand from a newer machine.
check_glibc() {
  [ -n "$TARGET_GLIBC" ] || return 0
  step "Checking glibc requirements (<= ${TARGET_GLIBC})"
  if ! command -v objdump &> /dev/null; then
    echo -e "    ${RED}objdump not found, skipping check${NORMAL}"
    return 0
  fi
  local PREFIX
  PREFIX=$("$PYTHON" -c 'import sys; print(sys.prefix)')
  "$PYTHON" - "$PREFIX" "$TARGET_GLIBC" << 'EOF'
import os
import re
import subprocess
import sys

prefix, target = sys.argv[1], tuple(map(int, sys.argv[2].split('.')))
bad = []
for root, dirs, files in os.walk(prefix):
    for name in files:
        if not re.search(r'\.so(\.|$)', name):
            continue
        path = os.path.join(root, name)
        if os.path.islink(path):
            continue
        out = subprocess.run(['objdump', '-T', path], capture_output=True,
                             text=True).stdout
        versions = {tuple(map(int, v.split('.')))
                    for v in re.findall(r'GLIBC_(\d+(?:\.\d+)+)', out)}
        if versions and max(versions) > target:
            bad.append((max(versions), os.path.relpath(path, prefix)))
for v, path in sorted(bad):
    print(f"    glibc {'.'.join(map(str, v))} required by {path}")
sys.exit(1 if bad else 0)
EOF
  echo -e "    ${GREEN}OK${NORMAL}"
}

# ============================================================================
# Generated scripts
# ============================================================================

generate_activate_script() {
  step "Generating activation script: bashrc"
  local SOURCE_FILE="bashrc"

  if [ "$ENV_TYPE" = "conda" ]; then
    cat > "$SOURCE_FILE" << EOF
#!/bin/bash
# Auto-generated source file for the '${CONDA_ENV}' conda environment
# Generated on: $(date)
# Usage: source ${SOURCE_FILE}

CONDA_BASE="${CONDA_BASE}"
ENV_NAME="${CONDA_ENV}"

if [ -f "\$CONDA_BASE/etc/profile.d/conda.sh" ]; then
    . "\$CONDA_BASE/etc/profile.d/conda.sh"
else
    export PATH="\$CONDA_BASE/bin:\$PATH"
fi
conda activate "\$ENV_NAME"

export EMSTACK_HOME="$(pwd)/${SOURCE}"

if [ "\$CONDA_DEFAULT_ENV" = "\$ENV_NAME" ]; then
    echo "Activated conda \$CONDA_BASE (environment = \$ENV_NAME)"
    echo "EMSTACK_HOME=\$EMSTACK_HOME"
else
    echo "Warning: Failed to activate \$ENV_NAME"
    return 1
fi
EOF
  else
    cat > "$SOURCE_FILE" << EOF
#!/bin/bash
# Auto-generated source file for the Python venv at ${VENV_PATH}
# Generated on: $(date)
# Usage: source ${SOURCE_FILE}

VENV_PATH="${VENV_PATH}"

if [ -f "\$VENV_PATH/bin/activate" ]; then
    . "\$VENV_PATH/bin/activate"
else
    echo "Warning: Could not find activate script at \$VENV_PATH/bin/activate"
    return 1
fi

export EMSTACK_HOME="$(pwd)/${SOURCE}"

if [ "\$VIRTUAL_ENV" = "\$VENV_PATH" ]; then
    echo "Activated venv \$VENV_PATH"
    echo "EMSTACK_HOME=\$EMSTACK_HOME"
else
    echo "Warning: Failed to activate venv at \$VENV_PATH"
    return 1
fi
EOF
  fi
  chmod +x "$SOURCE_FILE"
}

generate_emh_script() {
  step "Generating emh script"
  cat > emh << 'EOF'
#!/bin/bash

# Auto-generated entry-point script for the 'emh' command.
set -e

DIR="$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"

# '--update' writes 'emwrap.bashrc' and the 'scripts' folder here, next to
# this script, regardless of the directory the command is run from.
export EMH_HOME="${DIR}"

# 'emwrap.bashrc' sources 'bashrc' and also exports EMWRAP_CONFIG. It does
# not exist yet the first time, before './emh --update' creates it.
if [ -f "${DIR}/emwrap.bashrc" ]; then
  . "${DIR}/emwrap.bashrc"
else
  . "${DIR}/bashrc"
fi

python -m emwrap.tomo "$@"
EOF
  chmod 755 emh
}

# ============================================================================
# Main
# ============================================================================

detect_python_env
setup_platform

if [ -d "$SOURCE" ]; then
  echo -e "${RED}Installation folder ${SOURCE} exists, delete it and run the installer again.${NORMAL}"
  exit 1
fi

resolve_branches
clone_repos
install_redis_server
install_dependencies
install_repos

check_consistency
check_glibc

step "Writing ${SOURCE}/requirements-lock.txt"
"$PYTHON" -m pip list --format=freeze --exclude-editable > "${SOURCE}/requirements-lock.txt"
rm -rf "${SOURCE}/wheelhouse"

generate_activate_script
generate_emh_script

step "Setting up configuration files and scripts folder"
run_cmd ./emh --update

echo -e "\n${GREEN}${BOLD}Installation complete!${NORMAL}"
echo -e "    Activate the environment with: ${BOLD}source bashrc${NORMAL}"
echo -e "    Reproduce it elsewhere with:   ${BOLD}LOCK_FILE=${SOURCE}/requirements-lock.txt ./install.sh${NORMAL}"

# To create the conda environment so that conda's own packages (python,
# openssl...) also stay compatible with older machines, e.g. RHEL8:
#   CONDA_OVERRIDE_GLIBC=2.28 conda create -n emhub -c conda-forge python=3.14
# and then install with the matching target platform:
#   TARGET_PLATFORM=manylinux_2_28_x86_64 ./install.sh
#
# To create a Python venv instead:
#   python3 -m venv ./venv && source ./venv/bin/activate
