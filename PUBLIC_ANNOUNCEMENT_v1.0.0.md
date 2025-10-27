# 🚀 Oasis v1.0.0 – Open Source SaaS Platform (Production Ready)

Oasis is a **100% open-source, self-hosted SaaS platform** built with **Flutter Web + Supabase + Docker Compose**, ready for production and multi-tenant use.

---

## ✨ What's Inside

- ✅ Full Supabase OSS backend (Auth, DB, Realtime, Storage)
- ✅ Flutter Web UI with Clean Architecture (Riverpod + GoRouter)
- ✅ Stripe-ready billing (disabled by default)
- ✅ Audit & Compliance (RGPD/GDPR)
- ✅ Reporting & Dashboards
- ✅ Automated Deploy / Backup / Restore scripts
- ✅ Docker Compose stack + Caddy (auto HTTPS)
- ✅ 25+ GitHub Actions workflows for CI/CD
- ✅ 20+ docs and configuration guides

---

## ⚙️ Tech Stack

**Frontend:** Flutter Web 3.24.5+  
**Backend:** Supabase (PostgreSQL 15 + Edge Functions Deno)  
**Infra:** Docker Compose, Caddy (reverse proxy, auto-TLS)  
**CI/CD:** GitHub Actions  
**Billing:** Stripe (BILLING_ENABLED=false by default)

---

## 🧱 Deployment (Self-Hosted)

To deploy:

```bash
git clone https://github.com/<YOUR_ORG>/oasis.git
cd oasis
cp .env.example .env
./scripts/deploy.sh
```

**Default ports:**
- Web: 443 (HTTPS)
- API: 8000
- DB: 5432
- Storage: 9000

---

## 📘 Documentation

See `/docs/` for:
- **DEPLOYMENT.md** → VPS setup (Hetzner 4GB recommended)
- **BILLING_SETUP.md** → Stripe activation (optional)
- **MOBILE_BUILD.md** → Android/iOS build guide
- **OPEN_SOURCE_POLICY.md** → MIT License & Contribution rules

---

## 🛡️ Security & Compliance

- ✅ HTTPS (Caddy auto-cert with Let's Encrypt)
- ✅ RLS enforced on all tables
- ✅ JWT authentication
- ✅ RGPD features (audit trail, export, consent, erasure)
- ✅ Secrets isolated in `.env`

---

## 🧩 Quick Start (Local)

```bash
docker compose up -d
# Or for development:
cd frontend_flutter && flutter run -d chrome
```

Default admin credentials: created via Supabase dashboard.

---

## 🌍 Next Steps

1. Configure DNS → `app.oasis.tld`, `api.oasis.tld`
2. Deploy via GitHub workflow "Deploy to VPS"
3. Set up backups via `backup.sh` cron job
4. Build mobile app → trigger `mobile_build.yml`
5. (Optional) Enable billing once Stripe keys are configured

---

## ❤️ Made for the community

Oasis is fully open-source (MIT licensed).  
Contributions, forks, and self-hosting welcome.

- ⭐ **Star the project** on GitHub
- 📖 **Docs:** [/docs](docs/)
- 🚀 **Deploy:** `./scripts/deploy.sh`
- 🐙 **Source:** https://github.com/<YOUR_ORG>/oasis

---

**Made with ❤️ by the Oasis Team**
