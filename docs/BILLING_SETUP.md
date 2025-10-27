# Billing Setup (Stripe) — Disabled by default

Billing is optional and OFF by default: BILLING_ENABLED=false.

To enable billing later:

1) Create Stripe account and products/prices
- Create products for plans (Core, Starter, Business, Pro, Corporate, Dedicated)
- Create price IDs (monthly/yearly)
- Create add-ons for modules and AI tokens if needed

2) Configure environment variables
- STRIPE_SECRET_KEY=sk_live_...
- STRIPE_PUBLIC_KEY=pk_live_...
- STRIPE_WEBHOOK_SECRET=whsec_...
- BILLING_ENABLED=true

3) Webhook setup
- Endpoint: https://api.example.com/functions/v1/stripe_webhook
- Events: checkout.session.completed, customer.subscription.updated, invoice.paid, invoice.payment_failed

4) Edge Functions
- Deploy billing-related functions (create_checkout_session, stripe_webhook)

5) Test and gradual rollout
- Start with test customers
- Monitor audit logs and subscription transitions

Note: Keep billing OFF in open-source defaults. Provide a sample .env.example for reference only.
