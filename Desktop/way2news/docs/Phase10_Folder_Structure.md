# Phase 10 — Folder Structure
## Way2News Platform

---

## 1. Complete Repository Structure

```
way2news/
├── README.md
├── CLAUDE.md                      # AI context file
├── .claude/
│   └── settings.json
├── .env.example                   # Environment template
├── docker-compose.yml             # Local development stack
├── package.json                   # Workspace root
├── pnpm-workspace.yaml
│
├── apps/                          # Deployable applications
│   ├── user-mobile/              # Flutter consumer app
│   ├── reporter-mobile/          # Flutter reporter app
│   ├── admin-dashboard/          # React admin panel
│   └── editor-dashboard/         # React editor panel
│
├── packages/                      # Shared libraries
│   ├── backend/                  # NestJS backend (modular monolith)
│   ├── shared/                   # Shared types, utilities, constants
│   ├── ai-models/                # Ollama model configs & prompt templates
│   └── ui-kit/                   # Shared Flutter widgets (if used)
│
├── docs/                          # Documentation
│   ├── Phase1_Product_Requirements_Document.md
│   ├── Phase2_Information_Architecture.md
│   ├── Phase3_User_Flows.md
│   ├── Phase4_UX_Wireframes.md
│   ├── Phase5_Design_System.md
│   ├── Phase6_Flutter_Component_Tree.md
│   ├── Phase7_Backend_Architecture.md
│   ├── Phase8_Database_Design.md
│   ├── Phase9_REST_APIs.md
│   ├── Phase10_Folder_Structure.md
│   └── Phase11_Implementation_Roadmap.md
│
├── infra/                         # Infrastructure as Code
│   ├── docker/
│   │   ├── Dockerfile.backend
│   │   ├── Dockerfile.admin
│   │   └── Dockerfile.editor
│   ├── k8s/
│   │   ├── namespace.yaml
│   │   ├── configmap.yaml
│   │   ├── secrets.yaml
│   │   ├── deployment.backend.yaml
│   │   ├── service.backend.yaml
│   │   ├── ingress.yaml
│   │   └── hpa.yaml
│   └── terraform/
│       ├── main.tf
│       ├── variables.tf
│       ├── outputs.tf
│       ├── postgres.tf
│       ├── redis.tf
│       ├── opensearch.tf
│       └── cloudflare.tf
│
├── scripts/                       # Build, deploy, and utility scripts
│   ├── setup.sh
│   ├── migrate.sh
│   ├── deploy.sh
│   ├── seed-data.sh
│   └── health-check.sh
│
├── test/                          # Integration and E2E tests
│   ├── e2e/
│   │   ├── auth.spec.ts
│   │   ├── feed.spec.ts
│   │   ├── articles.spec.ts
│   │   └── notifications.spec.ts
│   └── integration/
│       ├── article-workflow.spec.ts
│       └── notification-delivery.spec.ts
│
└── .github/                       # CI/CD
    └── workflows/
        ├── backend-ci.yml
        ├── user-mobile-ci.yml
        ├── reporter-mobile-ci.yml
        ├── admin-dashboard-ci.yml
        └── deploy-prod.yml
```

---

## 2. Backend (NestJS)

```
packages/backend/
├── package.json
├── tsconfig.json
├── nest-cli.json
├── src/
│   ├── main.ts                    # Bootstrap
│   ├── app.module.ts
│   ├── app.controller.ts
│   ├── app.service.ts
│   ├── app.config.ts              # Global config (env validation)
│   ├── common/                    # Shared utilities
│   │   ├── constants/
│   │   │   ├── roles.enum.ts
│   │   │   ├── article-status.enum.ts
│   │   │   ├── notification-type.enum.ts
│   │   │   └── media-type.enum.ts
│   │   ├── decorators/
│   │   │   ├── current-user.decorator.ts
│   │   │   ├── roles.decorator.ts
│   │   │   └── public.decorator.ts
│   │   ├── guards/
│   │   │   ├── jwt-auth.guard.ts
│   │   │   ├── rbac.guard.ts
│   │   │   └── rate-limit.guard.ts
│   │   ├── interceptors/
│   │   │   ├── transform.interceptor.ts
│   │   │   ├── logging.interceptor.ts
│   │   │   └── timeout.interceptor.ts
│   │   ├── filters/
│   │   │   ├── http-exception.filter.ts
│   │   │   └── validation-exception.filter.ts
│   │   ├── pipes/
│   │   │   ├── parse-uuid.pipe.ts
│   │   │   └── validation.pipe.ts
│   │   └── utils/
│   │       ├── logger.service.ts
│   │       ├── cache.service.ts
│   │       └── event-emitter.service.ts
│   │
│   ├── modules/
│   │   ├── auth/
│   │   │   ├── auth.module.ts
│   │   │   ├── auth.controller.ts
│   │   │   ├── auth.service.ts
│   │   │   ├── strategies/
│   │   │   │   ├── jwt.strategy.ts
│   │   │   │   └── refresh.strategy.ts
│   │   │   ├── guards/
│   │   │   │   ├── jwt-auth.guard.ts
│   │   │   │   └── jwt-refresh.guard.ts
│   │   │   ├── entities/
│   │   │   │   ├── otp.entity.ts
│   │   │   │   └── device-session.entity.ts
│   │   │   ├── repositories/
│   │   │   │   ├── otp.repository.ts
│   │   │   │   └── device-session.repository.ts
│   │   │   ├── dto/
│   │   │   │   ├── send-otp.dto.ts
│   │   │   │   ├── verify-otp.dto.ts
│   │   │   │   └── refresh-token.dto.ts
│   │   │   └── providers/
│   │   │       └── otp.provider.ts
│   │   │
│   │   ├── articles/
│   │   │   ├── articles.module.ts
│   │   │   ├── articles.controller.ts
│   │   │   ├── articles.service.ts
│   │   │   ├── dto/
│   │   │   │   ├── create-article.dto.ts
│   │   │   │   ├── update-article.dto.ts
│   │   │   │   ├── publish-article.dto.ts
│   │   │   │   ├── article-query.dto.ts
│   │   │   │   └── article-response.dto.ts
│   │   │   ├── entities/
│   │   │   │   ├── article.entity.ts
│   │   │   │   ├── article-tag.entity.ts
│   │   │   │   └── article-version.entity.ts
│   │   │   ├── repositories/
│   │   │   │   └── articles.repository.ts
│   │   │   └── state-machine/
│   │   │       └── article-state-machine.ts
│   │   │
│   │   ├── reporters/
│   │   │   ├── reporters.module.ts
│   │   │   ├── reporters.controller.ts
│   │   │   ├── reporters.service.ts
│   │   │   ├── entities/
│   │   │   │   └── reporter.entity.ts
│   │   │   └── dto/
│   │   │       ├── create-reporter.dto.ts
│   │   │       └── reporter-response.dto.ts
│   │   │
│   │   ├── editors/
│   │   │   ├── editors.module.ts
│   │   │   ├── editors.controller.ts
│   │   │   ├── editors.service.ts
│   │   │   └── dto/
│   │   │       └── editor-response.dto.ts
│   │   │
│   │   ├── categories/
│   │   │   ├── categories.module.ts
│   │   │   ├── categories.controller.ts
│   │   │   ├── categories.service.ts
│   │   │   ├── entities/
│   │   │   │   ├── category.entity.ts
│   │   │   │   ├── district.entity.ts
│   │   │   │   └── state.entity.ts
│   │   │   │       └── language.entity.ts
│   │   │   └── dto/
│   │   │       ├── category-response.dto.ts
│   │   │       └── district-response.dto.ts
│   │   │
│   │   ├── users/
│   │   │   ├── users.module.ts
│   │   │   ├── users.controller.ts
│   │   │   ├── users.service.ts
│   │   │   ├── entities/
│   │   │   │   └── user.entity.ts
│   │   │   └── dto/
│   │   │       ├── user-response.dto.ts
│   │   │       └── update-preferences.dto.ts
│   │   │
│   │   ├── media/
│   │   │   ├── media.module.ts
│   │   │   ├── media.controller.ts
│   │   │   ├── media.service.ts
│   │   │   ├── entities/
│   │   │   │   ├── media.entity.ts
│   │   │   │   └── article-media.entity.ts
│   │   │   └── providers/
│   │   │       └── r2.storage.provider.ts
│   │   │
│   │   ├── feed/
│   │   │   ├── feed.module.ts
│   │   │   ├── feed.controller.ts
│   │   │   ├── feed.service.ts
│   │   │   └── personalization.service.ts
│   │   │
│   │   ├── search/
│   │   │   ├── search.module.ts
│   │   │   ├── search.controller.ts
│   │   │   ├── search.service.ts
│   │   │   ├── indexer/
│   │   │   │   └── article-indexer.service.ts
│   │   │   └── dto/
│   │   │       └── search-query.dto.ts
│   │   │
│   │   ├── notifications/
│   │   │   ├── notifications.module.ts
│   │   │   ├── notifications.controller.ts
│   │   │   ├── notifications.service.ts
│   │   │   ├── processors/
│   │   │   │   └── notification.processor.ts
│   │   │   ├── providers/
│   │   │   │   ├── notification.provider.ts
│   │   │   │   ├── fcm.provider.ts
│   │   │   │   ├── sms.provider.ts
│   │   │   │   └── email.provider.ts
│   │   │   ├── entities/
│   │   │   │   ├── notification.entity.ts
│   │   │   │   ├── notification-topic.entity.ts
│   │   │   │   ├── notification-delivery.entity.ts
│   │   │   │   └── notification-read.entity.ts
│   │   │   └── scheduling/
│   │   │       └── scheduled.service.ts
│   │   │
│   │   ├── comments/
│   │   │   ├── comments.module.ts
│   │   │   ├── comments.controller.ts
│   │   │   ├── comments.service.ts
│   │   │   ├── entities/
│   │   │   │   └── comment.entity.ts
│   │   │   └── moderation/
│   │   │       └── ai-moderation.service.ts
│   │   │
│   │   ├── bookmarks/
│   │   │   ├── bookmarks.module.ts
│   │   │   ├── bookmarks.controller.ts
│   │   │   └── bookmarks.service.ts
│   │   │
│   │   ├── analytics/
│   │   │   ├── analytics.module.ts
│   │   │   ├── analytics.controller.ts
│   │   │   ├── analytics.service.ts
│   │   │   ├── events/
│   │   │   │   ├── article-viewed.event.ts
│   │   │   │   └── article-shared.event.ts
│   │   │   └── aggregators/
│   │   │       └── daily-aggregator.service.ts
│   │   │
│   │   ├── ai/
│   │   │   ├── ai.module.ts
│   │   │   ├── ai.controller.ts
│   │   │   ├── ai.service.ts
│   │   │   ├── ollama/
│   │   │   │   ├── ollama.client.ts
│   │   │   │   └── ollama.module.ts
│   │   │   ├── prompts/
│   │   │   │   ├── grammar.prompt.ts
│   │   │   │   ├── summary.prompt.ts
│   │   │   │   ├── tags.prompt.ts
│   │   │   │   └── categories.prompt.ts
│   │   │   └── cache/
│   │   │       └── ai-cache.service.ts
│   │   │
│   │   ├── recommendations/
│   │   │   ├── recommendations.module.ts
│   │   │   ├── recommendations.service.ts
│   │   │   └── algorithms/
│   │   │       ├── collaborative-filter.ts
│   │   │       └── content-based-filter.ts
│   │   │
│   │   ├── ads/
│   │   │   ├── ads.module.ts
│   │   │   ├── ads.controller.ts
│   │   │   ├── ads.service.ts
│   │   │   └── entities/
│   │   │       └── advertisement.entity.ts
│   │   │
│   │   ├── moderation/
│   │   │   ├── moderation.module.ts
│   │   │   ├── moderation.service.ts
│   │   │   ├── comment-moderation.pipeline.ts
│   │   │   └── image-moderation.service.ts
│   │   │
│   │   ├── localization/
│   │   │   ├── localization.module.ts
│   │   │   ├── translation.service.ts
│   │   │   └── translations/
│   │   │       ├── en.json
│   │   │       ├── te.json
│   │   │       ├── ta.json
│   │   │       ├── kn.json
│   │   │       └── ml.json
│   │   │
│   │   └── audit/
│   │       ├── audit.module.ts
│   │       ├── audit.service.ts
│   │       ├── audit.interceptor.ts
│   │       └── entities/
│   │           └── audit-log.entity.ts
│   │
│   ├── migrations/                # Database migrations
│   │   ├── 20260101000001-create-states-table.ts
│   │   ├── 20260101000002-create-districts-table.ts
│   │   ├── 20260101000003-create-languages-table.ts
│   │   ├── 20260101000004-create-users-table.ts
│   │   ├── 20260101000005-create-reporters-table.ts
│   │   ├── 20260101000006-create-editors-table.ts
│   │   ├── 20260101000007-create-categories-table.ts
│   │   ├── 20260101000008-create-articles-table.ts
│   │   ├── 20260101000009-create-media-table.ts
│   │   ├── 20260101000010-create-comments-table.ts
│   │   ├── 20260101000011-create-notifications-table.ts
│   │   ├── 20260101000012-create-audit-logs-table.ts
│   │   ├── 20260101000013-create-ads-table.ts
│   │   └── 20260101000014-create-settings-table.ts
│   │
│   └── test/                       # Module tests
│       ├── auth/
│       ├── articles/
│       ├── notifications/
│       └── ...
│
├── test/                           # Integration tests
│   ├── e2e/
│   │   ├── auth.e2e-spec.ts
│   │   ├── articles.e2e-spec.ts
│   │   ├── feed.e2e-spec.ts
│   │   └── notifications.e2e-spec.ts
│   └── integration/
│       ├── article-workflow.integration.ts
│       └── notification-delivery.integration.ts
│
├── package.json
├── tsconfig.json
├── nest-cli.json
├── .env.example
└── README.md
```

---

## 3. User Mobile App (Flutter)

```
apps/user-mobile/
├── .env.example
├── pubspec.yaml
├── lib/
│   ├── main.dart
│   │
│   ├── core/
│   │   ├── app.dart                  # MaterialApp setup
│   │   ├── theme.dart                # Light + Dark theme
│   │   ├── router.dart               # GoRouter config
│   │   ├── config/
│   │   │   ├── env.dart              # Environment variables
│   │   │   └── app_config.dart
│   │   └── services/
│   │       ├── api/
│   │       │   ├── api_client.dart   # Dio client
│   │       │   ├── interceptors/
│   │       │   │   ├── auth_interceptor.dart
│   │       │   │   ├── refresh_interceptor.dart
│   │       │   │   └── logging_interceptor.dart
│   │       │   └── endpoints.dart    # API URL constants
│   │       ├── storage/
│   │       │   ├── local_storage.dart
│   │       │   ├── secure_storage.dart
│   │       │   └── sqlite/
│   │       │       ├── database.dart
│   │       │       └── repositories/
│   │       │           ├── feed_local.repository.dart
│   │       │           ├── drafts_local.repository.dart
│   │       │           └── preferences_local.repository.dart
│   │       ├── notification/
│   │       │   ├── notification_service.dart
│   │       │   └── push_handler.dart
│   │       └── location/
│   │           ├── location_service.dart
│   │           └── geocoding_service.dart
│   │
│   ├── features/
│   │   ├── auth/
│   │   │   ├── data/
│   │   │   │   ├── models/user.model.dart
│   │   │   │   ├── models/login_request.model.dart
│   │   │   │   ├── models/login_response.model.dart
│   │   │   │   ├── models/preferences.model.dart
│   │   │   │   ├── repositories/
│   │   │   │   │   ├── auth.remote.repository.dart
│   │   │   │   │   └── auth.local.repository.dart
│   │   │   │   └── datasources/
│   │   │   │       ├── auth_remote_datasource.dart
│   │   │   │       └── auth_local_datasource.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/
│   │   │   │   │   ├── user.entity.dart
│   │   │   │   │   └── preferences.entity.dart
│   │   │   │   └── usecases/
│   │   │   │       ├── login.usecase.dart
│   │   │   │       ├── logout.usecase.dart
│   │   │   │       └── update_preferences.usecase.dart
│   │   │   └── presentation/
│   │   │       ├── bloc/
│   │   │       │   ├── auth_bloc.dart
│   │   │       │   ├── auth_event.dart
│   │   │       │   └── auth_state.dart
│   │   │       ├── screens/
│   │   │       │   ├── login_screen.dart
│   │   │       │   └── onboarding_screen.dart
│   │   │       └── widgets/
│   │   │           ├── otp_input.dart
│   │   │           └── phone_input.dart
│   │   │
│   │   ├── home/
│   │   │   ├── data/
│   │   │   │   ├── models/article.model.dart
│   │   │   │   ├── models/feed_response.model.dart
│   │   │   │   ├── repositories/
│   │   │   │   │   ├── feed.remote.repository.dart
│   │   │   │   │   └── feed.local.repository.dart
│   │   │   │   └── datasources/
│   │   │   │       └── feed_remote_datasource.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/
│   │   │   │   │   └── article.entity.dart
│   │   │   │   └── usecases/
│   │   │   │       ├── load_feed.usecase.dart
│   │   │   │       └── load_more_feed.usecase.dart
│   │   │   └── presentation/
│   │   │       ├── bloc/
│   │   │       │   ├── feed_bloc.dart
│   │   │       │   ├── feed_event.dart
│   │   │       │   └── feed_state.dart
│   │   │       ├── screens/
│   │   │       │   └── home_screen.dart
│   │   │       └── widgets/
│   │   │           ├── article_card.dart
│   │   │           ├── skeleton_card.dart
│   │   │           ├── breaking_banner.dart
│   │   │           ├── category_tab.dart
│   │   │           └── category_tab_row.dart
│   │   │
│   │   ├── article/
│   │   │   ├── data/
│   │   │   │   ├── models/
│   │   │   │   └── repositories/
│   │   │   ├── domain/
│   │   │   │   └── usecases/
│   │   │   └── presentation/
│   │   │       ├── bloc/
│   │   │       │   ├── article_bloc.dart
│   │   │       │   └── article_state.dart
│   │   │       ├── screens/
│   │   │       │   └── article_detail_screen.dart
│   │   │       └── widgets/
│   │   │           ├── hero_image.dart
│   │   │           ├── article_body.dart
│   │   │           ├── related_articles.dart
│   │   │           ├── comments_section.dart
│   │   │           └── sticky_action_bar.dart
│   │   │
│   │   ├── search/
│   │   │   ├── data/
│   │   │   │   ├── models/
│   │   │   │   └── repositories/
│   │   │   ├── domain/
│   │   │   │   └── usecases/
│   │   │   └── presentation/
│   │   │       ├── bloc/
│   │   │       │   └── search_bloc.dart
│   │   │       ├── screens/
│   │   │       │   └── search_screen.dart
│   │   │       └── widgets/
│   │   │           ├── search_bar.dart
│   │   │           ├── search_filters.dart
│   │   │           └── search_results.dart
│   │   │
│   │   ├── bookmarks/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   │       ├── bloc/
│   │   │       │   └── bookmarks_bloc.dart
│   │   │       └── screens/
│   │   │           └── bookmarks_screen.dart
│   │   │
│   │   └── profile/
│   │       ├── data/
│   │       ├── domain/
│   │       └── presentation/
│   │           ├── bloc/
│   │           │   └── profile_bloc.dart
│   │           └── screens/
│   │               └── profile_screen.dart
│   │
│   ├── shared/
│   │   ├── widgets/
│   │   │   ├── article_card.dart
│   │   │   ├── category_badge.dart
│   │   │   ├── breaking_banner.dart
│   │   │   ├── category_tab.dart
│   │   │   ├── skeleton_card.dart
│   │   │   ├── loading_indicator.dart
│   │   │   ├── error_state.dart
│   │   │   ├── empty_state.dart
│   │   │   ├── pull_to_refresh.dart
│   │   │   ├── time_ago.dart
│   │   │   ├── location_tag.dart
│   │   │   ├── avatar.dart
│   │   │   ├── bottom_nav_bar.dart
│   │   │   ├── notification_badge.dart
│   │   │   ├── comment_tile.dart
│   │   │   ├── bookmark_card.dart
│   │   │   └── media_thumbnail.dart
│   │   ├── constants/
│   │   │   ├── colors.dart
│   │   │   ├── typography.dart
│   │   │   ├── spacing.dart
│   │   │   ├── assets.dart
│   │   │   └── routes.dart
│   │   └── extensions/
│   │       ├── string_extensions.dart
│   │       ├── date_extensions.dart
│   │       └── num_extensions.dart
│   │
│   └── l10n/                       # Localization
│       ├── app_en.arb
│       ├── app_te.arb
│       ├── app_ta.arb
│       ├── app_kn.arb
│       ├── app_ml.arb
│       └── localizations.dart
│
├── assets/
│   ├── images/
│   ├── fonts/
│   │   ├── DM_Sans/
│   │   ├── NotoSansTelugu/
│   │   ├── NotoSansTamil/
│   │   ├── NotoSansKannada/
│   │   └── NotoSansMalayalam/
│   └── icons/
│
├── test/
│   ├── unit/
│   ├── widget/
│   └── integration/
│
└── android/                        # Native Android files
ios/                               # Native iOS files
web/                               # Web support
macos/                             # macOS support
linux/                             # Linux support
windows/                           # Windows support
```

---

## 4. Reporter Mobile App (Flutter)

```
apps/reporter-mobile/
├── .env.example
├── pubspec.yaml
├── lib/
│   ├── main.dart
│   ├── core/
│   │   ├── app.dart
│   │   ├── theme.dart
│   │   ├── router.dart
│   │   └── services/
│   │       ├── api/              # Same pattern as user-mobile
│   │       ├── storage/
│   │       │   └── sqlite/
│   │       │       ├── database.dart
│   │       │       └── repositories/
│   │       │           └── drafts_local.repository.dart
│   │       ├── media/
│   │       │   ├── media_upload.service.dart
│   │       │   ├── image_compressor.dart
│   │       │   └── video_processor.dart
│   │       └── location/
│   │           └── location.service.dart
│   │
│   ├── features/
│   │   ├── auth/                 # Same pattern
│   │   ├── dashboard/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   │       ├── bloc/
│   │   │       │   └── dashboard_bloc.dart
│   │   │       └── screens/
│   │   │           └── dashboard_screen.dart
│   │   ├── article-editor/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   │       ├── bloc/
│   │   │       │   └── article_editor_bloc.dart
│   │   │       └── screens/
│   │   │           └── article_editor_screen.dart
│   │   │               ├── headline_field.dart
│   │   │               ├── content_editor.dart
│   │   │               ├── media_upload_section.dart
│   │   │               ├── ai_assistance_panel.dart
│   │   │               │   ├── grammar_check_card.dart
│   │   │               │   ├── summary_card.dart
│   │   │               │   ├── tags_card.dart
│   │   │               │   └── category_card.dart
│   │   │               └── location_section.dart
│   │   └── analytics/
│   │       ├── data/
│   │       ├── domain/
│   │       └── presentation/
│   │           ├── bloc/
│   │           │   └── analytics_bloc.dart
│   │           └── screens/
│   │               └── analytics_screen.dart
│   │
│   └── shared/                  # Shared widgets + constants
│       ├── widgets/
│       │   ├── media_gallery.dart
│       │   ├── assignment_card.dart
│       │   ├── status_badge.dart
│       │   └── earnings_card.dart
│       └── constants/
│           ├── colors.dart
│           ├── typography.dart
│           └── spacing.dart
│
├── assets/
│   ├── images/
│   └── icons/
│
└── test/
```

---

## 5. Admin/Editor Dashboards (React + Vite + TailwindCSS)

```
apps/admin-dashboard/
├── index.html
├── package.json
├── vite.config.ts
├── tailwind.config.ts
├── postcss.config.js
├── tsconfig.json
├── src/
│   ├── main.tsx
│   ├── App.tsx
│   ├── AppRouter.tsx
│   │
│   ├── components/
│   │   ├── layout/
│   │   │   ├── Sidebar.tsx
│   │   │   ├── Header.tsx
│   │   │   ├── Layout.tsx
│   │   │   └── MobileNav.tsx
│   │   ├── common/
│   │   │   ├── Button.tsx
│   │   │   ├── Modal.tsx
│   │   │   ├── Table.tsx
│   │   │   ├── Pagination.tsx
│   │   │   ├── Badge.tsx
│   │   │   ├── SearchInput.tsx
│   │   │   ├── DateRangePicker.tsx
│   │   │   ├── Dropdown.tsx
│   │   │   ├── Tabs.tsx
│   │   │   ├── StatCard.tsx
│   │   │   ├── Chart.tsx
│   │   │   └── LoadingSpinner.tsx
│   │   └── admin/
│   │       ├── ArticleTable.tsx
│   │       ├── ArticleRow.tsx
│   │       ├── ReviewActions.tsx
│   │       ├── ImageCropper.tsx
│   │       ├── ScheduleDialog.tsx
│   │       ├── RejectDialog.tsx
│   │       └── BulkActions.tsx
│   │
│   ├── pages/
│   │   ├── LoginPage.tsx
│   │   ├── DashboardPage.tsx
│   │   ├── ReviewQueuePage.tsx
│   │   ├── ArticleReviewModal.tsx
│   │   ├── AnalyticsPage.tsx
│   │   ├── UserManagementPage.tsx
│   │   ├── ReporterManagementPage.tsx
│   │   ├── CategoryManagementPage.tsx
│   │   ├── DistrictManagementPage.tsx
│   │   ├── AdvertisementPage.tsx
│   │   ├── AuditLogsPage.tsx
│   │   └── SettingsPage.tsx
│   │
│   ├── hooks/
│   │   ├── useAuth.ts
│   │   ├── useApi.ts
│   │   ├── useInfiniteQuery.ts
│   │   └── useDebounce.ts
│   │
│   ├── services/
│   │   ├── api/
│   │   │   ├── apiClient.ts
│   │   │   └── interceptors/
│   │   ├── auth.service.ts
│   │   ├── articles.service.ts
│   │   ├── reporters.service.ts
│   │   ├── analytics.service.ts
│   │   └── notifications.service.ts
│   │
│   ├── store/
│   │   ├── auth.slice.ts
│   │   ├── articles.slice.ts
│   │   ├── ui.slice.ts
│   │   └── store.ts
│   │
│   ├── types/
│   │   ├── article.types.ts
│   │   ├── user.types.ts
│   │   └── api.types.ts
│   │
│   └── utils/
│       ├── format.ts
│       ├── validators.ts
│       └── constants.ts
│
├── public/
│   ├── favicon.ico
│   └── images/
│
└── tests/
    ├── unit/
    └── integration/
```

---

## 6. Shared Package

```
packages/shared/
├── package.json
├── tsconfig.json
├── src/
│   ├── types/
│   │   ├── article.types.ts
│   │   ├── user.types.ts
│   │   ├── reporter.types.ts
│   │   ├── editor.types.ts
│   │   ├── notification.types.ts
│   │   ├── media.types.ts
│   │   ├── comment.types.ts
│   │   ├── category.types.ts
│   │   ├── district.types.ts
│   │   ├── analytics.types.ts
│   │   ├── ai.types.ts
│   │   ├── bookmarks.types.ts
│   │   └── api.types.ts
│   │
│   ├── constants/
│   │   ├── article-status.enum.ts
│   │   ├── user-role.enum.ts
│   │   ├── notification-type.enum.ts
│   │   ├── notification-channel.enum.ts
│   │   ├── notification-priority.enum.ts
│   │   ├── media-type.enum.ts
│   │   ├── tag-source.enum.ts
│   │   ├── article-errors.enum.ts
│   │   ├── notification-errors.enum.ts
│   │   ├── default-categories.ts
│   │   └── api-routes.ts
│   │
│   ├── dtos/
│   │   ├── api-response.dto.ts
│   │   ├── api-error.dto.ts
│   │   ├── paginated-response.dto.ts
│   │   └── pagination-params.dto.ts
│   │
│   ├── events/
│   │   ├── platform-events.ts
│   │   ├── article-events.ts
│   │   └── notification-events.ts
│   │
│   └── utils/
│       ├── uuid.ts
│       ├── date.ts
│       ├── pagination.ts
│       └── validation.ts
│
├── package.json
└── tsconfig.json
```

---

## 7. Package Dependencies

### 7.1 Backend

```json
{
  "dependencies": {
    "@nestjs/common": "^10.3.0",
    "@nestjs/core": "^10.3.0",
    "@nestjs/platform-express": "^10.3.0",
    "@nestjs/typeorm": "^10.0.1",
    "@nestjs/jwt": "^10.2.0",
    "@nestjs/passport": "^10.0.3",
    "@nestjs/event-emitter": "^2.0.3",
    "@nestjs/bull": "^10.0.1",
    "@nestjs/swagger": "^7.2.0",
    "pg": "^8.11.3",
    "redis": "^4.6.12",
    "bull": "^4.12.0",
    "@opensearch-project/opensearch": "^2.5.0",
    "axios": "^1.6.5",
    "zod": "^3.22.4",
    "bcrypt": "^5.1.1",
    "uuid": "^9.0.1",
    "class-validator": "^0.14.1",
    "class-transformer": "^0.5.1",
    "@nestjs/config": "^3.1.1",
    "passport": "^0.7.0",
    "passport-jwt": "^4.0.1",
    "passport-local": "^1.0.0"
  },
  "devDependencies": {
    "@nestjs/cli": "^10.3.0",
    "@nestjs/schematics": "^10.1.0",
    "typescript": "^5.3.3",
    "jest": "^29.7.0",
    "@types/jest": "^29.5.11",
    "supertest": "^6.3.4"
  }
}
```

### 7.2 User Mobile App

```json
{
  "dependencies": {
    "flutter_bloc": "^8.1.5",
    "equatable": "^2.0.5",
    "go_router": "^13.0.0",
    "dio": "^5.4.3",
    "cached_network_image": "^3.3.1",
    "flutter_secure_storage": "^9.0.0",
    "sqflite": "^2.3.2",
    "path_provider": "^2.1.2",
    "flutter_tts": "^3.8.5",
    "geolocator": "^10.1.0",
    "share_plus": "^7.2.1",
    "flutter_local_notifications": "^16.3.2",
    "firebase_messaging": "^14.8.2",
    "infinite_scroll_pagination": "^4.0.0",
    "shimmer": "^3.0.0",
    "timeago": "^3.6.0",
    "google_fonts": "^6.2.1",
    "flutter_screenutil": "^5.9.0"
  },
  "dev_dependencies": {
    "flutter_test": "SDK",
    "bloc_test": "^9.1.7",
    "mocktail": "^1.0.2"
  }
}
```

### 7.3 Admin Dashboard

```json
{
  "dependencies": {
    "react": "^18.2.0",
    "react-dom": "^18.2.0",
    "react-router-dom": "^6.21.1",
    "@tanstack/react-query": "^5.14.0",
    "zustand": "^4.5.0",
    "axios": "^1.6.5",
    "react-hook-form": "^7.49.3",
    "@hookform/resolvers": "^3.3.4",
    "zod": "^3.22.4",
    "tailwindcss": "^3.4.1",
    "postcss": "^8.4.33",
    "autoprefixer": "^10.4.17",
    "lucide-react": "^0.309.0",
    "recharts": "^2.10.3",
    "react-hot-toast": "^2.4.1"
  },
  "devDependencies": {
    "@vitejs/plugin-react": "^4.2.1",
    "typescript": "^5.3.3",
    "vite": "^5.0.12",
    "vitest": "^1.3.1",
    "@testing-library/react": "^14.1.2"
  }
}
```

---

## 8. Docker Compose (Local Development)

```yaml
version: '3.8'

services:
  postgres:
    image: postgres:16-alpine
    ports:
      - "5432:5432"
    environment:
      POSTGRES_USER: way2news
      POSTGRES_PASSWORD: localpass
      POSTGRES_DB: way2news
    volumes:
      - pgdata:/var/lib/postgresql/data
      - ./infra/docker/init.sql:/docker-entrypoint-initdb.d/init.sql

  redis:
    image: redis:7-alpine
    ports:
      - "6379:6379"
    volumes:
      - redisdata:/data

  opensearch:
    image: opensearchproject/opensearch:2.11.0
    environment:
      - discovery.type=single-node
      - plugins.security.disabled=true
    ports:
      - "9200:9200"
    volumes:
      - opensearchdata:/usr/share/opensearch/data

  ollama:
    image: ollama/ollama:latest
    ports:
      - "11434:11434"
    volumes:
      - ollamadata:/root/.ollama
    deploy:
      resources:
        limits:
          memory: 4g

  backend:
    build:
      context: ./packages/backend
      dockerfile: ../../infra/docker/Dockerfile.backend
    ports:
      - "3000:3000"
    environment:
      DATABASE_URL: postgres://way2news:localpass@postgres:5432/way2news
      REDIS_URL: redis://redis:6379
      OPENSEARCH_URL: http://opensearch:9200
      OLLAMA_URL: http://ollama:11434
    depends_on:
      - postgres
      - redis
      - opensearch
      - ollama
    volumes:
      - ./packages/backend:/app
      - /app/node_modules

  admin:
    build:
      context: ./apps/admin-dashboard
      dockerfile: ../../infra/docker/Dockerfile.admin
    ports:
      - "5173:80"
    environment:
      VITE_API_URL: http://localhost:3000/v1

volumes:
  pgdata:
  redisdata:
  opensearchdata:
  ollamadata:
```

---

*End of Phase 10 — next: Phase 11 Implementation Roadmap*