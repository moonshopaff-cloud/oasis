# API (Supabase + Edge)

## Tables principales
- `public.organisations` : métadonnées des organisations, accessible Owner/Admin.
- `public.org_members` : rôles et statuts (Owner/Admin/Manager/Staff/Auditor).
- `public.products` / `public.product_media`.
- `public.clients`.
- `public.documents` / `public.document_lines`.
- `public.notifications_log`, `public.audit_log`, `public.exports_log`.
- `public.organisation_modules`, `public.features_flags`.

Chaque table expose des filtres par `org_id`. Voir `supabase/migrations/0002_rls_policies.sql`.

## RPC
- `fn_next_invoice_number(org_id uuid, issue_at timestamptz)` : générer le prochain numéro (utilisé en interne).
- `fn_rgpd_request(org_id uuid, user_id uuid, type text)` : enregistrer une requête RGPD.

## Edge Functions
- `stripe_webhook` : vérifie la signature Stripe, mappe les événements (`invoice.paid`, `payment_failed`, `customer.subscription.updated`) vers les tables.
- `pdf_invoice` : génère un PDF légal depuis les données `documents` et stocke le résultat.
- `notify_email` : envoi SMTP/provider basé sur `notifications_log`.
- `export_csv` : produit un export CSV pour les entités (clients, produits, documents) et renseigne `exports_log`.
- `marketplace_activate` : active/désactive un module après paiement.
- `cron_weekly_report` : compile un résumé hebdomadaire (documents, cashflow) et notifie Owner/Admin.
- `cron_overdue_invoices` : relances J+7/J+14/J+30.
- `ai_core` : proxy vers Ollama, journalisation et validation manuelle.

## Auth
- Supabase Auth (email/password) + SSO (Google, GitHub) via configuration `auth.external`.
- Les JWT doivent contenir `org_id` et `role` pour satisfaire les policies.
