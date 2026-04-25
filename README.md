# AutoSafety NLP — Early Recall Signal Detection

Detect emerging vehicle safety defects from NHTSA consumer complaints using NLP prior to recall issuance

## Motivation

Official recalls are reactive. There is often a gap of months or years between when consumers start describing a problem in their own words and when NHTSA formalises a recall. Consumer complaint text is a real-time signal. This project applies an NLP pipeline to that signal to surface anomalous patterns early.

## Data Sources

| Source | Content | Access |
|---|---|---|
| [NHTSA Complaints API](https://api.nhtsa.gov/complaints/complaintsByVehicle) | Free-text consumer complaints, timestamped, tagged with make/model/year | REST API |
| [NHTSA Recalls API](https://api.nhtsa.gov/recalls/recallsByVehicle) | Structured recall records (ground truth for validation) | REST API |

## Pipeline

```
Raw complaints
    │
    ▼
01_Data_Ingestion      → data/raw/
    │
    ▼
02_Preprocessing       → data/processed/complaints_clean.parquet
    │  text cleaning · deduplication · spaCy tokenisation / lemmatisation
    ▼
03_NER                 → data/processed/complaints_ner.parquet
    │  rule-based EntityRuler: COMPONENT · SYMPTOM · CONDITION · INJURY
    ▼
04_Keywords            (coming) YAKE + KeyBERT keyword extraction
    ▼
05_Topic_Modeling      (coming) BERTopic — HDBSCAN + sentence embeddings
    ▼
06_Sentiment           (coming) VADER urgency & sentiment scoring
    ▼
07_Anomaly_Detection   (coming) rolling-window volume spike detection
    ▼
08_Watch_List          (coming) ranked output with complaint excerpts & trends
```

## Notebooks

| Notebook | Stage | Description |
|---|---|---|
| `01_Data_Ingestion.ipynb` | Ingest | Fetch complaints and recalls from NHTSA API with retry/backoff. Saves to parquet. |
| `02_Preprocessing.ipynb` | Preprocess | Clean text, exact + near-duplicate removal (MD5 fingerprint), spaCy tokenisation and lemmatisation. |
| `03_ner.ipynb` | NER | Rule-based entity extraction (COMPONENT, SYMPTOM, CONDITION, INJURY). EntityRuler + co-occurrence analysis. |

## Entity Types

| Entity | Examples |
|---|---|
| `COMPONENT` | `brake pad`, `abs module`, `fuel pump`, `airbag` |
| `SYMPTOM` | `grinding noise`, `stalling`, `loss of power`, `oil leak` |
| `CONDITION` | `at highway speeds`, `cold start`, `after rain` |
| `INJURY` | `burns`, `accident`, `airbag did not deploy`, `fire` |

## Setup

```bash
git clone <repo>
cd AutoSafety_NLP
python3 -m venv .venv
source .venv/bin/activate
pip install -r Project_Setup/requirements.txt
python -m spacy download en_core_web_sm
```

Or run the bootstrap script:

```bash
chmod +x Project_Setup/setup.sh
./Project_Setup/setup.sh
```

**Python:** 3.10+

## Tech Stack

| Library | Role |
|---|---|
| `spaCy` | Preprocessing, tokenisation, rule-based NER |
| `KeyBERT` / `YAKE` | Keyword extraction |
| `BERTopic` | Topic modelling (HDBSCAN + sentence embeddings) |
| `VADER` (nltk) | Sentiment & urgency scoring |
| `HuggingFace Transformers` | Pre-trained transformer embeddings |
| `scikit-learn` | Anomaly detection, evaluation |
| `matplotlib` / `plotly` | Visualisation |

## Validation Strategy

Since the NHTSA recall database is timestamped ground truth, the pipeline is validated retrospectively:

1. Select a known recall (e.g. Takata airbags, GM ignition switch).
2. Restrict complaints to those filed **before** the official recall date.
3. Run the full pipeline and check whether the relevant topic cluster was flagged as anomalous.
4. Measure **lead time** — how many months before the recall did the signal emerge?

## Project Structure

```
AutoSafety_NLP/
├── 01_Data_Ingestion.ipynb
├── 02_Preprocessing.ipynb
├── 03_ner.ipynb
├── Project_Overview/
│   └── project_overview.tex
├── Project_Setup/
│   ├── requirements.txt
│   ├── setup.sh
│   └── autosafety_nlp.toml
├── data/
│   ├── raw/
│   │   ├── complaints/
│   │   └── recalls/
│   └── processed/
└── figs/
```
