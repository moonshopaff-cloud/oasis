# Sécurité

- **Auth & RLS** : toutes les tables applicatives exposent `org_id` et appliquent les policies définies dans `supabase/migrations/0002_rls_policies.sql`. Les rôles Owner/Admin disposent des droits d'administration, Manager/Staff limité au CRUD opérationnel, Auditor lecture seule.
- **JWT Supabase** : les tokens incluent `org_id`, `role`, `user_id`. Les Edge Functions vérifient la signature Supabase et les secrets (`CRON_SIGNATURE_SECRET`, `SECURE_TOKEN_SIGNING_KEY`).
- **Numérotation légale** : `fn_next_invoice_number` impose les séquences continues et empêche la modification des numéros via `trg_documents_number_guard`.
- **Audit** : `fn_audit_log` journalise toutes les mutations critiques (products, clients, documents) avec `request_user_id`.
- **Secrets** : stocker les variables sensibles dans `.env` (jamais commit) et activer une rotation 90j. Stripe et SMTP doivent être limités par IP/permissions.
- **Backups chiffrés** : utiliser `scripts/backup_db.sh` et chiffrer les dumps avant stockage externe (AES-256 + mot de passe).
- **Option 2FA** : un micro-module payant étendra l'authentification (TOTP/U2F).
