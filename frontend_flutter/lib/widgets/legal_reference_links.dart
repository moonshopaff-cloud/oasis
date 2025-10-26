import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:oasis/router/app_routes.dart';

class LegalReferenceLinks extends StatelessWidget {
  const LegalReferenceLinks({
    super.key,
    this.wrapAlignment = WrapAlignment.start,
  });

  final WrapAlignment wrapAlignment;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'En utilisant Oasis, vous acceptez les engagements suivants :',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: wrapAlignment,
          spacing: 12,
          runSpacing: 4,
          children: [
            TextButton(
              onPressed: () =>
                  GoRouter.of(context).push(AppRoutePath.legalTerms),
              child: const Text('Conditions d\'utilisation'),
            ),
            TextButton(
              onPressed: () =>
                  GoRouter.of(context).push(AppRoutePath.legalPrivacy),
              child: const Text('Politique de confidentialite'),
            ),
            TextButton(
              onPressed: () => GoRouter.of(context).push(AppRoutePath.legal),
              child: const Text('Engagements securite'),
            ),
          ],
        ),
      ],
    );
  }
}
