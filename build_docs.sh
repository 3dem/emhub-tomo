#!/bin/bash
# Build the EMhub-Tomo documentation (Sphinx, HTML output in build/html).
#
# Usage: ./build_docs.sh [--clean] [--open] [extra sphinx-build options]
#   --clean   remove build/ first (full rebuild)
#   --open    open build/html/index.html when done
#
# Python environment: it loads the emstack conda environment through
# ../bashrc (emhub-py314, which has sphinx, furo and myst-parser). If that
# file is not there, it falls back to the local .venv of this repository.

set -e

DOCS_DIR="$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"
STACK_BASHRC="$DOCS_DIR/../bashrc"

CLEAN=0
OPEN=0
SPHINX_ARGS=()
for arg in "$@"; do
    case "$arg" in
        --clean) CLEAN=1 ;;
        --open) OPEN=1 ;;
        -h|--help) sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) SPHINX_ARGS+=("$arg") ;;
    esac
done

# Load the Python environment
if [ -f "$STACK_BASHRC" ]; then
    set +e
    . "$STACK_BASHRC"
    status=$?
    set -e
    [ $status -eq 0 ] || { echo "ERROR: could not activate the conda env from $STACK_BASHRC"; exit 1; }
elif [ -f "$DOCS_DIR/.venv/bin/activate" ]; then
    . "$DOCS_DIR/.venv/bin/activate"
    echo "Activated virtualenv $DOCS_DIR/.venv"
else
    echo "WARNING: no conda env or .venv found, using $(command -v python)"
fi

# Check the build dependencies (same as .github/workflows/deploy.yml)
if ! python -c "import sphinx, furo, myst_parser" 2>/dev/null; then
    echo "ERROR: missing build dependencies in $(command -v python)"
    echo "Install them with: pip install sphinx furo myst-parser"
    exit 1
fi

cd "$DOCS_DIR"

if [ $CLEAN -eq 1 ]; then
    echo "Removing build/"
    rm -rf build
fi

python -m sphinx -b html source build/html "${SPHINX_ARGS[@]}"

echo "Documentation built at: $DOCS_DIR/build/html/index.html"

if [ $OPEN -eq 1 ]; then
    open "$DOCS_DIR/build/html/index.html"
fi
