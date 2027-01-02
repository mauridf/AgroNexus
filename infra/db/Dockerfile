# ─────────────────────────────────────────────────────────────────────
# Postgres 17 + PostGIS 3.7 + pgvector
# Base oficial: postgis/postgis:17-3.7 (Debian 13 "trixie" — traz PostGIS).
# pgvector: instalado do repositório PGDG já configurado na imagem base
# (pacote postgresql-17-pgvector) — sem compilar da fonte.
#
# Histórico: a base `postgis/postgis:17-3.5` (Debian 11 "bullseye") não
# funciona mais porque o repositório apt.postgresql.org descontinuou o
# suite bullseye (404) e a imagem não trazia os headers de compilação.
# ─────────────────────────────────────────────────────────────────────
FROM postgis/postgis:17-3.7

# ─── Metadados ───────────────────────────────────────────────────────
LABEL org.opencontainers.image.title="agronexus-postgres" \
      org.opencontainers.image.description="PostgreSQL 17 + PostGIS + pgvector for AgroNexus" \
      org.opencontainers.image.source="https://github.com/agronexus/agronexus"

# ─── Instalar pgvector (a partir do repositório PGDG da imagem base) ─
# A imagem base `postgis/postgis:17-3.7` já aponta para o PGDG do Debian
# 13 (trixie), onde o pacote `postgresql-17-pgvector` está disponível.
# Instalamos e limpamos o cache do apt na mesma camada.
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends postgresql-17-pgvector; \
    rm -rf /var/lib/apt/lists/*

# ─── Verificação em tempo de build ──────────────────────────────────
# Garante que o build falha cedo se a extensão não tiver sido instalada.
RUN set -eux; \
    test -f /usr/share/postgresql/17/extension/vector.control; \
    test -f /usr/share/postgresql/17/extension/postgis.control; \
    echo "pgvector + postgis OK"

# ─── Healthcheck ─────────────────────────────────────────────────────
# Usa as variáveis POSTGRES_USER/POSTGRES_DB que a imagem base já define.
# Intervalo curto para o `depends_on: service_healthy` reagir rápido.
HEALTHCHECK --interval=10s --timeout=5s --start-period=20s --retries=10 \
    CMD pg_isready -U "${POSTGRES_USER:-agronexus}" -d "${POSTGRES_DB:-agronexus}" || exit 1

# ─── Nota ────────────────────────────────────────────────────────────
# As extensões (CREATE EXTENSION postgis; CREATE EXTENSION vector;) NÃO
# são criadas aqui — elas entram na primeira migration (E03/E06). O
# entrypoint da imagem base só inicializa o cluster; a criação de
# extensões é responsabilidade das migrations (regra 12 do contrato).
