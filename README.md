# Base Project

Projeto base em Ruby on Rails para servir como ponto de partida para novas aplicacoes web. Inclui autenticacao com Devise, painel administrativo com gerenciamento de usuarios, e infraestrutura de producao configurada com Kamal + Docker.

## Stack Tecnica

| Componente | Versao / Tecnologia |
|---|---|
| Ruby | 3.4.3 |
| Rails | 8.1.3 |
| Banco de dados | SQLite3 (com multi-db para queue, cache e cable em producao) |
| Servidor web | Puma |
| Proxy HTTP | Thruster (producao) |
| CSS | Tailwind CSS 4 |
| JS | Importmap + Stimulus + Turbo |
| Icones | Bootstrap Icons (CDN) |
| UI Components | Preline (JS + CSS) |
| Autenticacao | Devise |
| Background Jobs | Solid Queue |
| Cache | Solid Cache |
| WebSocket | Solid Cable |
| Deploy | Kamal 2 |
| Container | Docker (multi-stage) |
| CI/CD | GitHub Actions |
| Linting | RuboCop (rails-omakase) |
| Seguranca | Brakeman + Bundler Audit |

## Arquitetura

A aplicacao segue a arquitetura padrao MVC do Rails com tres camadas de layout distintas:

```
app/
  controllers/
    application_controller.rb       # Controller base; define layout por contexto
    home_controller.rb               # Pagina inicial publica
    users/
      sessions_controller.rb         # Login/logout (Devise customizado)
      passwords_controller.rb        # Recuperacao de senha (Devise customizado)
    admin/
      base_controller.rb             # BaseController admin: autenticacao + autorizacao
      dashboard_controller.rb        # Dashboard com metricas
      users_controller.rb            # CRUD de usuarios (clientes)
    dev/
      auto_logins_controller.rb      # Auto-login para dev/test (desabilitado em producao)
  models/
    user.rb                          # Autenticacao Devise; has_one :profile
    profile.rb                       # Dados do usuario; enum role: user/admin
  views/
    layouts/
      application.html.erb           # Layout publico
      devise.html.erb                # Layout para telas de autenticacao
      admin.html.erb                 # Layout admin com sidebar e header
    admin/                           # Views do painel administrativo
    users/                           # Views do Devise (sessions, passwords, mailer)
    dev/                             # Views de desenvolvimento
    shared/                          # Partials compartilhados (alerts, error_messages, sidebar)
  helpers/
    application_helper.rb            # initials_from() para avatares com iniciais
  javascript/
    controllers/                     # Stimulus controllers (dropdown, accordion)
    preline/                         # Preline UI components
```

**Fluxo de autenticacao e autorizacao:**

- O `ApplicationController` utiliza o layout `devise` para controllers do Devise e o layout `application` para o resto.
- O `Admin::BaseController` aplica `before_action :authenticate_user!` e `before_action :ensure_admin!` em todas as actions do namespace admin.
- O `after_sign_in_path_for` redireciona admins para `admin_root_path` e usuarios comuns para o comportamento padrao do Devise.
- Auto-login (`/dev/auto_login`) disponivel apenas em development e test para facilitar o desenvolvimento.

## Funcionalidades

### Autenticacao (Devise)

Login/logout com "lembrar-me" e recuperacao de senha por email. Controllers customizados em `app/controllers/users/` para sessoes e passwords, prontos para extensao.

### Controle de Acesso por Papel

Dois papeis: **Usuario** (padrao) e **Admin**. Todo controller admin herda de `Admin::BaseController` que verifica autenticacao e papel admin. Admins nao podem editar o proprio perfil pela interface admin.

### Dashboard Admin

Painel com 3 cards de estatisticas: total de clientes, quantidade de administradores e novos usuarios no mes. Rota: `/admin`.

### Gerenciamento de Usuarios (CRUD)

Listagem com busca por nome, email e papel. Criacao e edicao com perfil aninhado (nome e papel). Senha definida apenas na criacao. Resultados limitados a 100, ordenados pelo mais recente.

### Sistema de Jobs em Background

Registro configuravel de jobs com rastreamento completo de execucoes via Solid Queue:

- **JobConfig** - Define o job: nome, limite mensal de execucoes, timeout, retries, ativo/inativo
- **JobExecution** - Registra cada execucao com status (pending, running, success, failed), parametros JSON, resposta JSON e duracao
- **JobExecutionService** - Orquestra a execucao: valida configuracao, checa rate limit mensal, cria registro de execucao, dispara o job via `perform_later`
- Job de exemplo: `ClockJob` - registra o horario atual

Controles disponiveis:
- Limite mensal de execucoes (ou ilimitado se nao definido)
- Timeout em segundos (padrao: 300s)
- Maximo de retentativas (padrao: 3)
- Ativar/desativar jobs individualmente

Rotas:
- `/admin/background_jobs` - Lista jobs com execucoes mensais e taxa de sucesso. Botao para disparar execucoes manuais.
- `/admin/background_jobs/:id` - Detalhe do job com historico das ultimas 20 execucoes, barra de progresso de rate limit, estatisticas.
- `/admin/job_configs` - Lista configuracoes de jobs.
- `/admin/job_configs/:id/edit` - Edita nome de exibicao, limite mensal, timeout, retries e status ativo.

### Feature Flags (Flipper)

Criacao, ativacao, desativacao e remocao de feature flags persistidas no banco de dados. Nomes validos: letras minusculas, numeros e underscores (deve comecar com letra). Rota: `/admin/feature_flags`.

Exemplo de uso: a flag `root_animation` controla a animacao de particulas na pagina inicial. No controller:

```ruby
@root_animation = Flipper.enabled?(:root_animation)
```

Na view, o valor e passado ao Stimulus controller via `data-value`.

### Pagina Inicial com Animacoes

Hero section com animacao condicional de 20 particulas, controlada pela feature flag `root_animation` via Stimulus (`hero_animation_controller.js`). Quando desativada, a pagina renderiza sem animacao.

### Auto-Login (Dev/Test)

Pagina acessivel apenas em desenvolvimento e teste para login rapido sem senha. Lista usuarios admin com botoes de acesso rapido. Rota: `/dev/auto_login`. Em producao, retorna 404.

### Layout Admin Responsivo

Sidebar fixa (280px) com navegacao e menu hamburger para mobile. Header com dropdown de usuario (configuracao e logout). Flash messages com botao de fechar. Breadcrumbs em todas as paginas.

### Health Check

Endpoint de verificacao de saude em `/up`.

---

## Modelo de Dados

```
+-------------------+       +-------------------+
|       users       |       |     profiles      |
+-------------------+       +-------------------+
| id          (PK)  |<--+  | id          (PK)  |
| email       (UQ)  |   |  | user_id     (FK)  |--+
| encrypted_password |   |  | name              |
| reset_password_token|  |  | role     (enum)   |
| reset_password_sent_at|  |  | created_at        |
| remember_created_at|  |  | updated_at        |
| created_at        |   |  +-------------------+
| updated_at        |   |
+-------------------+   |
                        |
   User has_one :profile, dependent: :destroy
   Profile belongs_to :user
   User accepts_nested_attributes_for :profile
```

**Enum de roles (Profile):**

| Valor | Nome | Inteiro |
|---|---|---|
| `user` | Usuario | 1 (padrao) |
| `admin` | Administrador | 255 |

**Scopes do User:**

- `by_email(email)` - busca por email (LIKE case-insensitive)
- `by_name(name)` - busca por nome no profile (LIKE case-insensitive via JOIN)
- `by_role(role)` - filtra por role do profile

## Rotas

### Rotas Publicas

| Metodo | Path | Controller#Action | Descricao |
|---|---|---|---|
| GET | `/` | `home#index` | Pagina inicial |
| GET | `/up` | `rails/health#show` | Health check |

### Autenticacao (Devise)

| Metodo | Path | Controller#Action | Descricao |
|---|---|---|---|
| GET | `/users/sign_in` | `users/sessions#new` | Formulario de login |
| POST | `/users/sign_in` | `users/sessions#create` | Efetuar login |
| DELETE | `/users/sign_out` | `users/sessions#destroy` | Efetuar logout |
| GET | `/users/password/new` | `users/passwords#new` | Solicitar reset de senha |
| POST | `/users/password` | `users/passwords#create` | Enviar instrucoes de reset |
| GET | `/users/password/edit` | `users/passwords#edit` | Formulario de nova senha |
| PATCH | `/users/password` | `users/passwords#update` | Salvar nova senha |

### Painel Administrativo (requer autenticacao + role admin)

| Metodo | Path | Controller#Action | Descricao |
|---|---|---|---|
| GET | `/admin` | `admin/dashboard#index` | Dashboard com metricas |
| GET | `/admin/users` | `admin/users#index` | Listagem de clientes (com filtros) |
| GET | `/admin/users/new` | `admin/users#new` | Formulario de novo cliente |
| POST | `/admin/users` | `admin/users#create` | Criar cliente |
| GET | `/admin/users/:id` | `admin/users#show` | Detalhes do cliente |
| GET | `/admin/users/:id/edit` | `admin/users#edit` | Editar cliente |
| PATCH | `/admin/users/:id` | `admin/users#update` | Atualizar cliente |

**Filtros disponiveis na listagem de usuarios:** `name`, `email`, `role` (via query params).

### Desenvolvimento (apenas dev/test)

| Metodo | Path | Controller#Action | Descricao |
|---|---|---|---|
| GET | `/dev/auto_login` | `dev/auto_logins#new` | Formulario de auto-login |
| POST | `/dev/auto_login` | `dev/auto_logins#create` | Executar auto-login |

## Instalacao e Execucao

### Requisitos

- Ruby 3.4.3
- SQLite3
- Node.js (para Tailwind CSS)

### Setup rapido

```bash
# Clonar o repositorio
git clone <url-do-repo> && cd base-project

# Instalar dependencias e preparar o banco
bin/setup

# Para resetar o banco (opcional)
bin/setup --reset
```

O comando `bin/setup` executa: `bundle install`, `db:prepare`, limpeza de logs/tmp, e inicia o servidor.

### Execucao manual

```bash
# Instalar gems
bundle install

# Preparar banco de dados
bin/rails db:prepare

# Iniciar o servidor (com foreman: web + css + worker)
bin/dev

# Ou apenas o servidor Rails
bin/rails server
```

O `bin/dev` inicia tres processos via Foreman (conforme `Procfile.dev`):

- **web**: `bin/rails server` (porta 3000 por padrao)
- **css**: `bin/rails tailwindcss:watch` (compilacao continua do Tailwind)
- **worker**: `bin/jobs` (Solid Queue para background jobs)

### Seed

```bash
bin/rails db:seed
```

Cria um usuario admin padrao:
- Email: `admin@example.com`
- Senha: `password123`
- Role: admin

## Testes

```bash
# Executar todos os testes
bin/rails test

# Executar testes de sistema (Capybara + Selenium)
bin/rails test:system

# Executar um arquivo especifico
bin/rails test test/models/user_test.rb

# Pipeline de CI completo
bin/ci
```

O pipeline de CI (`bin/ci`) executa, em ordem:

1. `bin/setup --skip-server`
2. `bin/rubocop` (lint)
3. `bin/bundler-audit` (auditoria de seguranca das gems)
4. `bin/importmap audit` (auditoria de seguranca do JS)
5. `bin/brakeman` (analise estatica de seguranca)
6. `bin/rails test` (testes unitarios)
7. `bin/rails db:seed:replant` (valida seeds)

O GitHub Actions executa automaticamente em pushes para `main` e em pull requests com quatro jobs: `scan_ruby`, `scan_js`, `lint` e `test` + `system-test`.

## Deploy

### Docker

```bash
# Build da imagem
docker build -t base_project .

# Executar o container
docker run -d -p 80:80 \
  -e RAILS_MASTER_KEY=<valor de config/master.key> \
  --name base_project \
  base_project
```

O Dockerfile usa build multi-stage com imagem slim, jemalloc para otimizacao de memoria, e usuario nao-root para seguranca. O entrypoint executa `db:prepare` automaticamente antes de iniciar o servidor.

### Kamal

```bash
# Deploy para producao
bin/kamal deploy

# Acessos uteis (aliases configurados)
bin/kamal console    # Rails console interativo
bin/kamal shell      # Shell no container
bin/kamal logs       # Logs em tempo real
bin/kamal dbc        # Database console
```

**Configuracoes do deploy** (`config/deploy.yml`):

- Servidor web: `192.168.0.1` (ajustar para o servidor real)
- Solid Queue roda dentro do processo Puma (`SOLID_QUEUE_IN_PUMA: true`)
- Volume persistente para `/rails/storage` (banco SQLite + uploads)
- Registry: `localhost:5555` (ajustar para registry real)
- Build: arquitetura `amd64`

**Jobs recorrentes** (`config/recurring.yml`): limpeza de jobs finalizados do Solid Queue a cada hora.

## Estrutura de Banco de Dados (Multi-db)

O projeto usa SQLite3 com configuracao multi-database em producao:

| Database | Arquivo | Uso |
|---|---|---|
| primary | `storage/production.sqlite3` | Dados da aplicacao |
| cache | `storage/production_cache.sqlite3` | Solid Cache |
| queue | `storage/production_queue.sqlite3` | Solid Queue |
| cable | `storage/production_cable.sqlite3` | Solid Cable (WebSocket) |

## Configuracoes Regionais

- **Timezone**: `America/Sao_Paulo`
- **Locale padrao**: `pt-BR`
- **Locales disponiveis**: `en`, `pt-BR`

## Ferramentas de Desenvolvimento

| Ferramenta | Comando | Descricao |
|---|---|---|
| Console | `bin/rails console` | IRB com contexto Rails |
| Debug | `debugger` (no codigo) | Breakpoints com `gem debug` |
| Pry | `binding.pry` (no codigo) | Alternativa ao IRB |
| Lint | `bin/rubocop` | Verificacao de estilo |
| Seguranca | `bin/brakeman` | Analise de vulnerabilidades |
| Audit gems | `bin/bundler-audit` | Vulnerabilidades em dependencias |
| Audit JS | `bin/importmap audit` | Vulnerabilidades no JS |
