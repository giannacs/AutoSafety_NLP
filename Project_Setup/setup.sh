#!/usr/bin/env bash
# setup.sh — Bootstrap the AutoSafety NLP Python environment
# Usage: bash setup.sh
set -euo pipefail

PYTHON="${PYTHON:-python3}"
VENV_DIR=".venv"

echo "=========================================="
echo " AutoSafety NLP — Environment Setup"
echo "=========================================="

# ── 1. Verify Python ────────────────────────────────────────────────────────
echo ""
echo "[1/7] Checking Python version..."
"$PYTHON" --version
if ! "$PYTHON" -c "import sys; assert sys.version_info >= (3, 10)" 2>/dev/null; then
    echo "ERROR: Python 3.10 or higher is required."
    exit 1
fi

# ── 2. Create virtual environment ───────────────────────────────────────────
echo ""
echo "[2/7] Creating virtual environment in '${VENV_DIR}'..."
"$PYTHON" -m venv "$VENV_DIR"

# ── 3. Activate & upgrade pip ───────────────────────────────────────────────
echo ""
echo "[3/7] Activating environment and upgrading pip..."
# shellcheck source=/dev/null
source "${VENV_DIR}/bin/activate"
pip install --upgrade pip setuptools wheel

# ── 4. Install all dependencies ─────────────────────────────────────────────
echo ""
echo "[4/7] Installing dependencies from requirements.txt..."
pip install -r requirements.txt

# ── 5. Download spaCy English model ─────────────────────────────────────────
echo ""
echo "[5/7] Downloading spaCy English model (en_core_web_sm)..."
python -m spacy download en_core_web_sm

# ── 6. Download NLTK resources ───────────────────────────────────────────────
echo ""
echo "[6/7] Downloading NLTK data (vader_lexicon, punkt, stopwords)..."
python - <<'PYTHON_EOF'
import nltk
for resource in ("vader_lexicon", "punkt", "punkt_tab", "stopwords"):
    nltk.download(resource, quiet=True)
    print(f"  ✓ {resource}")
PYTHON_EOF

# ── 7. Register Jupyter kernel ───────────────────────────────────────────────
echo ""
echo "[7/7] Registering Jupyter kernel 'autosafety-nlp'..."
python -m ipykernel install --user \
    --name "autosafety-nlp" \
    --display-name "Python (AutoSafety NLP)"

echo ""
echo "=========================================="
echo " Setup complete!"
echo "=========================================="
echo ""
echo "Activate the environment:  source .venv/bin/activate"
echo "Launch Jupyter:            jupyter notebook"
echo ""
