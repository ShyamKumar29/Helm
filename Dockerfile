# Demo API image: Postgres runs inside, seeded at build time, so every new instance starts with a clean simulation.
FROM python:3.12-slim
RUN apt-get update && apt-get install -y --no-install-recommends postgresql && rm -rf /var/lib/apt/lists/* \
    && ln -s /usr/lib/postgresql/*/bin /pgbin && useradd -m app && mkdir /seed && chown app /seed
ENV PATH=/pgbin:$PATH PYTHONUNBUFFERED=1 PORT=8000 \
    DATABASE_URL=postgresql+psycopg://app@localhost:5432/postgres?host=/tmp
WORKDIR /srv
COPY api/requirements.txt api/requirements.txt
COPY engine/requirements.txt engine/requirements.txt
COPY explainer/requirements.txt explainer/requirements.txt
RUN pip install --no-cache-dir -r api/requirements.txt -r engine/requirements.txt -r explainer/requirements.txt
COPY . .
USER app
RUN sh scripts/demo_seed.sh
CMD ["sh", "scripts/demo_start.sh"]
