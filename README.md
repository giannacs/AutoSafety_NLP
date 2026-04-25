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

1. Ingest Raw Complaints and Recalls
2. Pre-process and clean
3. Named Entity Recognition (NER) using custom, rule-based entities using SpaCy
4. (In-progress) Keyword identification 
5. (In-progress) Topic Modeling
6. (In-progress) Sentiment Analysis
7. (In-progress) Anomaly Detection
8. (In-progress) Ranked outputs & trends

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
