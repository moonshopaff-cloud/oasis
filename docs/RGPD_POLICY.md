# RGPD

## Droits utilisateurs
- Export de données : requête via UI → création d'une entrée `rgpd_requests` → Edge Function `fn_rgpd_request` génère une archive (ZIP) et notifie l'utilisateur.
- Droit à l'effacement : anonymisation des clients/documents concernés, tout en conservant les écritures comptables.
- Consentements e-mail : stocker les opt-in par canal, appliquer les préférences lors de l'envoi (micro-module marketing évolutif).

## Responsable de traitement
- Organisation cliente = responsable des données.
- Oasis (éditeur) = sous-traitant garantissant la sécurité, accès limité au support.

## Traçabilité
- Audit log complet (qui, quoi, quand, IP).
- Historisation des exports dans `exports_log`.
- Vérification VIES (module payant) pour la TVA intracommunautaire.

## Conservation / purge
- Politique par défaut : purge/anonymisation sur demande.
- Logs de notifications conservés 24 mois.
- Backups chiffrés, rotation clé 90 j.
