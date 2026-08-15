# Generic Template – Backend System Installation Guide

Generic Template v1.0.1

---

## Document version history

| Release no | Author   | Release Date  | Description                                                                                                    |
| :--------- | :------- | :------------ | :-------------------------------------------------------------------------------------------------------------- |
| v1.0.0     | ESB Team | January 2026  | Initial release of Generic Template​ Backend System.                                                            |
| v1.0.1     | ESB Team | August 2026   | Corrected service/repo list (SMS/Telegram/Email merged into Notification; added Payment, NRMIS, Schema, shared libraries), fixed port table, added Internal Dependencies + Schema Registry seeding, filled in Data Seeding and Local Development Setup, fixed broken example-endpoints code fence. |

## Table of Contents

- [Generic Template – Backend System Installation Guide](#generic-template--backend-system-installation-guide)
  - [Document version history](#document-version-history)
  - [Table of Contents](#table-of-contents)
  - [Overview](#overview)
    - [Key Features](#key-features)
  - [Architecture](#architecture)
    - [System Architecture](#system-architecture)
    - [Architecture Design Principal](#architecture-design-principal)
    - [System Workflow and Logical Design](#system-workflow-and-logical-design)
  - [Requirements \& Tech Stack](#requirements--tech-stack)
    - [Backend Services](#backend-services)
    - [Frontend Applications](#frontend-applications)
    - [Infrastructure \& DevOps](#infrastructure--devops)
    - [External Dependencies](#external-dependencies)
  - [Services](#services)
    - [Backend Services](#backend-services-1)
    - [Shared Libraries \& Tooling](#shared-libraries--tooling)
    - [Frontend Applications](#frontend-applications-1)
      - [1. **Public Portal**](#1-public-portal)
      - [2. **Backoffice Portal**](#2-backoffice-portal)
    - [Database Setup](#database-setup)
  - [Internal Dependencies \& Schema Registry](#internal-dependencies--schema-registry)
  - [Pre-requisite Configuration](#pre-requisite-configuration)
    - [External Integrations](#external-integrations)
      - [1. Camdigikey Integration](#1-camdigikey-integration)
      - [2. Bank Integration (Payment Service)](#2-bank-integration-payment-service)
      - [3. Notification Service (Email / SMS / Telegram)](#3-notification-service-email--sms--telegram)
      - [4. MOC Client Configuration](#4-moc-client-configuration)
      - [5. Verify.gov.kh Configuration (Certificate Service)](#5-verifygovkh-configuration-certificate-service)
      - [6. NRMIS Configuration](#6-nrmis-configuration)
  - [Application Setup](#application-setup)
    - [Data Seeding](#data-seeding)
    - [Deployment](#deployment)
      - [Kubernetes Deployment Configuration](#kubernetes-deployment-configuration)
  - [Development](#development)
    - [Local Development Setup](#local-development-setup)
    - [Building Services](#building-services)
      - [Maven Build](#maven-build)
      - [Docker Image Build](#docker-image-build)
  - [API Documentation](#api-documentation)
    - [Swagger UI Access](#swagger-ui-access)
    - [OpenAPI Specification](#openapi-specification)
    - [Example API Endpoints](#example-api-endpoints)
  - [Branching Strategy](#branching-strategy)

---

## Overview

A comprehensive microservices-based platform for government e-services that manages end-to-end service workflows, including reviews and approvals, payments, notifications, digital certificate issuance, reporting, and role-based access control, with a strong focus on security, scalability, and auditability.

### Key Features

- **Microservices Architecture**: Modular, scalable, and independently deployable services
- **Multi-Gateway Pattern**: Separate gateways for public and backoffice access
- **Application Processing**: End-to-end application workflow management
- **Certificate Issuance**: Digital certificate generation and management
- **Payment Integration**: Bank integration for service fee payments
- **Review Workflows**: Configurable review and approval processes
- **Multi-channel Notifications**: SMS, Email, and Telegram notifications (one service, three toggleable modules — see [Services](#backend-services))
- **Integration Ready**: Connections to Banks, Camdigikey, MOC, NRMIS, and Verify.gov.kh

---

## Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                         Load Balancer / Ingress                  │
└────────────────┬────────────────────────────────┬────────────────┘
                 │                                │
    ┌────────────▼────────────┐      ┌────────────▼────────────┐
    │   Public Gateway        │      │  Backoffice Gateway     │
    └────────────┬────────────┘      └────────────┬────────────┘
                 │                                │
    ┌────────────┴────────────────────────────────┴────────────┐
    │                        API Layer                         │
    └────────────┬────────────────────────────────┬────────────┘
                 │                                │
    ┌────────────▼────────────┐      ┌────────────▼────────────┐
    │  Core Business Services │      │  Support Services       │
    │  - Address              │      │  - Notification         │
    │  - Application          │      │    (Mail/SMS/Telegram)  │
    │  - Authorization        │      │  - Report               │
    │  - Profile              │      │  - MOC Client            │
    │  - Certificate          │      │  - NRMIS                │
    │  - Review               │      │                         │
    │  - Payment               │      │                         │
    └────────────┬────────────┘      └────────────┬────────────┘
                 │                                │
    ┌────────────▼────────────────────────────────▼─────────────┐
    │                    Message Bus (Kafka)                    │
    └───────────────────────────────────────────────────────────┘
                                 │
    ┌────────────────────────────▼─────────────────────────────┐
    │              Data Layer (PostgreSQL)                     │
    └──────────────────────────────────────────────────────────┘
```

### System Architecture

![System Architecture](assets/system-architecture.png)

### Architecture Design Principal

![Architecture Design Principal](assets/architecture-design-principal.png)

### System Workflow and Logical Design

![System Workflow and Logical Design](assets/generic-workflow-and-logical-design.png)

---

## Requirements & Tech Stack

### Backend Services

All backend microservices are built with the following stack:

- **Language**: Java 21
- **Framework**: Spring Boot 3.5.x (Notification runs reactive: WebFlux + R2DBC, no blocking JPA)
- **Persistence**: Spring Data JPA + Hibernate (Notification and NRMIS: R2DBC instead)
- **Database**: PostgreSQL 15+
- **Messsaging**: Kafka + Avro Schema Registry
- **Object Mapping**: MapStruct
- **Boilerplate Reduction**: Lombok
- **API Documentation**: springdoc-openapi (Swagger UI)
- **Containerization**: Jib (Maven plugin)
- **Build Tool**: Maven 3.8+ (each repo ships `./mvnw`)
- **Authentication**: JWT with Keystore

### Frontend Applications

- **Framework**: NuxtJS 3.x + NuxtUI v3
- **Language**: TypeScript
- **Build Tool**: Vite
- **Package manager**: yarn
- **State Management**: Pinia
- **UI Library**: NuxtUI / Tailwind CSS

### Infrastructure & DevOps

- **Container Orchestration**: Kubernetes
- **Configuration Management**: Ansible
- **CI/CD**: Jenkins
- **GitOps**: ArgoCD
- **Message Broker**: Apache Kafka
- **Schema Registry**: Confluent Avro Schema Registry
- **Container Registry**: Private Docker Registry
- **Artifact Repository**: Artifactory

### External Dependencies

- **Payment Gateway**: Bank integration APIs (ABA PayWay, ACLEDA eCommerce, FTB; gateway factory to onboard more, e.g. Canadia)
- **Government Services**:
  - Camdigikey (Digital Signature / QR login)
  - MOC (Ministry of Commerce) OpenAPI
  - Verify.gov.kh
  - NRMIS (treasury confirmation)

---

## Services

### Backend Services

Uniform port scheme: gateways `1808x`, services `1809x`+. `application.yml`'s default fallback matches this table for every repo, so an unconfigured checkout still boots on the right port.

| # | Service | Repository | Port | Purpose |
|---|---|---|---|---|
| 1 | Public Gateway | `ESB-Public-Gateway` | 18080 | Public-facing API gateway (Spring Cloud Gateway), routing + auth |
| 2 | Backoffice Gateway | `ESB-Back-Office-Gateway` | 18081 | Administrative API gateway, audit logging, internal routing |
| 3 | Address Service | `ESB-Address` | 18090 | Country/province/district/commune/village reference data |
| 4 | Application Service | `ESB-Application` | 18091 | Application lifecycle: submit/review/approve/renew, document upload, service catalog |
| 5 | Authorization Service | `ESB-Authorization` | 18092 | AuthN/Z, CamDigiKey login, JWT issue/refresh/revoke, RBAC |
| 6 | Profile Service | `ESB-Profile` | 18093 | Business profile (individual/legal-entity), license info |
| 7 | Certificate Service | `ESB-Certificate` | 18094 | Certificate generation (jsreport), MinIO storage, Verify.gov.kh QR |
| 8 | Review Service | `ESB-Review` | 18095 | Multi-stage review/approval workflow |
| 9 | MOC Client Service | `ESB-MOC-Client` | 18096 | Ministry of Commerce lookups via CamDigiKey/Kafka |
| 10 | Report Service | `ESB-Report` | 18097 | Reporting datasets via Kafka event aggregation |
| 11 | Payment Service | `ESB-Payment` | 18098 | Fee catalogs, invoices, bank gateways (ABA PayWay, ACLEDA, FTB) |
| 12 | Notification Service | `ESB-Notification` | 18099 | Email/SMS/Telegram dispatch from Kafka — **one service, three independently-toggleable modules** (`notification.{mail,sms,telegram}.enabled`), not three separate services |
| 13 | NRMIS Bridge | `ESB-NRMIS` | 18100 | Payment → NRMIS treasury confirmation bridge (reactive) |

> Earlier revisions of this document listed `ESB-SMS`, `ESB-Telegram`, and `ESB-Email` as separate services/repos. They don't exist — that functionality was consolidated into `ESB-Notification` from the start of this platform's public history. If you're looking for one of those names, it's a module inside Notification.

### Shared Libraries & Tooling

Not services — Java libraries published to internal Artifactory, and one CLI tool. Every backend service above depends on the first two; see [Internal Dependencies & Schema Registry](#internal-dependencies--schema-registry).

| Repository | What it is |
|---|---|
| `ESB-Common-Library` | `kh.gov.esb:common_library` — BaseController/Filter/Model, ApiResponse, exception hierarchy, i18n, MinIO util |
| `ESB-Cryptography-Library` | `kh.gov.esb:cryptography_library` — AES/EC helpers, HMAC/JWT, keystore helpers (depends on common_library) |
| `ESB-Schema` | `kh.gov.esb:Schema_Registry` — CLI tool, not a dependency: seeds every service's Avro `.avsc` schemas into a Confluent Schema Registry. **Required before the first build of any Kafka-using service** — see below. |
| `ESB-Development-Tool` | Docker Compose stack for local infra: Postgres, MinIO, Kafka+Schema Registry, Kafka UI, pgAdmin, JsReport. No app code — start here for local dev. |
| `ESB-Deployment` | Helm charts + K8s manifests for all services, plus configmap/secret templates. |
| `ESB-Report-Tool` | Deployable JsReport instance consumed by Certificate and Payment via `JSREPORT_URL`. |

### Frontend Applications

#### 1. **Public Portal**

- User-facing web application: service application submission, tracking, certificate download, payment

**Repository**: `ESB-Registry-Public-Portal` — dev port 9095 (`yarn local`)

#### 2. **Backoffice Portal**

- Administrative web application: review/approval, user & role management, service config, reports

**Repository**: `ESB-Registry-Backoffice-Portal` — dev port 9096 (`yarn local:dev`)

---

### Database Setup

One PostgreSQL database per backend service (naming matches `DB_NAME` in each repo's `.env-example`):

```sql
-- Create databases for each service
CREATE DATABASE "esb-address";
CREATE DATABASE "esb-application";
CREATE DATABASE "esb-authorization";
CREATE DATABASE "esb-profile";
CREATE DATABASE "esb-certificate";
CREATE DATABASE "esb-review";
CREATE DATABASE "esb-payment";
CREATE DATABASE "esb-report";
CREATE DATABASE "esb-nrmis";
CREATE DATABASE "esb-notification";

-- Create service user
CREATE USER esb_template WITH ENCRYPTED PASSWORD 'secure_password';

-- Grant privileges
GRANT ALL PRIVILEGES ON DATABASE "esb-address" TO esb_template;
GRANT ALL PRIVILEGES ON DATABASE "esb-application" TO esb_template;
GRANT ALL PRIVILEGES ON DATABASE "esb-authorization" TO esb_template;
GRANT ALL PRIVILEGES ON DATABASE "esb-profile" TO esb_template;
GRANT ALL PRIVILEGES ON DATABASE "esb-certificate" TO esb_template;
GRANT ALL PRIVILEGES ON DATABASE "esb-review" TO esb_template;
GRANT ALL PRIVILEGES ON DATABASE "esb-payment" TO esb_template;
GRANT ALL PRIVILEGES ON DATABASE "esb-report" TO esb_template;
GRANT ALL PRIVILEGES ON DATABASE "esb-nrmis" TO esb_template;
GRANT ALL PRIVILEGES ON DATABASE "esb-notification" TO esb_template;
```

Each service's own `ddl-auto=update` (or Liquibase/Flyway, per repo) creates its schema on first successful boot — you don't need to hand-write DDL, only the empty database + grants above.

---

## Internal Dependencies & Schema Registry

Two things trip up *every* first-time build of *every* backend service — read this before "it doesn't compile" becomes a support ticket:

1. **Shared libraries aren't on public Maven Central.** All 13 backend services depend on `kh.gov.esb:common_library`; most also depend on `kh.gov.esb:cryptography_library`. If you don't have internal Artifactory access configured yet, build and `install` both into `~/.m2` once:
   ```bash
   cd ESB-Common-Library && ./mvnw clean install -DskipTests && cd ..
   cd ESB-Cryptography-Library && ./mvnw clean install -DskipTests && cd ..
   ```

2. **A fresh Schema Registry is empty.** Every Kafka-using service (all except Address) downloads its Avro schemas from `SCHEMA_REGISTRY_URL` at Maven `generate-sources` time and **fails to compile** — `package kh.gov.esb.<service>.avro does not exist` — until those subjects exist. Seed it once per fresh registry:
   ```bash
   cd ESB-Schema
   mvn clean package -DskipTests
   java -jar target/Schema_Registry-1.0.0.jar http://localhost:8081
   ```
   Running with `KAFKA_TENANT_PREFIX_ENABLED=true`? Re-seed with the tenant prefix and export `KAFKA_TENANT_ID_PREFIX=esb.` (trailing dot, build-time only) before building services — the CLI arg to the seeder tool takes no trailing dot (`... http://localhost:8081 esb`). Runtime topic/group naming and build-time schema-subject lookup use different separator conventions: the runtime resolver appends the tenant + `.` itself, so `KAFKA_TENANT_ID` should have no trailing dot (`esb`), while `KAFKA_TENANT_ID_PREFIX` is concatenated as-is with no separator inserted, so it needs the trailing dot (`esb.`). Get this backwards and the Schema Registry lookup finds zero matching subjects — same `package ...avro does not exist` failure as an empty registry, just for a mismatched-prefix reason instead.

---

## Pre-requisite Configuration

### External Integrations

#### 1. Camdigikey Integration

**Configuration** (add to Authorization Service `.env`):

```properties
# CamDigiKey
CAMDIGIKEY_PROTOCOLS=TLSv1.2
CAMDIGIKEY_CLIENT_ID=
CAMDIGIKEY_HMAC_KEY=
CAMDIGIKEY_AES_SECRET_KEY=
CAMDIGIKEY_AES_IV_PARAMS=
CAMDIGIKEY_CLIENT_DOMAIN=
CAMDIGIKEY_SERVER_BASED_URL=

CAMDIGIKEY_CLIENT_KEYSTORE_FILE=classpath:keystore/camdigikey_keystore.p12
CAMDIGIKEY_CLIENT_KEYSTORE_FILE_PASSWORD=
CAMDIGIKEY_CLIENT_KEYSTORE_CLIENT_KEY_ENTRY_NAME=camdigikey_tls_key
CAMDIGIKEY_CLIENT_TRUST_STORE_FILE=classpath:keystore/camdigikey_truststore.p12
CAMDIGIKEY_CLIENT_TRUST_STORE_FILE_PASSWORD=
CAMDIGIKEY_CLIENT_TRUST_STORE_TRUSTED_ROOT_CERT_ENTRY_NAME=camdx-rootca
```

**Required Steps**:

1. Register application with Camdigikey
2. Obtain API credentials
3. Get `camdigikey_keystore.p12` / `camdigikey_truststore.p12` from your team's secret channel (not committed anywhere) and place under `ESB-Authorization/src/main/resources/keystore/`

#### 2. Bank Integration (Payment Service)

Fee catalogs, fee groups, tiers, and payment methods must exist in the Payment database before payment requests will work — the service does not auto-seed this data (see [Data Seeding](#data-seeding)).

**Configuration** (add to Payment Service `.env`): bank credentials per gateway (`X_ROAD_CLIENT_ABA`, `X_ROAD_CLIENT_ACLEDA`, `X_ROAD_CLIENT_FTB`, and similar for any bank added via the gateway factory — see `ESB-Payment/.env-example` for the current full set) plus `PAYMENT_SUCCESS_URL`/`PAYMENT_CANCEL_URL` for post-payment redirects.

#### 3. Notification Service (Email / SMS / Telegram)

One service, three independently-toggleable modules — see `ESB-Notification/.env-example` for the authoritative list. Summary:

```properties
# Enable/disable per-module
MAIL_ENABLED=false
SMS_ENABLED=false
TELEGRAM_ENABLED=false

# Mail — pick a provider
MAIL_PROVIDER=smtp   # or mailgun
MAIL_SMTP_HOST=
MAIL_SMTP_PORT=
MAIL_SMTP_USERNAME=
MAIL_SMTP_PASSWORD=
MAIL_MAILGUN_API_KEY=

# SMS — pick a provider
SMS_PROVIDER=plasgate # or mekong, nomsa
SMS_PLASGATE_API_BASE_URL=
SMS_PLASGATE_PRIVATE_KEY=
SMS_PLASGATE_SECRET_KEY=

# Telegram bot (create via @BotFather, /newbot)
TELEGRAM_BOT_ENABLED=false
TELEGRAM_BOT_TOKEN=
TELEGRAM_WEBHOOK_URL=
TELEGRAM_WEBHOOK_SECRET=
```

**Telegram bot setup steps**: message `@BotFather` on Telegram → `/newbot` → save the bot token → create notification groups → add the bot to them → capture group chat IDs for whichever feature sends to them.

#### 4. MOC Client Configuration

```properties
# MOC Client Configuration
CAMDX_MOC_OPENAPI_BASEURL=
CAMDX_MOC_OPENAPI_CLIENT_SUBSYSTEM_CODE=
```

#### 5. Verify.gov.kh Configuration (Certificate Service)

```properties
# Verify.gov.kh Configuration
VERIFY_GOV_KH_API_URL=
VERIFY_GOV_KH_API_HEADER=
VERIFY_GOV_KH_API_DOCUMENT_CREATE=
VERIFY_GOV_KH_API_DOCUMENT_ISSUE=
VERIFY_GOV_KH_API_DOCUMENT_EXPIRE=
VERIFY_GOV_KH_API_DOCUMENT_REVOKE=
VERIFY_GOV_KH_API_DOCUMENT_STATUS=
VERIFY_GOV_KH_API_DOCUMENT_ENCRYPTED=

# API key/secret are configured per CertificateTemplate row in the DB, not env vars
```

#### 6. NRMIS Configuration

```properties
# NRMIS Configuration
NRMIS_API_URL=
NRMIS_SERVICE_CODE=
NRMIS_APP_KEY=
NRMIS_MASTER_KEY=
NRMIS_X_ROAD_CLIENT=

NRMIS_REFERENCE_PREFIX=ESB-
```

`NRMIS_API_URL` points at a real external Ministry/treasury integration endpoint — there's no local mock/substitute for it, so full end-to-end NRMIS testing needs actual access to that endpoint.

---

## Application Setup

### Data Seeding

None of the five highest-priority services (Authorization, Application, Review, Payment, Certificate) ship usable seed data on their own — no `data.sql`, and Review's one Liquibase seed changeset is disabled and describes a schema that no longer matches its entities. A minimal demo dataset (one department, one admin user, one service, one review workflow, one fee, one certificate template) needs to be prepared and applied by hand against each service's own database, in this order (later steps reference IDs created by earlier ones):

1. **Authorization Service database** (`esb-authorization`) — department + admin user.
   > Authorization self-seeds its own RBAC scaffolding on first boot (department levels, permission groups/permissions, `SUPER_ADMIN`/`DEFAULT` roles) — don't hand-seed permissions/roles/department_levels, only add the department + user rows on top of what already exists.
2. **Application Service database** (`esb-application`) — service, service document, service group/department, referencing the department created in step 1.
3. **Review Service database** (`esb-review`) — review workflow + workflow steps, referencing the service from step 2.
   > `review_workflows` currently carries 3 orphaned `NOT NULL` columns (`code`, `request_type`, `requires_payment`) left over from an older entity version — `ddl-auto=update` never drops columns. Run `ALTER TABLE review_workflows DROP COLUMN IF EXISTS code, DROP COLUMN IF EXISTS request_type, DROP COLUMN IF EXISTS requires_payment;` before inserting, or the insert will fail on those NOT NULL columns having no default.
4. **Payment Service database** (`esb-payment`) — fee, invoice template, currency, bank config, referencing the service from step 2.
5. **Certificate Service database** (`esb-certificate`) — certificate template + Verify.gov.kh API keys, referencing the service from step 2.

Each service creates its own schema on first successful boot (`ddl-auto=update` / Liquibase / Flyway, per repo) — start each service at least once before seeding, or seed after.

### Deployment

#### Kubernetes Deployment Configuration

Each service's deployment manifests live in the dedicated `ESB-Deployment` repository:

```
ESB-Deployment/
├── backend/
│   ├── charts/
│   │   ├── address-service/
│   │   │   ├── deployment.yml
│   │   │   ├── service.yml
│   │   │   ├── configmap.yml
│   │   ├── application-service/
│   │   ├── authorization-service/
│   ├── ...
│   ├── Chart.yml
│   ├── values-dev.yml
│   ├── values-prod.yml
│   └── values.yml
├── frontend/
│   ├── charts/
│   │   ├── public-portal/
│   │   ├── backoffice-portal/
│   ├── Chart.yml
│   ├── values-dev.yml
│   ├── values-prod.yml
│   └── values.yml
```

Also holds configmap/secret templates under `ESB-Deployment/credentials/`.

---

## Development

### Local Development Setup

#### Prerequisites

1. Java 21 (JDK, e.g. Amazon Corretto 21)
2. Maven 3.8+ (or use each repo's `./mvnw`)
3. Node 22+ for the two Nuxt portals
4. Docker & Docker Compose
5. Git access to all repos listed under [Services](#services)

#### 1. Bring up shared infra

```bash
git clone <repo-url>/ESB-Development-Tool
cd ESB-Development-Tool/Docker
docker compose up -d
```

Brings up Postgres, MinIO, Kafka (KRaft) + Schema Registry, Kafka UI, pgAdmin, and JsReport — see `ESB-Development-Tool/Docker/docker-compose.yml` for exact images/ports.

Then create one Postgres database per backend service (see [Database Setup](#database-setup) above).

#### 2. Seed the Schema Registry

Required before any Kafka-using service's first build — see [Internal Dependencies & Schema Registry](#internal-dependencies--schema-registry) above. Skipping this is the single most common first-build failure.

#### 3. Clone everything and install shared libraries

```bash
mkdir esb-workspace && cd esb-workspace
for r in ESB-Public-Gateway ESB-Back-Office-Gateway ESB-Address ESB-Application \
         ESB-Authorization ESB-Profile ESB-Certificate \
         ESB-Review ESB-MOC-Client ESB-Report ESB-Payment \
         ESB-Notification ESB-NRMIS ESB-Common-Library ESB-Cryptography-Library \
         ESB-Schema ESB-Registry-Public-Portal ESB-Registry-Backoffice-Portal \
         ESB-Development-Tool ESB-Deployment ESB-Report-Tool; do
  git clone <repo-url>/$r
done

cd ESB-Common-Library && ./mvnw clean install -DskipTests && cd ..
cd ESB-Cryptography-Library && ./mvnw clean install -DskipTests && cd ..
```

#### 4. Configure each service

```bash
cd ESB-<Service>
cp .env-example .env   # Nuxt portals + ESB-Report-Tool use .env.example (dot) instead
# fill in DB_*, KAFKA_*, MINIO_*, keystore paths/passwords, service-specific vars
```

**Keystores (`.p12`)** — each service that needs one loads it from `<repo>/src/main/resources/keystore/` via `AUTHORIZATION_KEYSTORE_FILE`/`AUTHORIZATION_KEYSTORE_PASSWORD`. No keystore needed for Address or NRMIS.

For local dev, generate your own with [`scripts/keystore/generate-keystore.sh`](../scripts/keystore/README.md) — it produces a BCFKS keystore (the actual store type every service reads, via BouncyCastle) with an EC `secp521r1`/`SHA512withECDSA` signing key entry and an AES-128 secret key entry, matching `AUTHORIZATION_ACCESS_TOKEN_SIGNING_KEY_ENTRY`/`AUTHORIZATION_ACCESS_TOKEN_SECRET_KEY_ENTRY`:

```bash
cd scripts/keystore
export ACCESS_TOKEN_SIGNING_KEY_ENTRY="access_token_key"
export ACCESS_TOKEN_SIGNING_KEY_PASSWORD="$(./random-string.sh 32)"
export ACCESS_TOKEN_SECRET_KEY_ENTRY="access_token_secret_key"
export ACCESS_TOKEN_SECRET_KEY_PASSWORD="$(./random-string.sh 32)"
export KEYSTORE_FILE="./keystore.p12"
export KEYSTORE_PASSWORD="$(./random-string.sh 32)"
./generate-keystore.sh
```
Copy the resulting `keystore.p12` into each service's `src/main/resources/keystore/`, and set the four `AUTHORIZATION_ACCESS_TOKEN_*` + `AUTHORIZATION_KEYSTORE_*` vars in its `.env` to match what you exported above. **Every service must use the same keystore/entries/passwords** — they verify/decrypt tokens issued by Authorization using this material, so a per-service keystore won't work.

This only covers the `AUTHORIZATION_KEYSTORE_*` material. It does not generate CamDigiKey's `camdigikey_keystore.p12`/`camdigikey_truststore.p12` — that's real PKI issued by CamDigiKey, not self-generatable; get it from your team's secret-sharing channel (password manager / vault, not plain file copy) — see [Camdigikey Integration](#1-camdigikey-integration) above.

**New environment (stg/uat/prod)**: run the same `generate-keystore.sh` again, once per environment, with its own random passwords — never reuse the local-dev keystore or its passwords in stg/uat/prod. Store the generated `keystore.p12` + the four passwords in that environment's secret manager/vault (not in git), and roll them out to every service's deployment config for that environment — same cross-service "must match" rule applies, just scoped per environment instead of globally.

#### 5. Run

One service at a time:

```bash
cd ESB-Address
./mvnw spring-boot:run -Dspring-boot.run.profiles=dev
```

Or bring up a subset with the root Docker Compose file (public-gateway, backoffice-gateway, authorization, application, payment, review by default — uncomment others as needed), binding host:container on the same uniform port per service:

```bash
docker compose -f docker-compose.local.yml up -d
```

#### 6. Seed demo data

See [Data Seeding](#data-seeding) above.

Frontends:

```bash
cd ESB-Registry-Public-Portal && yarn && yarn local        # :9095
cd ESB-Registry-Backoffice-Portal && yarn && yarn local:dev # :9096
```

### Building Services

#### Maven Build

```bash
# Clean and package
./mvnw clean package

# Skip tests
./mvnw clean package -DskipTests

# Build specific profile
./mvnw clean package -Pdev
```

#### Docker Image Build

```bash
# Build local Docker image
./mvnw -Pdev jib:dockerBuild

# Build and push to registry
./mvnw -Pprod jib:build
```

---

## API Documentation

### Swagger UI Access

When running with the `dev` profile, Swagger UI is available per service at its own port (see the [port table](#backend-services) above), e.g.:

- **Address Service**: `http://localhost:18090/swagger-ui.html`
- **Application Service**: `http://localhost:18091/swagger-ui.html`
- ... every other service on its own port from the table above

### OpenAPI Specification

OpenAPI 3.0 JSON specification, per service:

- `http://localhost:<port>/v3/api-docs`

### Example API Endpoints

```
# Address Service
GET    /api/v1/addresses/countries
GET    /api/v1/addresses/provinces
GET    /api/v1/addresses/districts/{provinceId}
GET    /api/v1/addresses/communes/{districtId}
GET    /api/v1/addresses/villages/{communeId}

# Application Service
POST   /api/v1/applications
GET    /api/v1/applications/{id}
GET    /api/v1/services
GET    /api/v1/services/{id}
```

---

## Branching Strategy

- `main` - Production-ready code
- `develop` - Integration branch for features
- `feature/*` - Feature development
- `bugfix/*` - Bug fixes
- `hotfix/*` - Production hotfixes
- `release/*` - Release preparation
