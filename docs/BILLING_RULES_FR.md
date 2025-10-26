# Facturation France (synthèse)

## Numérotation
- Format imposé : `CMP-AAAA-00001`.
- Réinitialisation annuelle (1er janvier) et séquence continue sans trou.
- Interdiction de modifier le numéro après émission (`trg_documents_number_guard`).

## Mentions obligatoires
- Coordonnées complètes de l'entreprise (raison sociale, SIRET, adresse).
- Numéro de facture et date d'émission.
- Identité du client, adresse de facturation.
- Détails lignes : description, quantité, prix unitaire HT, taux TVA, total HT/TTC.
- Conditions de règlement, taux de pénalité et indemnité forfaitaire.
- Mentions légales pour auto-entrepreneurs / TVA non applicable si besoin.

## Conservation
- Archivage des factures pendant 10 ans (PDF dans Supabase Storage ou stockage externe).
- Journal non altérable des modifications (audit log).

## Paiements
- Stripe Billing pilote les paiements récurrents.
- Webhook `invoice.paid` → mise à jour du statut du document et génération d'un reçu.
- Gestion proration via Stripe, reflet dans `organisation_modules`.
