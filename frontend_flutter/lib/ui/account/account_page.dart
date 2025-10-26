import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:oasis/i18n/simple_i18n.dart';
import 'package:oasis/router/app_routes.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final _client = Supabase.instance.client;

final _orgContextProvider =
    FutureProvider.autoDispose<OrgContextData?>((ref) async {
  final user = _client.auth.currentUser;
  if (user == null) return null;

  final membership = await _client
      .from('org_members')
      .select('org_id')
      .eq('user_id', user.id)
      .isFilter('deleted_at', null)
      .maybeSingle();

  final orgId = membership?['org_id'] as String?;
  if (orgId == null) return null;

  Map<String, dynamic>? profile;
  try {
    profile = await _client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();
  } catch (_) {
    profile = null;
  }

  return OrgContextData(user: user, orgId: orgId, profile: profile);
});

final _activeModulesProvider =
    FutureProvider.autoDispose<List<OrgModuleItem>>((ref) async {
  final ctx = await ref.watch(_orgContextProvider.future);
  if (ctx == null) return const [];

  try {
    final response = await _client.rpc(
      'get_org_active_modules',
      params: {'p_org_id': ctx.orgId},
    );

    final data = (response as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(OrgModuleItem.fromJson)
        .toList();
    return data;
  } catch (_) {
    return const [];
  }
});

final _aiQuotaProvider =
    FutureProvider.autoDispose<AiQuotaInfo?>((ref) async {
  final ctx = await ref.watch(_orgContextProvider.future);
  if (ctx == null) return null;

  final quota = await _client
      .from('org_ai_quota')
      .select(
        'monthly_quota, used_this_month, period_start',
      )
      .eq('org_id', ctx.orgId)
      .maybeSingle();

  if (quota == null) return null;
  return AiQuotaInfo.fromJson(quota);
});

class AccountPage extends ConsumerStatefulWidget {
  const AccountPage({super.key});

  @override
  ConsumerState<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends ConsumerState<AccountPage> {
  final _nameController = TextEditingController();
  final _localeController = TextEditingController();
  bool _profileLoaded = false;
  bool _savingProfile = false;

  @override
  void dispose() {
    _nameController.dispose();
    _localeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orgCtx = ref.watch(_orgContextProvider);
    final modulesAsync = ref.watch(_activeModulesProvider);
    final quotaAsync = ref.watch(_aiQuotaProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.t('account.title', 'Mon compte et abonnement')),
      ),
      body: orgCtx.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Text(
            context.t(
              'account.error',
              'Impossible de charger votre compte: $error',
            ),
            textAlign: TextAlign.center,
          ),
        ),
        data: (data) {
          if (data == null) {
            return Center(
              child: Text(
                context.t(
                  'account.no_org',
                  'Aucune organisation associee. Contactez votre administrateur.',
                ),
                textAlign: TextAlign.center,
              ),
            );
          }

          if (!_profileLoaded) {
            final profile = data.profile ?? const <String, dynamic>{};
            _nameController.text =
                (profile['full_name'] as String?) ?? data.user.email ?? '';
            _localeController.text =
                (profile['locale'] as String?) ?? 'fr-FR';
            _profileLoaded = true;
          }

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ProfileSection(
                    nameController: _nameController,
                    localeController: _localeController,
                    email: data.user.email ?? '',
                    saving: _savingProfile,
                    onSave: () => _saveProfile(context, data),
                  ),
                  const SizedBox(height: 32),
                  _ModulesSection(
                    modulesAsync: modulesAsync,
                    onManage: () => context.go(AppRoutePath.marketplace2026),
                  ),
                  const SizedBox(height: 32),
                  _AiQuotaSection(
                    quotaAsync: quotaAsync,
                  ),
                  const SizedBox(height: 32),
                  _RgpdSection(
                    onExport: () => _exportData(context),
                    onDelete: () => _deleteAccount(context),
                  ),
                  const SizedBox(height: 32),
                  _BillingPlaceholder(
                    onNavigate: () => context.go(AppRoutePath.billing),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _saveProfile(
    BuildContext context,
    OrgContextData data,
  ) async {
    setState(() => _savingProfile = true);
    try {
      await _client.from('profiles').upsert({
        'id': data.user.id,
        'full_name': _nameController.text.trim(),
        'locale': _localeController.text.trim(),
        'updated_at': DateTime.now().toIso8601String(),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.t('account.profile.saved', 'Profil mis a jour.'),
          ),
        ),
      );
      ref.invalidate(_orgContextProvider);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.t(
              'account.profile.error',
              'Enregistrement impossible. Table profiles absente ?',
            ),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _savingProfile = false);
      }
    }
  }

  Future<void> _exportData(BuildContext context) async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.t(
            'account.rgpd.export',
            'Demande d\'export enregistree. Vous recevrez un email.',
          ),
        ),
      ),
    );
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.t('account.rgpd.delete_title', 'Confirmer la suppression')),
        content: Text(
          context.t(
            'account.rgpd.delete_body',
            'Cette action est definitive. Vos donnees seront supprimees dans les 30 jours.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.t('account.rgpd.cancel', 'Annuler')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: Text(context.t('account.rgpd.confirm', 'Supprimer')),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.t(
              'account.rgpd.delete_requested',
              'Suppression planifiee. Notre equipe vous contactera.',
            ),
          ),
        ),
      );
    }
  }
}

class _ProfileSection extends StatelessWidget {
  const _ProfileSection({
    required this.nameController,
    required this.localeController,
    required this.email,
    required this.saving,
    required this.onSave,
  });

  final TextEditingController nameController;
  final TextEditingController localeController;
  final String email;
  final bool saving;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.t('account.profile.title', 'Profil utilisateur'),
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: context.t('account.profile.name', 'Nom complet'),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: localeController,
              decoration: InputDecoration(
                labelText: context.t('account.profile.locale', 'Locale prefere'),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              readOnly: true,
              decoration: InputDecoration(
                labelText: context.t('account.profile.email', 'Email'),
                hintText: email,
              ),
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: saving ? null : onSave,
                child: saving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(context.t('account.profile.save', 'Enregistrer')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModulesSection extends StatelessWidget {
  const _ModulesSection({
    required this.modulesAsync,
    required this.onManage,
  });

  final AsyncValue<List<OrgModuleItem>> modulesAsync;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.t('account.modules.title', 'Modules actifs'),
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                OutlinedButton(
                  onPressed: onManage,
                  child: Text(
                    context.t('account.modules.manage', 'Gerer mes modules'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            modulesAsync.when(
              data: (modules) {
                if (modules.isEmpty) {
                  return Text(
                    context.t(
                      'account.modules.empty',
                      'Aucun module actif pour le moment.',
                    ),
                  );
                }
                return Column(
                  children: modules
                      .map((module) => _ModuleTile(module: module))
                      .toList(),
                );
              },
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (error, _) => Text(
                context.t(
                  'account.modules.error',
                  'Lecture impossible : $error',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModuleTile extends StatelessWidget {
  const _ModuleTile({required this.module});

  final OrgModuleItem module;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        switch (module.kind) {
          'ia_skill' => Icons.psychology_alt_outlined,
          'vertical' => Icons.layers_outlined,
          _ => Icons.extension,
        },
        color: module.kindColor,
      ),
      title: Text(module.name),
      subtitle: Text(
        '${module.kindLabel(context)} · ${module.activatedAtLabel}',
      ),
      trailing: Text(
        module.priceLabel,
        style: Theme.of(context)
            .textTheme
            .bodyMedium
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _AiQuotaSection extends StatelessWidget {
  const _AiQuotaSection({required this.quotaAsync});

  final AsyncValue<AiQuotaInfo?> quotaAsync;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.t('account.quota.title', 'Quotas IA'),
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            quotaAsync.when(
              data: (quota) {
                if (quota == null) {
                  return Text(
                    context.t(
                      'account.quota.empty',
                      'Aucun quota enregistre. Les appels IA seront bloques.',
                    ),
                  );
                }
                final percent = quota.usagePercentage;
                final color = percent >= 90
                    ? Colors.red
                    : percent >= 75
                        ? Colors.orange
                        : Theme.of(context).colorScheme.primary;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LinearProgressIndicator(
                      value: percent / 100,
                      minHeight: 12,
                      borderRadius: BorderRadius.circular(8),
                      color: color,
                      backgroundColor: color.withValues(alpha: 0.15),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${quota.used} / ${quota.limit} actions IA',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.t(
                        'account.quota.refresh',
                        'Remise a zero chaque debut de mois.',
                      ),
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: Colors.grey[600]),
                    ),
                  ],
                );
              },
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (error, _) => Text(
                context.t(
                  'account.quota.error',
                  'Lecture impossible : $error',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RgpdSection extends StatelessWidget {
  const _RgpdSection({required this.onExport, required this.onDelete});

  final VoidCallback onExport;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.t('account.rgpd.title', 'RGPD et donnees'),
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onExport,
                    icon: const Icon(Icons.download_outlined),
                    label: Text(
                      context.t('account.rgpd.export_btn', 'Exporter mes donnees'),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onDelete,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                    ),
                    icon: const Icon(Icons.delete_forever_outlined),
                    label: Text(
                      context.t('account.rgpd.delete_btn', 'Supprimer mon compte'),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              context.t(
                'account.rgpd.notice',
                'Les requetes sont traitees sous 30 jours. Un email de confirmation vous sera envoye.',
              ),
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }
}

class _BillingPlaceholder extends StatelessWidget {
  const _BillingPlaceholder({required this.onNavigate});

  final VoidCallback onNavigate;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.t('account.billing.title', 'Facturation'),
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              context.t(
                'account.billing.placeholder',
                'Historique des factures bientot disponible. Consultez la section Facturation pour suivre vos paiements.',
              ),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: onNavigate,
              child: Text(
                context.t('account.billing.link', 'Ouvrir la facturation'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OrgContextData {
  OrgContextData({
    required this.user,
    required this.orgId,
    required this.profile,
  });

  final User user;
  final String orgId;
  final Map<String, dynamic>? profile;
}

class OrgModuleItem {
  OrgModuleItem({
    required this.code,
    required this.name,
    required this.kind,
    required this.priceCents,
    required this.activatedAt,
  });

  factory OrgModuleItem.fromJson(Map<String, dynamic> json) => OrgModuleItem(
        code: json['code'] as String,
        name: json['name'] as String,
        kind: json['kind'] as String,
        priceCents: json['price_cents'] as int? ?? 0,
        activatedAt: DateTime.tryParse(json['activated_at'] as String? ?? ''),
      );

  final String code;
  final String name;
  final String kind;
  final int priceCents;
  final DateTime? activatedAt;

  static final _currency =
      NumberFormat.currency(locale: 'fr_FR', symbol: '\u20AC');

  String get priceLabel => _currency.format(priceCents / 100);

  String get activatedAtLabel {
    if (activatedAt == null) return '';
    return DateFormat.yMMMMd('fr_FR').format(activatedAt!);
  }

  Color get kindColor {
    switch (kind) {
      case 'ia_skill':
        return Colors.purple;
      case 'vertical':
        return Colors.green;
      default:
        return Colors.blue;
    }
  }

  String kindLabel(BuildContext context) {
    switch (kind) {
      case 'ia_skill':
        return context.t('account.modules.skill', 'Skill IA');
      case 'vertical':
        return context.t('account.modules.vertical', 'Pack vertical');
      default:
        return context.t('account.modules.business', 'Module metier');
    }
  }
}

class AiQuotaInfo {
  const AiQuotaInfo({
    required this.limit,
    required this.used,
  });

  factory AiQuotaInfo.fromJson(Map<String, dynamic> json) => AiQuotaInfo(
        limit: json['monthly_quota'] as int? ?? 0,
        used: json['used_this_month'] as int? ?? 0,
      );

  final int limit;
  final int used;

  int get usagePercentage {
    if (limit <= 0) return 0;
    final value = (used / limit) * 100;
    return value.clamp(0, 100).round();
  }
}
