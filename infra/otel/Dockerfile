# ─────────────────────────────────────────────────────────────────────
# OpenTelemetry Collector (contrib) + busybox para healthcheck
#
# A imagem oficial `otel/opentelemetry-collector-contrib:0.111.0` é
# "scratch": contém apenas o binário `otelcol-contrib` e os certificados.
# Não há `sh`, `wget` nem `curl`, então o healthcheck do Compose falhava
# com "exec: wget: executable file not found in $PATH".
#
# Solução: copiar o busybox (com wget) da imagem Alpine para dentro da
# imagem do collector e usá-lo no HEALTHCHECK definido no compose.yml.
# ─────────────────────────────────────────────────────────────────────
FROM alpine:3.21 AS tools

FROM otel/opentelemetry-collector-contrib:0.111.0

# busybox (dinamicamente ligado à musl) + o loader da musl
COPY --from=tools /bin/busybox /bin/busybox
COPY --from=tools /lib/ld-musl-x86_64.so.1 /lib/ld-musl-x86_64.so.1

# Verificação em tempo de build: o busybox precisa executar dentro da imagem
RUN ["/bin/busybox", "true"]
