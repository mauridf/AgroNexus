# AgroNexus

**Sistema operacional do campo** — SaaS multi-tenant de gestão agropecuária.

> Documentação completa em [`docs/`](docs/) (packs por etapa em [`docs/packs/`](docs/packs/)).
> Este repositório é a **reimplementação v2**; o v1 é legado histórico (tag `v1-legacy`).

## Stack-alvo

| Camada | Tecnologia |
|---|---|
| Backend | .NET 10 LTS · C# 14 · ASP.NET Core Minimal APIs · MediatR · FluentValidation · Mapster · EF Core 10 + Npgsql |
| Dados | PostgreSQL 17 + PostGIS + pgvector · Redis 7 · MinIO/S3 · RabbitMQ 4 + MassTransit (outbox/inbox) · ClamAV |
| Observabilidade | Serilog JSON · OpenTelemetry · `/health/live` e `/health/ready` · Scalar/OpenAPI 3.1 |
| Frontend | Angular 21 (standalone, signals, zoneless) · Tailwind 4 · Angular Material/CDK · PWA |
| Entrega | Docker Compose + Caddy (VPS) · GitHub Actions · dev/staging/prod |

## Estado da implementação

Etapas **E01–E20** (ver `docs/packs/`). Cada etapa tem entregáveis, critério de aceite e commit de fechamento.

| Etapa | Tema | Status |
|---|---|---|
| E01 | Repository, infra local e CI | 🚧 em andamento |
| E02 | Solution .NET 10 LTS e arquitetura modular | ⬜ |
| E03 | Observabilidade, health, config e erros | ⬜ |
| E04 | Identidade: schema, registro, verificação e login | ⬜ |
| E05 | Sessão: refresh, logout, reset, 2FA e lockout | ⬜ |
| E06 | Tenancy, RBAC, RLS e planos | ⬜ |
| E07 | Auditoria, outbox/inbox, worker, notificações base | ⬜ |
| E08 | Lar Angular 21, design system e auth no frontend | ⬜ |
| E09 | Produtores, fazendas e talhões (PostGIS) | ⬜ |
| E10 | Agricultura: culturas, safras, plantios | ⬜ |
| E11 | Operações de campo, colheitas, scouting e custos | ⬜ |
| E12 | Inventário e movimentações de estoque | ⬜ |
| E13 | Operações: contratos, custos, máquinas, funcionários | ⬜ |
| E14 | Monitoramento, clima, alertas e certificados | ⬜ |
| E15 | Financeiro essencial | ⬜ |
| E16 | Documentos, dashboards e relatórios | ⬜ |
| E17 | Frontend MVP completo (telas, PWA, offline) | ⬜ |
| E18 | Segurança, performance e hardening | ⬜ |
| E19 | Migração v1 → v2 e cutover | ⬜ |
| E20 | Go-live, SLOs e operação assistida | ⬜ |

## Desenvolvimento

> **Seção completa no sub-bloco 1.3 do E01.** Resumo:

### Pré-requisitos

| Ferramenta | Versão |
|---|---|
| .NET SDK | 10.0 LTS |
| Docker Desktop / Engine | 27+ com Compose v2 |
| Git | 2.40+ |

### Subir a infraestrutura local

```powershell
Copy-Item .env.example .env          # na primeira vez; .env é gitignored
docker compose -f infra/compose.yml --env-file .env up -d
.\scripts\dev-health.ps1
```

### Reset local

```powershell
.\scripts\dev-reset.ps1              # down -v + up -d
```

### Estrutura de pastas

```text
src/         # projetos .NET (Api, Application, Domain, Infrastructure, Worker, ...)
tests/       # unit, integration, architecture, e2e
tools/       # Seed, Migrator (E02+)
infra/       # compose, Dockerfile do Postgres, config do OTel Collector
scripts/     # wrappers PowerShell para o dia a dia
docs/        # documentação; packs por etapa em docs/packs/
.github/     # workflows (CI/CD)
```

### Convenção de commits

`feat(escopo): ...`, `fix(escopo): ...`, `chore(escopo): ...`, `docs(escopo): ...`, `refactor(escopo): ...`, `test(escopo): ...`. Mensagens no imperativo; escopo = módulo ou área (`identity`, `tenancy`, `farm`, `infra`, `web`, `foundation`, …).

### Branch protection (recomendado)

`main` protegida: PR obrigatório, review obrigatório, checks de CI verdes, sem force-push.

## Licença

Código e documentação proprietários da AgroNexus. Todos os direitos reservados. Veja [`LICENSE`](LICENSE).
