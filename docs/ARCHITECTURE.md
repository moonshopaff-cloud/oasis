# Architecture Oasis

## Vision globale
Oasis se compose de quatre blocs :
1. **Supabase** (PostgreSQL + Auth + Storage) : persistance, RLS, fonctions SQL.
2. **Edge Functions (Deno)** : intégrations Stripe, génération PDF, notifications, IA, cron.
3. **Frontend Flutter** : application multi-plateforme orientée modules.
4. **DevOps** : Docker Compose pour le dev, GitHub Actions pour CI/CD, scripts de backup.

## Flux principaux
- **Onboarding** : création du compte Supabase Auth → création de `organisation` → activation automatique des 5 modules freemium via seed → tutoriel (client + produit + devis).
- **Cycle devis → facture** :
  1. L'utilisateur crée un devis (statut `draft`).
  2. Conversion en commande puis facture. `fn_document_invoice_number` attribue le numéro.
  3. Génération PDF par `pdf_invoice` (Edge) + envoi e-mail `notify_email`.
  4. Si paiement Stripe, webhook `invoice.paid` met à jour le statut.
- **Marketplace** : front appelle Edge `marketplace_activate` → Stripe Checkout → webhook → `organisation_modules` mis à jour.
- **Relances** : `cron_overdue_invoices` scanne les factures `overdue` et injecte des notifications (J+7/J+14/J+30).
- **RGPD** : front déclenche `fn_rgpd_request` → Edge compile un ZIP + met à jour `rgpd_requests`.

## Données & sécurité
- Chaque table métier possède `org_id` + RLS (voir migration 0002).
- Les triggers audit alimentent `audit_log`.
- Les documents PDF sont stockés via Supabase Storage (bucket `documents`).
- Les exports CSV sont archivés via Storage et référencés dans `exports_log`.

## IA locale
- `ai_core` consomme un modèle Ollama (Mistral 7B par défaut).
- Les prompts sont enrichis par des requêtes SQL (contextes clients, factures, quotas).
- Les actions proposées sont journalisées et peuvent exiger validation manuelle.

## CI/CD
- `ci.yml` : lint Flutter, tests Deno, vérification migrations.
- `cd.yml` : build/push images, migrations, déploiement Edge, purge CDN.
- Makefile et scripts orchestrent les opérations locales (migrations, seed, backups).
