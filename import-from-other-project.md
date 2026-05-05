# Funcionalidades Reutilizáveis do IA Localiza

Análise das funcionalidades do projeto IA Localiza (`~/mv/projects/ia-localiza`) que podem ser importadas para este projeto base.

---

## Tier 1 — Copiar e usar diretamente

### 1. CI/CD Pipeline (GitHub Actions)

**O que faz:** Pipeline completo com 5 jobs paralelos: Ruby security scan, JS security audit, RuboCop lint, unit tests, system tests. Inclui Dependabot com updates semanais e runner CI local.

**Arquivos:**
- `.github/workflows/ci.yml` — Pipeline com 5 jobs paralelos
- `.github/dependabot.yml` — Updates semanais para bundler e GitHub Actions
- `config/ci.rb` — Runner CI local com setup, lint, security e test steps

**Maturidade:** Alta
**Esforço de extração:** Baixo — copiar como está, apenas ajustar nome do serviço se necessário

---

### 2. Code Quality Tools

**O que faz:** RuboCop com Rails Omakase, Brakeman para segurança, Bundler Audit para vulnerabilidades em gems, e rake task composta `quality:check`.

**Arquivos:**
- `.rubocop.yml` — Herda rubocop-rails-omakase
- `lib/tasks/quality.rake` — `bin/rails quality:check` roda todos os checks
- `config/bundler-audit.yml` — Config de ignore do audit
- `bin/brakeman`, `bin/bundler-audit`, `bin/rubocop`

**Maturidade:** Alta
**Esforço de extração:** Baixo — copiar como está

---

### 3. Deployment (Docker + Kamal)

**O que faz:** Dockerfile multi-stage com jemalloc e libvips, usuário não-root. Kamal deploy com Solid Queue no Puma, volume mounts e aliases.

**Arquivos:**
- `Dockerfile` — Multi-stage build, jemalloc, libvips, non-root user
- `config/deploy.yml` — Config Kamal deploy
- `config/recurring.yml` — Jobs recorrentes Solid Queue (ex: limpar jobs finalizados a cada hora)

**Maturidade:** Alta
**Esforço de extração:** Baixo — só mudar nome do serviço

---

### 4. Feature Flags (Flipper)

**O que faz:** Sistema de feature flags por recurso usando Flipper com backend ActiveRecord. Permite habilitar/desabilitar features granularmente. Admin UI para gerenciar flags.

**Arquivos:**
- `config/initializers/flipper.rb` — Flipper com adapter ActiveRecord
- `app/controllers/admin/feature_flags_controller.rb` — Admin UI para feature flags
- `db/migrate/20260406201157_create_flipper_tables.rb` — Migration das tabelas Flipper
- No model Business: `flipper_id` e `fancy_menus_enabled?`

**Maturidade:** Alta
**Esforço de extração:** Muito baixo — Flipper é genérico por natureza. Controller admin pode ser usado como está.

---

### 5. Background Job Orchestration System

**O que faz:** Sistema completo para gerenciar jobs configuráveis com rate limiting (mensal e por-cliente), tracking de execução, e admin UI para monitorar e disparar jobs.

**Arquivos:**
- `app/models/job_config.rb` — Config de jobs com limites mensal/per-client
- `app/models/job_execution.rb` — Tracking com state machine (pending -> running -> success/failed)
- `app/services/job_execution_service.rb` — Validação, rate limiting, criação de execução, enqueue
- `app/controllers/admin/background_jobs_controller.rb` — Admin UI para jobs
- `app/controllers/admin/job_configs_controller.rb` — CRUD de config de jobs
- `db/migrate/20260324034357_create_job_configs.rb`
- `db/migrate/20260324034400_create_job_executions.rb`

**Maturidade:** Alta — error handling, rate limiting, execution tracking, admin UI
**Esforço de extração:** Muito baixo — totalmente domain-agnostic. Job names e params configurados via DB.

---

### 6. Concerns (Modules extraíveis)

#### Sluggable
- `app/models/concerns/sluggable.rb`
- Auto-gera slugs URL-friendly a partir do campo name
- Valida uniqueness
- Override `to_param`
- Usado por: Business, Category, City, DynamicMenu

#### ImageValidatable
- `app/models/concerns/image_validatable.rb`
- Validação configurável de tipo e tamanho de imagem
- DSL class-level: `image_max_size_mb(10)`

**Esforço de extração:** Muito baixo — copiar concern e incluir nos models

---

### 7. Stimulus Controllers (27 total, 12 genéricos)

**O que faz:** Biblioteca de controllers Stimulus bem documentados cobrindo patterns comuns de UI.

**Controllers genéricos (copiar como está):**
- `accordion_controller.js` — Seções expansíveis com localStorage persistence e URL auto-detection
- `autocomplete_controller.js` — Busca com debounce, navegação por teclado, resultados AJAX
- `character_counter_controller.js` — Contagem de caracteres em tempo real com feedback de cor
- `conditional_field_controller.js` — Show/hide campos baseado em select value
- `counter_animation_controller.js` — Animação de contagem numérica ao scroll
- `dropdown_controller.js` — Toggle menus com click-outside e Escape para fechar
- `lightbox_controller.js` — Galeria de fotos com navegação por teclado (arrows, Escape)
- `nested_form_controller.js` — Campos aninhados dinâmicos (add/remove)
- `scroll_reveal_controller.js` — Animação reveal com IntersectionObserver (respects reduced-motion)
- `section_reorder_controller.js` — Reordenar seções com up/down
- `tabs_controller.js` — Tab switching com active/inactive CSS classes
- `section_conditional_field_controller.js` — Visibilidade condicional em seções dinâmicas

**Controllers domain-adjacent (reutilizar como padrão de implementação):**
- `photo_upload_controller.js` — Upload drag-and-drop com validação
- `menu_filter_controller.js`, `business_filter_controller.js`, `business_search_controller.js`
- `color_preview_controller.js`, `icon_preview_controller.js`, `logo_preview_controller.js`, `theme_preview_controller.js`
- `fancy_menu_controller.js`, `category_filter_controller.js`, `client_filter_controller.js`
- `internal_links_controller.js`

**Maturidade:** Alta — JSDoc completo, event cleanup no disconnect
**Esforço de extração:** Muito baixo para os genéricos

---

### 8. CKEditor 5 Integration

**O que faz:** CKEditor 5 completo com preset custom (sem menubar), upload de imagem via Active Storage, idioma Português, opções de heading e configuração de links.

**Arquivos:**
- `config/initializers/ckeditor.rb` — Config completa do CKEditor
- `app/controllers/admin/uploads_controller.rb` — Endpoint de upload
- `app/helpers/application_helper.rb` — `sanitize_ckeditor_content` helper

**Maturidade:** Alta
**Esforço de extração:** Muito baixo — copiar config

---

### 9. Tailwind CSS Setup

**O que faz:** Tailwind CSS 4 com tema custom (Google Fonts, CSS variables para theming), temas claro/escuro/brand, e componentes organizados.

**Arquivos:**
- `app/assets/tailwind/application.css` — Entry principal com fonts, theme imports, component imports
- `app/assets/tailwind/themes/` — Light, dark e brand themes
- `app/assets/tailwind/components/` — Card, header, footer, hero, menu, scrollbar

**Maturidade:** Alta
**Esforço de extração:** Baixo — copiar estrutura de temas e componentes, excluir menu themes (domain-specific)

---

### 10. Development Tooling

**O que faz:** Auto-login dev/test, SQLite Dashboard para inspeção do banco, Pry para debug, Faker para seeds.

**Arquivos:**
- `app/controllers/dev/auto_logins_controller.rb` — Auto-login dev/test only
- `config/initializers/sqlite_dashboard.rb` — Browser do SQLite
- `lib/tasks/db_full_reset.rake` — Reset completo do DB com queue setup

**Maturidade:** Alta — auto-login propriamente gated a dev/test
**Esforço de extração:** Muito baixo

---

### 11. Test Infrastructure

**O que faz:** Setup completo com Minitest fixtures, VCR para HTTP stubbing, system tests com Chrome headless, cleanup pós-teste.

**Arquivos:**
- `test/test_helper.rb` — Config VCR com API key filtering, parallel test execution, post-test cleanup
- `test/application_system_test_case.rb` — Base de system test com Devise integration helpers
- `test/fixtures/` — 22 fixture files

**Maturidade:** Alta — VCR com filtering de dados sensíveis
**Esforço de extração:** Baixo — copiar test_helper e application_system_test_case

---

## Tier 2 — Adaptar com esforço moderado

### 12. Authentication & Authorization System

**O que faz:** Devise com sistema de roles via Profile (admin, business_owner, user), controllers base por namespace com scoped access, e impersonação de admin via Pretender.

**Arquivos:**
- `app/models/user.rb` — Devise: database_authenticatable, recoverable, rememberable, validatable
- `app/models/profile.rb` — Enum roles: business_owner (0), user (1), admin (255)
- `config/initializers/devise.rb` — Hotwire/Turbo compatible status codes
- `app/controllers/admin/base_controller.rb` — Access admin-only, impersonation-aware
- `app/controllers/owner/base_owner_controller.rb` — Owner/admin access, business ownership verification
- `app/controllers/admin/impersonation_controller.rb` — Start/stop impersonation
- `app/controllers/application_controller.rb` — Layout selection, role-based redirect, impersonation helpers

**Adaptação necessária:** Renomear roles/namespaces conforme o domínio. O pattern de BaseAdminController e BaseOwnerController é genérico.
**Maturidade:** Alta — trata Hotwire/Turbo status codes, layout switching, role-based redirects, impersonation

---

### 13. Admin Panel Layout

**O que faz:** Dashboard admin completo com sidebar responsiva, banner de impersonação, navegação accordion com localStorage persistence, search bar.

**Arquivos:**
- `app/views/layouts/admin.html.erb` — Layout admin completo com sidebar, header, impersonation banner, mobile overlay
- `app/views/shared/admin/_sidebar_navigation.html.erb` — Nav com accordion, role-aware sections
- `app/views/layouts/_alerts.html.erb` — Flash message rendering

**Adaptação necessária:** Trocar links de navegação específicos do domínio
**Maturidade:** Alta — mobile-responsive, Stimulus accordion com localStorage

---

### 14. AI::ChatService

**O que faz:** API fluente para AI chat completions com templates YAML, interpolação de variáveis, retry logic, error handling. Erros tipados (AuthenticationError, RateLimitError, TimeoutError).

**Arquivos:**
- `app/services/ai/chat_service.rb` — 365 lines, builder pattern fluente
- `lib/ai_templates/business_description.yml` — Exemplo de template
- `lib/ai_templates/category_suggestion.yml` — Exemplo de template
- `lib/examples/ai_chat_service_usage_examples.rb` — Exemplos de uso

**Adaptação necessária:** Trocar templates e endpoint da API
**Maturidade:** Alta — excelente error handling, retry com exponential backoff, truncation em word boundaries

---

### 15. SEO Infrastructure

**O que faz:** Meta tags completas, JSON-LD structured data, Open Graph, Twitter Cards, canonical URLs, endpoints JSON com structured data para AI agents.

**Arquivos:**
- `app/views/layouts/application.html.erb` — Meta tags globais, OG tags, Twitter Cards, JSON-LD Organization
- `app/helpers/application_helper.rb` — `json_ld_tag` helper
- `app/models/business.rb` — `to_schema_org` e `to_schema_org_with_reviews`
- `app/controllers/businesses_controller.rb` — JSON endpoint com structured data

**Adaptação necessária:** Trocar tipos schema.org específicos do domínio
**Maturidade:** Alta — JSON-LD bem estruturado, meta tags completas

---

### 16. Multi-Layout System

**O que faz:** Seleção dinâmica de layout baseada no contexto do controller (application, admin, devise, menus/simple_menu).

**Arquivos:**
- `app/controllers/application_controller.rb` (método `determine_layout`)
- `app/views/layouts/application.html.erb` — Layout público
- `app/views/layouts/admin.html.erb` — Layout admin/owner
- `app/views/layouts/devise.html.erb` — Layout auth
- `app/views/layouts/menus/simple_menu.html.erb` — Layout display

**Adaptação necessária:** Adicionar/remover layouts conforme domínio
**Maturidade:** Alta

---

### 17. Turbo Stream Inline Editing Pattern

**O que faz:** Updates em tempo real sem reload para CRUD de recursos aninhados com pattern edit_in_place + cancel_edit.

**Arquivos:**
- `app/views/owner/contacts/*.turbo_stream.erb` — 5 templates para contact CRUD
- `app/views/owner/business_photos/*.turbo_stream.erb` — 6 templates
- `app/views/owner/menu_categories/*.turbo_stream.erb` — 4 templates
- `app/views/owner/menu_items/*.turbo_stream.erb` — 2 templates
- `app/views/admin/businesses/toggle_featured.turbo_stream.erb`
- `app/views/admin/posts/toggle_published.turbo_stream.erb`

**Adaptação necessária:** Aplicar pattern a novos recursos
**Maturidade:** Alta — pattern completo de inline edit/cancel

---

### 18. Photo Upload com Drag-and-Drop

**O que faz:** Upload de fotos com drag-and-drop, validação client-side (tipo/tamanho/quantidade), Active Storage com variantes (thumbnail, medium, large), upload de logo com preview.

**Arquivos:**
- `app/models/business_photo.rb` — Variantes de imagem, position ordering, featured photo
- `app/models/concerns/image_validatable.rb` — Concern de validação configurável
- `app/controllers/owner/business_photos_controller.rb`
- `app/javascript/controllers/photo_upload_controller.js`

**Adaptação necessária:** Trocar model de domínio
**Maturidade:** Alta — validação, drag-and-drop, variant generation

---

### 19. QR Code Generation com Logo

**O que faz:** Gera QR codes com overlay de logo, suitable para print (1500px at 300 DPI).

**Arquivos:**
- `app/models/dynamic_menu.rb` (linhas 108-173) — QR code com logo overlay usando RQRCode + ChunkyPNG + libvips

**Adaptação necessária:** Separar do model DynamicMenu
**Maturidade:** Alta — libvips para processamento, composição de logo com padding

---

## Tier 3 — Referência de padrão de implementação

### 20. Contact System
- 22 tipos de contato com auto-formatação
- **Esforço:** Médio — o pattern de tipos com auto-format é reutilizável

### 21. Opening Hours Management
- CRUD de horários com validação
- **Esforço:** Médio — pattern reutilizável para qualquer sistema de agendamento

### 22. Dynamic Menu System
- Menu hierárquico (Menu > Category > Item) com temas via CSS variables
- **Esforço:** Médio — o sistema hierárquico e o theming são reutilizáveis para restaurantes, serviços, catálogos

### 23. Google Places API Integration
- Importação completa de dados (endereço, horários, reviews, ratings, contatos)
- **Esforço:** Médio — o pattern de job (validation, API call, transactional update, execution tracking) é reutilizável

### 24. Post/Content Management
- CMS com 5 post types e seções aninhadas (informational, list, FAQ, CTA, internal_links, featured_businesses)
- **Esforço:** Alto — muito específico, mas o pattern de nested forms com reordering é útil

### 25. Idempotent Seeds Pattern
- `db/seeds.rb` usa `find_or_create_by!` throughout
- Helper functions para criar dados complexos
- **Esforço:** Baixo — é um best practice para qualquer projeto

---

## Application Helpers Genéricos

- `json_ld_tag(data)` — Renderiza JSON-LD script tags
- `initials_from(name)` — Gera iniciais para avatar placeholders
- `sanitize_ckeditor_content(html)` — Sanitiza rich text com tags/atributos configuráveis
- `icon_color_text_class(color)` / `icon_color_bg_class(color)` — Helpers de cor Tailwind

---

## Ordem Sugerida de Importação

1. **Infraestrutura base:** CI/CD, code quality, deploy, dev tooling, test infra
2. **Auth & Admin:** Devise + roles, admin layout, feature flags
3. **UI Components:** Stimulus controllers genéricos, Tailwind setup, CKEditor
4. **Patterns:** Concerns, Turbo Stream patterns, helpers
5. **Features avançadas:** Job orchestration, AI service, SEO, photo upload, QR code
6. **Domain patterns:** Adaptar conforme necessidade do novo projeto
