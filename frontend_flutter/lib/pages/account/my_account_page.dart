import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oasis/modules/module_demo_data.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/services/supabase_service.dart';
import 'package:postgrest/postgrest.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

String? _stringValue(dynamic value) {
  if (value == null) return null;
  if (value is String) return value;
  return value.toString();
}

int? _intValue(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

extension PostgrestInExtension<T> on PostgrestFilterBuilder<T> {
  PostgrestFilterBuilder<T> in_(String column, Iterable<dynamic> values) {
    if (values.isEmpty) {
      return filter(column, 'in', '(null)');
    }
    final encoded =
        values.map(_encodePostgrestValue).toList(growable: false).join(',');
    return filter(column, 'in', '($encoded)');
  }
}

String _encodePostgrestValue(dynamic value) {
  if (value == null) return 'null';
  if (value is num || value is bool) return '$value';
  final escaped = value.toString().replaceAll("'", "''");
  return "'$escaped'";
}

final accountProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final now = DateTime.now();

  if (SupabaseService.isSimulated) {
    final demoModules = ModuleDemoData.marketplaceModules().take(6).toList();
    final demoTeam = [
      {
        'userId': 'demo-owner',
        'displayName': 'Alex Admin',
        'roles': <String>['owner'],
        'joinedAt': now.subtract(const Duration(days: 180)).toIso8601String(),
        'isAdmin': true,
        'hasRgpdConsent': true,
        'consentedAt': now.subtract(const Duration(days: 30)).toIso8601String(),
      },
      {
        'userId': 'demo-dpo',
        'displayName': 'Sami DPO',
        'roles': <String>['auditor'],
        'joinedAt': now.subtract(const Duration(days: 90)).toIso8601String(),
        'isAdmin': false,
        'hasRgpdConsent': true,
        'consentedAt': now.subtract(const Duration(days: 14)).toIso8601String(),
      },
    ];

    return {
      'user': {
        'id': 'demo-user',
        'email': 'demo@oasis.dev',
      },
      'profile': {
        'full_name': 'Demo User',
        'company_name': 'Organisation Demo',
      },
      'organisation': {
        'name': 'Organisation Demo',
        'plan': 'growth',
        'quota_users': 10,
        'quota_clients': 200,
        'quota_documents': 500,
        'quota_storage_mb': 4096,
      },
      'modules': demoModules
          .map(
            (module) => {
              'module_key': module['key'],
              'module_label': module['label'],
              'module_description': module['description'],
              'module_category': module['category'],
              'is_active': module['is_freemium'] == true,
              'activated_at': now.toIso8601String(),
            },
          )
          .toList(),
      'team': demoTeam,
      'adminDpoRows': demoTeam,
      'orgId': 'demo-org',
    };
  }

  final client = SupabaseService.clientOrNull;
  final user = client?.auth.currentUser;
  if (client == null || user == null) {
    return {
      'user': {
        'id': user?.id,
        'email': user?.email,
      },
      'profile': null,
      'organisation': null,
      'modules': const <Map<String, dynamic>>[],
      'team': const <Map<String, dynamic>>[],
      'adminDpoRows': const <Map<String, dynamic>>[],
      'orgId': null,
    };
  }

  final authState = ref.read(authControllerProvider);
  String? orgId = authState?.orgId;
  if (orgId == null) {
    final membership = await client
        .from('org_members')
        .select('org_id')
        .eq('user_id', user.id)
        .eq('status', 'active')
        .maybeSingle();
    orgId = membership?['org_id'] as String?;
  }

  final profile = await client
      .from('users_profiles')
      .select('full_name, company_name, phone')
      .eq('user_id', user.id)
      .maybeSingle();

  Map<String, dynamic>? organisation;
  List<Map<String, dynamic>> modules = const [];
  List<Map<String, dynamic>> teamMembers = const [];
  List<Map<String, dynamic>> adminDpoRows = const [];

  if (orgId != null) {
    organisation = await client
        .from('organisations')
        .select(
          'id, name, plan, quota_users, quota_clients, quota_documents, quota_storage_mb, country_code, currency, owner_user_id',
        )
        .eq('id', orgId)
        .maybeSingle();

    final moduleRows = SupabaseService.dataList(
      await client
          .from('organisation_modules')
          .select(
            'status, activated_at, deactivated_at, module:module_id (code, name, description, price_cents, kind, metadata)',
          )
          .eq('org_id', orgId)
          .order('activated_at', ascending: false),
    );
    modules = moduleRows.map((row) {
      final moduleData = (row['module'] as Map<String, dynamic>?) ?? const {};
      final metadata =
          (moduleData['metadata'] as Map<String, dynamic>?) ?? const {};
      final code = moduleData['code'] as String? ??
          moduleData['id']?.toString() ??
          'module';
      return {
        'module_key': code,
        'module_label': moduleData['name'] as String? ?? code,
        'module_description': moduleData['description'] as String?,
        'module_category': metadata['category'] as String?,
        'price_cents': moduleData['price_cents'],
        'kind': moduleData['kind'],
        'is_active': (row['status'] as String?) == 'active',
        'activated_at': row['activated_at'],
        'deactivated_at': row['deactivated_at'],
      };
    }).toList();

    final memberRows = SupabaseService.dataList(
      await client
          .from('org_members')
          .select('user_id, role, status, joined_at')
          .eq('org_id', orgId)
          .eq('status', 'active')
          .order('role', ascending: true),
    );

    final userIds = memberRows
        .map((row) => _stringValue(row['user_id']))
        .whereType<String>()
        .toSet()
        .toList();

    Map<String, Map<String, dynamic>> profileMap = {};
    if (userIds.isNotEmpty) {
      final profileRows = SupabaseService.dataList(
        await client
            .from('users_profiles')
            .select('user_id, full_name, display_name, company_name, phone')
            .in_('user_id', userIds),
      );
      profileMap = {
        for (final entry in profileRows)
          if (entry['user_id'] is String) entry['user_id'] as String: entry,
      };
    }

    Map<String, Map<String, dynamic>> consentMap = {};
    if (userIds.isNotEmpty) {
      final consentRows = SupabaseService.dataList(
        await client
            .from('user_consents')
            .select(
              'user_id, consent_rgpd, accepted_terms, accepted_privacy, consented_at, consent_ai, consent_marketing',
            )
            .eq('org_id', orgId)
            .in_('user_id', userIds),
      );
      consentMap = {
        for (final entry in consentRows)
          if (entry['user_id'] is String) entry['user_id'] as String: entry,
      };
    }

    final aggregated = <String, Map<String, dynamic>>{};
    for (final member in memberRows) {
      final userIdMember = _stringValue(member['user_id']);
      if (userIdMember == null) continue;

      final profileEntry = profileMap[userIdMember] ?? const {};
      final consentEntry = consentMap[userIdMember] ?? const {};
      final role = _stringValue(member['role']) ?? 'member';
      final joinedAt = _stringValue(member['joined_at']);
      final displayName = _stringValue(profileEntry['full_name']) ??
          _stringValue(profileEntry['display_name']) ??
          userIdMember;

      final hasRgpd = consentEntry['consent_rgpd'] == true ||
          (consentEntry['accepted_terms'] == true &&
              consentEntry['accepted_privacy'] == true);
      final consentedAt = _stringValue(consentEntry['consented_at']);

      final existing = aggregated[userIdMember];
      if (existing == null) {
        aggregated[userIdMember] = {
          'userId': userIdMember,
          'displayName': displayName,
          'roles': <String>[role],
          'joinedAt': joinedAt,
          'phone': _stringValue(profileEntry['phone']),
          'isAdmin': role == 'owner' || role == 'admin',
          'hasRgpdConsent': hasRgpd,
          'consentedAt': consentedAt,
        };
      } else {
        final roles = (existing['roles'] as List).cast<String>();
        if (!roles.contains(role)) {
          roles.add(role);
        }
        existing['roles'] = roles;
        existing['isAdmin'] =
            existing['isAdmin'] == true || role == 'owner' || role == 'admin';
        existing['hasRgpdConsent'] =
            existing['hasRgpdConsent'] == true || hasRgpd;
        existing['consentedAt'] = consentedAt ?? existing['consentedAt'];
        if (existing['joinedAt'] == null) {
          existing['joinedAt'] = joinedAt;
        }
        if (existing['displayName'] == null ||
            (existing['displayName'] as String).isEmpty) {
          existing['displayName'] = displayName;
        }
        if (existing['phone'] == null) {
          existing['phone'] = _stringValue(profileEntry['phone']);
        }
      }
    }

    teamMembers = aggregated.values.map((entry) {
      final roles = (entry['roles'] as List).cast<String>()..sort();
      final isAdmin = entry['isAdmin'] == true;
      final isDpo = entry['hasRgpdConsent'] == true;
      return {
        ...entry,
        'roles': roles,
        'isAdmin': isAdmin,
        'hasRgpdConsent': isDpo,
      };
    }).toList()
      ..sort((a, b) {
        final adminA = a['isAdmin'] == true;
        final adminB = b['isAdmin'] == true;
        if (adminA != adminB) return adminA ? -1 : 1;
        final dpoA = a['hasRgpdConsent'] == true;
        final dpoB = b['hasRgpdConsent'] == true;
        if (dpoA != dpoB) return dpoA ? -1 : 1;
        final nameA = (_stringValue(a['displayName']) ?? '').toLowerCase();
        final nameB = (_stringValue(b['displayName']) ?? '').toLowerCase();
        return nameA.compareTo(nameB);
      });

    adminDpoRows = teamMembers
        .where(
          (row) => row['isAdmin'] == true || row['hasRgpdConsent'] == true,
        )
        .map((row) => Map<String, dynamic>.from(row))
        .toList();
  }

  return {
    'user': {
      'id': user.id,
      'email': user.email,
    },
    'profile': profile,
    'organisation': organisation,
    'modules': modules,
    'team': teamMembers,
    'adminDpoRows': adminDpoRows,
    'orgId': orgId,
  };
});

class MyAccountPage extends ConsumerWidget {
  const MyAccountPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(accountProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Mon compte')),
      body: account.when(
        data: (data) {
          final user = data['user'] as Map<String, dynamic>? ?? {};
          final profile =
              (data['profile'] as Map<String, dynamic>?) ?? const {};
          final modules =
              (data['modules'] as List?)?.cast<Map<String, dynamic>>() ??
                  const <Map<String, dynamic>>[];
          final organisation =
              (data['organisation'] as Map<String, dynamic>?) ?? const {};
          final adminDpoRows =
              (data['adminDpoRows'] as List?)?.cast<Map<String, dynamic>>() ??
                  const <Map<String, dynamic>>[];

          final profileCompany = profile['company_name']?.toString();
          final organisationName = organisation['name']?.toString();
          final resolvedCompanyName =
              (profileCompany != null && profileCompany.isNotEmpty)
                  ? profileCompany
                  : organisationName;
          final planName = organisation['plan']?.toString();
          final quotaUsers = _intValue(organisation['quota_users']);
          final quotaClients = _intValue(organisation['quota_clients']);
          final quotaDocuments = _intValue(organisation['quota_documents']);
          final quotaStorage = _intValue(organisation['quota_storage_mb']);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 24,
                  runSpacing: 24,
                  children: [
                    AccountSummaryCard(
                      email:
                          user['email']?.toString() ?? 'utilisateur@oasis.app',
                      userId: user['id']?.toString() ?? 'n/a',
                      fullName: profile['full_name']?.toString(),
                      companyName: resolvedCompanyName,
                    ),
                    PlanOverviewCard(
                      activeModules:
                          modules.where((m) => m['is_active'] == true).length,
                      totalModules: modules.length,
                      plan: planName,
                      quotaUsers: quotaUsers,
                      quotaClients: quotaClients,
                      quotaDocuments: quotaDocuments,
                      quotaStorageMb: quotaStorage,
                    ),
                    const SecurityStatusCard(),
                  ],
                ),
                const SizedBox(height: 32),
                const SectionHeader(
                  title: 'Contacts Admin & DPO',
                  subtitle:
                      'Identifiez les responsables de votre organisation et les referents RGPD.',
                ),
                const SizedBox(height: 16),
                AdminDpoTable(rows: adminDpoRows),
                const SizedBox(height: 32),
                const SectionHeader(
                  title: 'Modules installes',
                  subtitle:
                      'Visualisez les briques deja activees dans votre organisation.',
                ),
                const SizedBox(height: 16),
                modules.isEmpty
                    ? const EmptyModulesBanner()
                    : ModulesGallery(modules: modules),
                const SizedBox(height: 32),
                BillingPanel(onExportPdf: () => _exportInvoice(context)),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Erreur: $error')),
      ),
    );
  }

  Future<void> _exportInvoice(BuildContext context) async {
    final client = SupabaseService.clientOrNull;
    if (client == null) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Mode demo : ajoutez vos cles Supabase pour generer vos factures.',
          ),
        ),
      );
      return;
    }

    final response = await client.functions.invoke('export_invoice_pdf');
    final bytes = (response.data as List?)?.cast<int>() ?? const <int>[];
    final preview = base64.encode(bytes);
    final maxPreviewLength = preview.length > 160 ? 160 : preview.length;

    if (!context.mounted) return;
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Apercu facture (base64)'),
        content: SingleChildScrollView(
          child: Text(
            preview.isEmpty
                ? 'Aucune donnee'
                : '${preview.substring(0, maxPreviewLength)}...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style:
              theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(subtitle, style: theme.textTheme.bodyMedium),
      ],
    );
  }
}

class AccountSummaryCard extends StatelessWidget {
  const AccountSummaryCard({
    super.key,
    required this.email,
    required this.userId,
    this.fullName,
    this.companyName,
  });

  final String email;
  final String userId;
  final String? fullName;
  final String? companyName;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    return SizedBox(
      width: 360,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: colorScheme.primaryContainer,
                    child:
                        Icon(Icons.person_outline, color: colorScheme.primary),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (fullName != null && fullName!.isNotEmpty)
                          Text(
                            fullName!,
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        Text(
                          email,
                          style: theme.textTheme.bodyMedium,
                        ),
                        if (companyName != null && companyName!.isNotEmpty)
                          Text(
                            companyName!,
                            style: theme.textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.badge_outlined),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Identifiant utilisateur',
                            style: theme.textTheme.bodySmall,
                          ),
                          Text(
                            userId,
                            style: theme.textTheme.bodySmall
                                ?.copyWith(fontFamily: 'monospace'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(Icons.verified_user_outlined,
                      color: colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Authentification securisee via Supabase Auth (PKCE).',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PlanOverviewCard extends StatelessWidget {
  const PlanOverviewCard({
    super.key,
    required this.activeModules,
    required this.totalModules,
    this.plan,
    this.quotaUsers,
    this.quotaClients,
    this.quotaDocuments,
    this.quotaStorageMb,
  });

  final int activeModules;
  final int totalModules;
  final String? plan;
  final int? quotaUsers;
  final int? quotaClients;
  final int? quotaDocuments;
  final int? quotaStorageMb;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return SizedBox(
      width: 360,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Resume abonnement',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  PlanMetric(
                    value: '$activeModules',
                    label: 'Modules actifs',
                    icon: Icons.auto_awesome,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 16),
                  PlanMetric(
                    value: '$totalModules',
                    label: 'Modules installes',
                    icon: Icons.extension_outlined,
                    color: colorScheme.tertiary,
                  ),
                ],
              ),
              if (plan != null ||
                  quotaUsers != null ||
                  quotaClients != null ||
                  quotaDocuments != null ||
                  quotaStorageMb != null) ...[
                const SizedBox(height: 20),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    if (plan != null && plan!.isNotEmpty)
                      PlanBadge(
                        icon: Icons.workspace_premium_outlined,
                        label: 'Plan actuel',
                        value: plan!.toUpperCase(),
                        color: colorScheme.secondary,
                      )
                    else
                      PlanBadge(
                        icon: Icons.workspace_premium_outlined,
                        label: 'Plan actuel',
                        value: 'NON DEFINI',
                        color: colorScheme.outlineVariant,
                      ),
                    if (quotaUsers != null)
                      PlanBadge(
                        icon: Icons.group_outlined,
                        label: 'Utilisateurs max',
                        value: '$quotaUsers',
                        color: colorScheme.primary,
                      ),
                    if (quotaClients != null)
                      PlanBadge(
                        icon: Icons.handshake_outlined,
                        label: 'Clients max',
                        value: '$quotaClients',
                        color: colorScheme.tertiary,
                      ),
                    if (quotaDocuments != null)
                      PlanBadge(
                        icon: Icons.description_outlined,
                        label: 'Documents actifs',
                        value: '$quotaDocuments',
                        color: colorScheme.tertiaryContainer,
                      ),
                    if (quotaStorageMb != null)
                      PlanBadge(
                        icon: Icons.storage_outlined,
                        label: 'Stockage',
                        value: '${quotaStorageMb} Mo',
                        color: colorScheme.secondaryContainer,
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              Text(
                'Activez de nouvelles briques depuis la marketplace pour enrichir votre environnement.',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PlanMetric extends StatelessWidget {
  const PlanMetric({
    super.key,
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });

  final String value;
  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 12),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(label, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class PlanBadge extends StatelessWidget {
  const PlanBadge({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground =
        color.computeLuminance() > 0.8 ? theme.colorScheme.onSurface : color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: foreground),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: foreground,
                ),
              ),
              Text(
                label,
                style: theme.textTheme.labelSmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SecurityStatusCard extends StatelessWidget {
  const SecurityStatusCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return SizedBox(
      width: 360,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Securite et conformite',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              const SecurityLine(
                icon: Icons.lock_outline,
                label: 'Chiffrement AES-256 au repos et TLS 1.3 en transit.',
              ),
              const SecurityLine(
                icon: Icons.fact_check_outlined,
                label: 'Journalisation continue et traces auditees.',
              ),
              const SecurityLine(
                icon: Icons.group_outlined,
                label:
                    'Isolation stricte par organisation (row level security).',
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: colorScheme.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Activez la MFA et configurez vos politiques RGPD dans les reglages.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SecurityLine extends StatelessWidget {
  const SecurityLine({super.key, required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
        ],
      ),
    );
  }
}

class AdminDpoTable extends StatelessWidget {
  const AdminDpoTable({super.key, required this.rows});

  final List<Map<String, dynamic>> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (rows.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Aucun administrateur ou DPO declare.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Invitez vos administrateurs et collectez les consentements RGPD pour identifier votre referent DPO.',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: 24,
          columns: const [
            DataColumn(label: Text('Profil')),
            DataColumn(label: Text('Roles')),
            DataColumn(label: Text('Consent RGPD')),
            DataColumn(label: Text('Derniere activite')),
            DataColumn(label: Text('Identifiant')),
          ],
          rows: rows.map((row) {
            final displayName =
                _stringValue(row['displayName']) ?? 'Utilisateur';
            final userId = _stringValue(row['userId']) ?? 'n/a';
            final roles = (row['roles'] as List?)?.cast<String>() ?? const [];
            final roleLabel = roles.isEmpty ? 'Non defini' : roles.join(', ');
            final isAdmin = row['isAdmin'] == true;
            final hasConsent = row['hasRgpdConsent'] == true;
            final typeLabel = [
              if (isAdmin) 'Admin',
              if (hasConsent) 'DPO',
            ].join(' & ');
            final typeDisplay = typeLabel.isEmpty ? 'Equipe' : typeLabel;
            final consentIcon = hasConsent
                ? Icons.verified_user_outlined
                : Icons.person_off_outlined;
            final consentColor =
                hasConsent ? colorScheme.primary : colorScheme.outline;
            final consentLabel = hasConsent ? 'Oui' : 'Non';
            final consentedAt =
                _formatIsoDate(_stringValue(row['consentedAt']));
            final joinedAt = _formatIsoDate(_stringValue(row['joinedAt']));
            final lastActivity = consentedAt ?? joinedAt ?? 'N/A';
            final shortId =
                userId.length > 14 ? '${userId.substring(0, 10)}...' : userId;

            return DataRow(
              cells: [
                DataCell(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        displayName,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        typeDisplay,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.outline,
                        ),
                      ),
                    ],
                  ),
                ),
                DataCell(
                  Text(
                    roleLabel,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(consentIcon, size: 18, color: consentColor),
                      const SizedBox(width: 6),
                      Text(
                        consentLabel,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: consentColor,
                        ),
                      ),
                    ],
                  ),
                ),
                DataCell(
                  Text(
                    lastActivity,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                DataCell(
                  Tooltip(
                    message: userId,
                    child: SelectableText(
                      shortId,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}

class ModulesGallery extends StatelessWidget {
  const ModulesGallery({super.key, required this.modules});

  final List<Map<String, dynamic>> modules;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final crossAxisCount = width >= 1100
            ? 3
            : width >= 720
                ? 2
                : 1;
        final childAspectRatio = crossAxisCount == 1 ? 16 / 10 : 3.8 / 3;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: modules.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: childAspectRatio,
          ),
          itemBuilder: (context, index) {
            final module = modules[index];
            final moduleKey = module['module_key']?.toString() ?? 'module';
            final isActive = module['is_active'] == true;
            final activatedAt = module['activated_at']?.toString();
            final deactivatedAt = module['deactivated_at']?.toString();
            final moduleLabel = module['module_label']?.toString();
            final moduleDescription = module['module_description']?.toString();
            final moduleCategory = module['module_category']?.toString();
            return ModuleTile(
              moduleKey: moduleKey,
              moduleLabel: moduleLabel,
              moduleDescription: moduleDescription,
              moduleCategory: moduleCategory,
              isActive: isActive,
              activatedAt: activatedAt,
              deactivatedAt: deactivatedAt,
            );
          },
        );
      },
    );
  }
}

class ModuleTile extends StatelessWidget {
  const ModuleTile({
    super.key,
    required this.moduleKey,
    this.moduleLabel,
    this.moduleDescription,
    this.moduleCategory,
    required this.isActive,
    this.activatedAt,
    this.deactivatedAt,
  });

  final String moduleKey;
  final String? moduleLabel;
  final String? moduleDescription;
  final String? moduleCategory;
  final bool isActive;
  final String? activatedAt;
  final String? deactivatedAt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final fallback = ModuleDemoData.marketplaceModules().firstWhere(
      (module) => module['key'] == moduleKey,
      orElse: () =>
          const {'label': null, 'category': null, 'description': null},
    );
    final label = moduleLabel ?? fallback['label']?.toString() ?? moduleKey;
    final category = moduleCategory ??
        fallback['category']?.toString() ??
        'Categorie non definie';
    final description = moduleDescription ??
        fallback['description']?.toString() ??
        'Activez le module $moduleKey pour automatiser vos routines et suivre vos indicateurs.';
    final formattedActivation = _formatIsoDate(activatedAt);
    final formattedDeactivation = _formatIsoDate(deactivatedAt);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isActive ? Icons.verified_outlined : Icons.pending_outlined,
                  color: isActive ? colorScheme.primary : colorScheme.outline,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        category,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.outline,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isActive ? 'Actif' : 'Inactif',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isActive ? colorScheme.primary : colorScheme.outline,
                  ),
                ),
                if (formattedActivation != null && isActive)
                  Text(
                    'Depuis $formattedActivation',
                    style: theme.textTheme.bodySmall,
                  )
                else if (formattedDeactivation != null && !isActive)
                  Text(
                    'Suspendu le $formattedDeactivation',
                    style: theme.textTheme.bodySmall,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String? _formatIsoDate(String? iso) {
  final value = _stringValue(iso);
  if (value == null || value.isEmpty) return null;
  final parsed = DateTime.tryParse(value);
  final formatted = parsed?.toLocal().toIso8601String();
  return (formatted ?? value).split('T').first;
}

class BillingPanel extends StatelessWidget {
  const BillingPanel({super.key, required this.onExportPdf});

  final VoidCallback onExportPdf;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(Icons.receipt_long_outlined,
                      color: colorScheme.primary),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Facturation et documents',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Exportez vos factures et suivez vos consommations directement depuis votre espace client.',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                FilledButton.icon(
                  onPressed: onExportPdf,
                  icon: const Icon(Icons.picture_as_pdf),
                  label: const Text('Exporter en PDF'),
                ),
                OutlinedButton.icon(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content:
                          Text('Historique des factures bientot disponible.'),
                    ),
                  ),
                  icon: const Icon(Icons.history_toggle_off),
                  label: const Text('Historique'),
                ),
                OutlinedButton.icon(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content:
                          Text('Parametrage des moyens de paiement a venir.'),
                    ),
                  ),
                  icon: const Icon(Icons.account_balance_wallet_outlined),
                  label: const Text('Moyens de paiement'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class EmptyModulesBanner extends StatelessWidget {
  const EmptyModulesBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: colorScheme.surfaceContainerHighest,
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Aucun module actif pour le moment.',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 6),
          Text(
            'Rendez-vous dans la marketplace pour activer vos premiers modules Oasis.',
          ),
        ],
      ),
    );
  }
}
