#!/usr/bin/env bash
set -e

echo "[BOOTSTRAP] Initialisation du projet AgentIAgpt5..."

# Création des dossiers principaux
mkdir -p services/trader_service
mkdir -p services/features_service
mkdir -p services/model_api
mkdir -p n8n/exports
mkdir -p retool
mkdir -p supabase
mkdir -p scripts

# README principal
cat > README.md <<'EOF'
# AgentIAgpt5

Agent IA de trading intelligent : collecte de données, analyse, exécution de trades, supervision et adaptation.
Ce projet combine du No-Code/Low-Code (n8n, Retool, Supabase) et du code Python pour les parties critiques.

## Structure
- services/trader_service : Exécution des trades, connexion API exchange
- services/features_service : Prétraitement des données, création indicateurs
- services/model_api : API IA pour prise de décision
- n8n/exports : Workflows No-Code d'automatisation
- retool : Dashboards et interfaces web
- supabase : Base de données et schéma
- scripts : Scripts utilitaires et de test

## Démarrage
```bash
chmod +x bootstrap.sh
./bootstrap.sh
docker compose up -d
./scripts/test.sh
```
EOF

# docker-compose.yml
cat > docker-compose.yml <<'EOF'
version: "3.9"
services:
  trader_service:
    build: ./services/trader_service
    container_name: trader_service
    restart: unless-stopped
  features_service:
    build: ./services/features_service
    container_name: features_service
    restart: unless-stopped
  model_api:
    build: ./services/model_api
    container_name: model_api
    restart: unless-stopped
  n8n:
    image: n8nio/n8n
    ports:
      - "5678:5678"
    restart: unless-stopped
  supabase:
    image: supabase/postgres
    ports:
      - "5432:5432"
    restart: unless-stopped
EOF

# Schéma SQL de base
cat > supabase/schema.sql <<'EOF'
create table trades (
  id serial primary key,
  asset text not null,
  side text not null,
  qty numeric,
  price numeric,
  ts timestamptz default now()
);
EOF

# Trader service Dockerfile
cat > services/trader_service/Dockerfile <<'EOF'
FROM python:3.11-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
CMD ["python", "main.py"]
EOF

# Trader service requirements.txt
cat > services/trader_service/requirements.txt <<'EOF'
ccxt
pandas
EOF

# Trader service main.py
cat > services/trader_service/main.py <<'EOF'
import ccxt
import time

print("[Trader Service] Démarrage...")
exchange = ccxt.binance()
while True:
    ticker = exchange.fetch_ticker('BTC/USDT')
    print(f"[Ticker] BTC/USDT: {ticker['last']}")
    time.sleep(5)
EOF

# Features service Dockerfile
cat > services/features_service/Dockerfile <<'EOF'
FROM python:3.11-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
CMD ["python", "main.py"]
EOF

# Features service requirements.txt
cat > services/features_service/requirements.txt <<'EOF'
pandas
numpy
ta
EOF

# Features service main.py
cat > services/features_service/main.py <<'EOF'
import pandas as pd
import numpy as np
print("[Features Service] Pret pour traiter les données.")
EOF

# Model API Dockerfile
cat > services/model_api/Dockerfile <<'EOF'
FROM python:3.11-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
EOF

# Model API requirements.txt
cat > services/model_api/requirements.txt <<'EOF'
fastapi
uvicorn
scikit-learn
EOF

# Model API main.py
cat > services/model_api/main.py <<'EOF'
from fastapi import FastAPI

app = FastAPI()

@app.get("/predict")
def predict():
    return {"signal": "buy", "confidence": 0.85}
EOF

# Script de test
cat > scripts/test.sh <<'EOF'
#!/usr/bin/env bash
echo "[TEST] Vérification des services Docker..."
docker ps
EOF
chmod +x scripts/test.sh

echo "[BOOTSTRAP] Structure complète générée."
