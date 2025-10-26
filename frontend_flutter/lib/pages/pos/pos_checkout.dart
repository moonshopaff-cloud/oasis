import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:oasis/router/app_routes.dart';

/// Page de paiement POS (cash, carte, etc.)
class PosCheckoutPage extends HookConsumerWidget {
  const PosCheckoutPage({super.key, this.checkoutData});

  final Map<String, dynamic>? checkoutData;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedPaymentMethod = useState<PaymentMethod>(PaymentMethod.cash);
    final cashReceived = useState<double>(0);
    final amountFormatter = useMemoized(
      () => NumberFormat.currency(locale: 'fr_FR', symbol: 'EUR '),
      const [],
    );

    final total = checkoutData?['total'] as double? ?? 0.0;
    final items = checkoutData?['items'] as List? ?? [];
    final change = cashReceived.value - total;

    void completePayment() {
      // Ici on enregistrerait la vente dans la base de données
      // Pour l'instant, on simule juste la validation

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          icon: const Icon(Icons.check_circle, color: Colors.green, size: 64),
          title: const Text('Paiement validé'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Montant: ${amountFormatter.format(total)}'),
              if (selectedPaymentMethod.value == PaymentMethod.cash &&
                  change > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Rendu: ${amountFormatter.format(change)}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                context.pop(); // Fermer le dialogue
                context.go(AppRoutePath.posDashboard); // Retour au dashboard
              },
              child: const Text('Nouvelle vente'),
            ),
            FilledButton(
              onPressed: () {
                context.pop(); // Fermer le dialogue
                context.go(AppRoutePath.posHistory); // Voir l'historique
              },
              child: const Text('Voir l\'historique'),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Paiement'),
      ),
      body: Row(
        children: [
          // Partie gauche: Récapitulatif
          Expanded(
            flex: 2,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  'Récapitulatif de la commande',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        for (final item in items) ...[
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(item.product.name),
                            subtitle: Text('Quantité: ${item.quantity}'),
                            trailing: Text(
                              amountFormatter.format(
                                  item.product.priceHt.toDouble() *
                                      item.quantity),
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          if (items.last != item) const Divider(),
                        ],
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total HT',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Text(
                              amountFormatter.format(total),
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Partie droite: Méthode de paiement
          Container(
            width: 500,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              border: Border(
                left: BorderSide(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
            ),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  'Mode de paiement',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 24),

                // Sélection du mode de paiement
                Card(
                  elevation: 0,
                  child: Column(
                    children: [
                      RadioListTile<PaymentMethod>(
                        title: const Row(
                          children: [
                            Icon(Icons.payments_outlined),
                            SizedBox(width: 12),
                            Text('Espèces'),
                          ],
                        ),
                        value: PaymentMethod.cash,
                        groupValue: selectedPaymentMethod.value,
                        onChanged: (value) =>
                            selectedPaymentMethod.value = value!,
                      ),
                      const Divider(height: 1),
                      RadioListTile<PaymentMethod>(
                        title: const Row(
                          children: [
                            Icon(Icons.credit_card_outlined),
                            SizedBox(width: 12),
                            Text('Carte bancaire'),
                          ],
                        ),
                        value: PaymentMethod.card,
                        groupValue: selectedPaymentMethod.value,
                        onChanged: (value) =>
                            selectedPaymentMethod.value = value!,
                      ),
                      const Divider(height: 1),
                      RadioListTile<PaymentMethod>(
                        title: const Row(
                          children: [
                            Icon(Icons.qr_code_outlined),
                            SizedBox(width: 12),
                            Text('QR Code / Mobile'),
                          ],
                        ),
                        value: PaymentMethod.mobile,
                        groupValue: selectedPaymentMethod.value,
                        onChanged: (value) =>
                            selectedPaymentMethod.value = value!,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Si paiement en espèces, afficher le calculateur
                if (selectedPaymentMethod.value == PaymentMethod.cash) ...[
                  Text(
                    'Montant reçu',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  Card(
                    elevation: 0,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          // Calculatrice rapide
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final amount in [5, 10, 20, 50, 100, 200])
                                OutlinedButton(
                                  onPressed: () =>
                                      cashReceived.value = amount.toDouble(),
                                  child: Text('${amount}€'),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            decoration: InputDecoration(
                              labelText: 'Montant reçu',
                              prefixText: 'EUR ',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            onChanged: (value) {
                              final parsed = double.tryParse(value);
                              if (parsed != null) {
                                cashReceived.value = parsed;
                              }
                            },
                          ),
                          if (cashReceived.value > 0) ...[
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: change >= 0
                                    ? Theme.of(context)
                                        .colorScheme
                                        .primaryContainer
                                    : Theme.of(context)
                                        .colorScheme
                                        .errorContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Rendu',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          color: change >= 0
                                              ? Theme.of(context)
                                                  .colorScheme
                                                  .onPrimaryContainer
                                              : Theme.of(context)
                                                  .colorScheme
                                                  .onErrorContainer,
                                        ),
                                  ),
                                  Text(
                                    amountFormatter.format(change.abs()),
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium
                                        ?.copyWith(
                                          color: change >= 0
                                              ? Theme.of(context)
                                                  .colorScheme
                                                  .onPrimaryContainer
                                              : Theme.of(context)
                                                  .colorScheme
                                                  .onErrorContainer,
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 32),

                // Bouton valider le paiement
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: FilledButton.icon(
                    onPressed:
                        (selectedPaymentMethod.value == PaymentMethod.cash &&
                                cashReceived.value < total)
                            ? null
                            : completePayment,
                    icon: const Icon(Icons.check),
                    label: const Text('Valider le paiement'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum PaymentMethod {
  cash,
  card,
  mobile,
}
