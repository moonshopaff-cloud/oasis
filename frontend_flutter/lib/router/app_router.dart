import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/pages/account/my_account_page.dart';
import 'package:oasis/pages/admin/audit_log_page.dart';
import 'package:oasis/pages/admin/app_logs_page.dart';
import 'package:oasis/pages/admin/api_keys_page.dart';
import 'package:oasis/pages/admin/limits_quota_page.dart';
import 'package:oasis/modules/reporting/presentation/pages/admin_reports_page.dart';
import 'package:oasis/modules/legal/presentation/pages/privacy_settings_page.dart';
import 'package:oasis/modules/legal/presentation/pages/admin_compliance_page.dart';
import 'package:oasis/pages/admin/admin_marketplace_page.dart';
import 'package:oasis/pages/admin/admin_dashboard_page.dart';
import 'package:oasis/pages/admin/admin_ia_monitor_page.dart';
import 'package:oasis/pages/admin/admin_seo_page.dart';
import 'package:oasis/pages/ai/ai_assistant_page.dart';
import 'package:oasis/pages/ai_copilot_page.dart';
import 'package:oasis/pages/ai_watchdog_dashboard.dart';
import 'package:oasis/pages/ai_marketplace_page.dart';
import 'package:oasis/pages/auth/consent_page.dart';
import 'package:oasis/pages/auth/login_page.dart';
import 'package:oasis/pages/auth/register_page.dart';
import 'package:oasis/pages/auth/reset_password_page.dart';
import 'package:oasis/pages/auth/verify_email_page.dart';
import 'package:oasis/pages/clients/client_edit_page.dart';
import 'package:oasis/pages/clients/clients_list_page.dart';
import 'package:oasis/pages/dashboard/dashboard_page.dart';
import 'package:oasis/pages/dashboard/changelog_page.dart';
import 'package:oasis/pages/documents/invoice_edit_page.dart';
import 'package:oasis/pages/documents/invoice_view_pdf_page.dart';
import 'package:oasis/pages/documents/invoices_list_page.dart';
import 'package:oasis/pages/documents/order_edit_page.dart';
import 'package:oasis/pages/documents/orders_list_page.dart';
import 'package:oasis/pages/documents/quote_edit_page.dart';
import 'package:oasis/pages/documents/quotes_list_page.dart';
import 'package:oasis/pages/exports/exports_history_page.dart';
import 'package:oasis/pages/exports/exports_page.dart';
import 'package:oasis/pages/marketplace/module_checkout_page.dart';
import 'package:oasis/pages/marketplace/module_detail_page.dart';
import 'package:oasis/pages/marketplace_plus_page.dart';
import 'package:oasis/pages/legal/legal_home_page.dart';
import 'package:oasis/pages/legal/privacy_page.dart';
import 'package:oasis/pages/legal/terms_page.dart';
import 'package:oasis/pages/onboarding/org_create_page.dart';
import 'package:oasis/pages/onboarding/org_prefs_page.dart';
import 'package:oasis/pages/products/product_edit_page.dart';
import 'package:oasis/pages/products/products_list_page.dart';
import 'package:oasis/pages/rgpd/rgpd_request_page.dart';
import 'package:oasis/pages/rgpd/rgpd_status_page.dart';
import 'package:oasis/pages/settings/branding_pdf_page.dart';
import 'package:oasis/pages/settings/org_profile_page.dart';
import 'package:oasis/pages/settings/taxes_currency_page.dart';
import 'package:oasis/pages/settings/users_roles_page.dart';
import 'package:oasis/pages/status/status_page.dart';
import 'package:oasis/pages/support/help_page.dart';
import 'package:oasis/pages/support/help_kb_page.dart';
import 'package:oasis/pages/support/support_tickets_page.dart';
import 'package:oasis/pages/support/support_chat_page.dart';
import 'package:oasis/pages/support/support_ticket_new_page.dart';
import 'package:oasis/pages/billing/billing_dashboard_page.dart';
import 'package:oasis/pages/billing/invoices_history_page.dart';
import 'package:oasis/pages/billing/invoice_detail_page.dart';
import 'package:oasis/pages/billing/payment_methods_page.dart';
import 'package:oasis/pages/billing/payments_history_page.dart';
import 'package:oasis/pages/billing/subscription_details_page.dart';
import 'package:oasis/pages/billing/subscription_change_page.dart';
import 'package:oasis/pages/billing/subscription_cancel_page.dart';
import 'package:oasis/pages/modules/modules_active_page.dart';
import 'package:oasis/pages/modules/modules_history_page.dart';
import 'package:oasis/pages/team/team_page.dart';
import 'package:oasis/pages/team/team_invite_page.dart';
import 'package:oasis/pages/team/team_permissions_page.dart';
import 'package:oasis/pages/team/team_groups_page.dart';
import 'package:oasis/pages/search/search_page.dart';
import 'package:oasis/pages/profile/profile_edit_page.dart';
import 'package:oasis/pages/profile/security_page.dart';
import 'package:oasis/pages/profile/notifications_page.dart';
import 'package:oasis/pages/profile/sessions_page.dart';
import 'package:oasis/pages/profile/api_keys_page.dart' as profile;
import 'package:oasis/pages/pos/pos_dashboard.dart';
import 'package:oasis/pages/pos/pos_cart.dart';
import 'package:oasis/pages/pos/pos_checkout.dart';
import 'package:oasis/pages/pos/pos_history.dart';
import 'package:oasis/pages/inventory/inventory_dashboard.dart';
import 'package:oasis/pages/inventory/inventory_list.dart';
import 'package:oasis/pages/inventory/inventory_movements.dart';
import 'package:oasis/pages/inventory/inventory_adjustments.dart';
import 'package:oasis/pages/accounting/accounting_dashboard.dart';
import 'package:oasis/pages/accounting/accounting_journal.dart';
import 'package:oasis/pages/accounting/accounting_ledger.dart';
import 'package:oasis/pages/accounting/accounting_reports.dart';
import 'package:oasis/pages/restaurant/menu/menu_dashboard.dart';
import 'package:oasis/pages/restaurant/menu/menu_items.dart';
import 'package:oasis/pages/restaurant/menu/menu_categories.dart';
import 'package:oasis/pages/restaurant/menu/menu_pricing.dart';
import 'package:oasis/pages/restaurant/tables/tables_dashboard.dart';
import 'package:oasis/pages/restaurant/tables/tables_floor_plan.dart';
import 'package:oasis/pages/restaurant/tables/tables_reservations.dart';
import 'package:oasis/pages/restaurant/tables/tables_status.dart';
import 'package:oasis/pages/analytics/analytics_usage_page.dart';
import 'package:oasis/pages/analytics/analytics_financial_page.dart';
import 'package:oasis/pages/analytics/analytics_custom_page.dart';
import 'package:oasis/pages/misc/favorites_page.dart';
import 'package:oasis/pages/misc/trash_page.dart';
// v2026.1 - New pages
import 'package:oasis/ui/marketplace/marketplace_page.dart';
import 'package:oasis/ui/marketing/pricing_page.dart';
import 'package:oasis/ui/static/about_page.dart';
import 'package:oasis/ui/account/account_page.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/providers/consent_provider.dart';
import 'package:oasis/providers/modules_provider.dart';
import 'package:oasis/providers/organisation_provider.dart';
import 'package:oasis/router/app_routes.dart';
import 'package:oasis/widgets/app_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier =
      ValueNotifier<AppAuth?>(ref.read(authControllerProvider));

  ref.listen<AppAuth?>(authControllerProvider, (_, next) {
    refreshNotifier.value = next;
  });

  ref.listen<AsyncValue<ConsentRecord?>>(consentProvider, (_, __) {
    refreshNotifier.value = refreshNotifier.value;
  });

  ref.onDispose(refreshNotifier.dispose);

  final publicPaths = <String>{
    AppRoutePath.login,
    AppRoutePath.register,
    AppRoutePath.verifyEmail,
    AppRoutePath.resetPassword,
    AppRoutePath.legal,
    AppRoutePath.legalTerms,
    AppRoutePath.legalPrivacy,
  };

  const redirectAfterAuthPaths = {
    AppRoutePath.login,
    AppRoutePath.register,
    AppRoutePath.resetPassword,
  };

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final consentAsync = ref.read(consentProvider);
      final hasConsent = consentAsync.maybeWhen(
        data: (value) => value?.isComplete ?? false,
        orElse: () => false,
      );
      final path = state.uri.path;
      final isAuthenticated = auth != null;
      final isEmailVerified = auth?.emailVerified ?? false;

      if (!isAuthenticated && !publicPaths.contains(path)) {
        return AppRoutePath.login;
      }

      if (isAuthenticated && redirectAfterAuthPaths.contains(path)) {
        return hasConsent ? AppRoutePath.dashboard : AppRoutePath.consent;
      }

      if (isAuthenticated &&
          !isEmailVerified &&
          path != AppRoutePath.verifyEmail) {
        return AppRoutePath.verifyEmail;
      }

      if (isAuthenticated &&
          !hasConsent &&
          path != AppRoutePath.consent &&
          !consentAsync.isLoading) {
        return AppRoutePath.consent;
      }

      if (isAuthenticated && hasConsent && path == AppRoutePath.consent) {
        return AppRoutePath.dashboard;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        redirect: (context, state) => AppRoutePath.login,
      ),
      GoRoute(
        path: AppRoutePath.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutePath.register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutePath.verifyEmail,
        builder: (context, state) => const VerifyEmailPage(),
      ),
      GoRoute(
        path: AppRoutePath.resetPassword,
        builder: (context, state) => const ResetPasswordPage(),
      ),
      GoRoute(
        path: AppRoutePath.consent,
        builder: (context, state) => const ConsentPage(),
      ),
      GoRoute(
        path: AppRoutePath.legal,
        builder: (context, state) => const LegalHomePage(),
      ),
      GoRoute(
        path: AppRoutePath.legalTerms,
        builder: (context, state) => const TermsPage(),
      ),
      GoRoute(
        path: AppRoutePath.legalPrivacy,
        builder: (context, state) => const PrivacyPage(),
      ),
      GoRoute(
        path: AppRoutePath.onboardingOrgCreate,
        builder: (context, state) => const OrgCreatePage(),
      ),
      GoRoute(
        path: AppRoutePath.onboardingOrgPrefs,
        builder: (context, state) => const OrgPrefsPage(),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            AppShell(state: state, child: child),
        routes: [
          GoRoute(
            path: AppRoutePath.helpKb,
            builder: (context, state) => const HelpKbPage(),
          ),
          GoRoute(
            path: AppRoutePath.dashboard,
            builder: (context, state) => const DashboardPage(),
          ),
          GoRoute(
            path: AppRoutePath.clients,
            builder: (context, state) => const ClientsListPage(),
          ),
          GoRoute(
            path: AppRoutePath.supportTicketsNew,
            builder: (context, state) => const SupportTicketNewPage(),
          ),
          GoRoute(
            path: AppRoutePath.clientEdit,
            builder: (context, state) =>
                ClientEditPage(clientId: state.extra as String?),
          ),
          // === TEAM ===
          GoRoute(
            path: AppRoutePath.team,
            builder: (context, state) => const TeamPage(),
          ),
          GoRoute(
            path: AppRoutePath.teamInvite,
            builder: (context, state) => const TeamInvitePage(),
          ),
          GoRoute(
            path: AppRoutePath.teamPermissions,
            builder: (context, state) => const TeamPermissionsPage(),
          ),
          GoRoute(
            path: AppRoutePath.teamGroups,
            builder: (context, state) => const TeamGroupsPage(),
          ),
          // === SEARCH ===
          GoRoute(
            path: AppRoutePath.search,
            builder: (context, state) => const SearchPage(),
          ),

          // === MISC ===
          GoRoute(
            path: AppRoutePath.favorites,
            builder: (context, state) => const FavoritesPage(),
          ),
          GoRoute(
            path: AppRoutePath.trash,
            builder: (context, state) => const TrashPage(),
          ),

          // === MARKETING & STATIC (v2026.1) ===
          GoRoute(
            path: AppRoutePath.pricing,
            builder: (context, state) => const PricingPage(),
          ),
          GoRoute(
            path: AppRoutePath.about,
            builder: (context, state) => const AboutPage(),
          ),
          GoRoute(
            path: AppRoutePath.marketplace2026,
            builder: (context, state) => const MarketplacePage(),
          ),
          GoRoute(
            path: AppRoutePath.account2026,
            builder: (context, state) => const AccountPage(),
          ),

          GoRoute(
            path: AppRoutePath.products,
            builder: (context, state) => const ProductsListPage(),
          ),
          GoRoute(
            path: AppRoutePath.productEdit,
            builder: (context, state) =>
                ProductEditPage(productId: state.extra as String?),
          ),
          GoRoute(
            path: AppRoutePath.quotes,
            builder: (context, state) => const QuotesListPage(),
          ),
          GoRoute(
            path: AppRoutePath.quoteEdit,
            builder: (context, state) =>
                QuoteEditPage(documentId: state.extra as String?),
          ),
          GoRoute(
            path: AppRoutePath.orders,
            builder: (context, state) => const OrdersListPage(),
          ),
          GoRoute(
            path: AppRoutePath.orderEdit,
            builder: (context, state) =>
                OrderEditPage(documentId: state.extra as String?),
          ),
          GoRoute(
            path: AppRoutePath.invoices,
            builder: (context, state) => const InvoicesListPage(),
          ),
          GoRoute(
            path: AppRoutePath.invoiceEdit,
            builder: (context, state) =>
                InvoiceEditPage(documentId: state.extra as String?),
          ),
          GoRoute(
            path: AppRoutePath.invoicePdf,
            builder: (context, state) =>
                InvoiceViewPdfPage(documentId: state.extra as String?),
          ),
          GoRoute(
            path: AppRoutePath.exports,
            builder: (context, state) => const ExportsPage(),
          ),
          GoRoute(
            path: AppRoutePath.exportsHistory,
            builder: (context, state) => const ExportsHistoryPage(),
          ),
          // === MODULES ===
          GoRoute(
            path: AppRoutePath.modulesActive,
            builder: (context, state) => const ModulesActivePage(),
          ),
          GoRoute(
            path: AppRoutePath.modulesHistory,
            builder: (context, state) => const ModulesHistoryPage(),
          ),
          GoRoute(
            path: AppRoutePath.marketplace,
            builder: (context, state) => const MarketplacePlusPage(),
          ),
          GoRoute(
            path: AppRoutePath.changelog,
            builder: (context, state) => const ChangelogPage(),
          ),
          GoRoute(
            path: AppRoutePath.status,
            builder: (context, state) => const StatusPage(),
          ),
          GoRoute(
            path: AppRoutePath.support,
            builder: (context, state) => const HelpPage(),
          ),
          GoRoute(
            path: AppRoutePath.supportTickets,
            builder: (context, state) => const SupportTicketsPage(),
          ),
          GoRoute(
            path: AppRoutePath.supportChat,
            builder: (context, state) => const SupportChatPage(),
          ),
          // === AI ===
          GoRoute(
            path: AppRoutePath.aiCopilot,
            builder: (context, state) => const AICopilotPage(),
          ),
          GoRoute(
            path: AppRoutePath.aiWatchdog,
            builder: (context, state) => const AIWatchdogDashboardPage(),
          ),
          GoRoute(
            path: AppRoutePath.aiMarketplace,
            builder: (context, state) {
              final orgAsync = ref.watch(organisationProvider);
              return orgAsync.when(
                data: (org) => AIMarketplacePage(companyId: org.id),
                loading: () => const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                ),
                error: (e, _) => Scaffold(
                  body:
                      Center(child: Text('Erreur chargement organisation: $e')),
                ),
              );
            },
          ),
          GoRoute(
            path: AppRoutePath.marketplaceDetail,
            builder: (context, state) {
              final module = state.extra as ModuleSummary?;
              if (module == null) {
                return const MarketplacePlusPage();
              }
              return ModuleDetailPage(module: module);
            },
          ),
          GoRoute(
            path: AppRoutePath.marketplaceCheckout,
            builder: (context, state) {
              final module = state.extra as ModuleSummary?;
              if (module == null) {
                return const MarketplacePlusPage();
              }
              return ModuleCheckoutPage(module: module);
            },
          ),
          GoRoute(
            path: AppRoutePath.account,
            builder: (context, state) => const MyAccountPage(),
          ),
          GoRoute(
            path: AppRoutePath.settingsOrgProfile,
            builder: (context, state) => const OrgProfilePage(),
          ),
          GoRoute(
            path: AppRoutePath.settingsUsers,
            builder: (context, state) => const UsersRolesPage(),
          ),
          GoRoute(
            path: AppRoutePath.settingsTaxes,
            builder: (context, state) => const TaxesCurrencyPage(),
          ),
          GoRoute(
            path: AppRoutePath.settingsBranding,
            builder: (context, state) => const BrandingPdfPage(),
          ),
          GoRoute(
            path: AppRoutePath.settingsPrivacy,
            builder: (context, state) => const PrivacySettingsPage(),
          ),
          GoRoute(
            path: AppRoutePath.rgpdRequest,
            builder: (context, state) => const RgpdRequestPage(),
          ),
          GoRoute(
            path: AppRoutePath.rgpdStatus,
            builder: (context, state) => const RgpdStatusPage(),
          ),
          GoRoute(
            path: AppRoutePath.adminAudit,
            builder: (context, state) => const AuditLogPage(),
          ),
          GoRoute(
            path: AppRoutePath.adminLogs,
            builder: (context, state) => const AppLogsPage(),
          ),
          GoRoute(
            path: AppRoutePath.adminApiKeys,
            builder: (context, state) => const ApiKeysPage(),
          ),
          GoRoute(
            path: AppRoutePath.adminReports,
            builder: (context, state) => const AdminReportsPage(),
          ),
          GoRoute(
            path: AppRoutePath.adminCompliance,
            builder: (context, state) => const AdminCompliancePage(),
          ),
          GoRoute(
            path: AppRoutePath.adminLimits,
            builder: (context, state) => const LimitsQuotaPage(),
          ),
          GoRoute(
            path: AppRoutePath.adminMarketplace,
            builder: (context, state) => const AdminMarketplacePage(),
          ),
          GoRoute(
            path: AppRoutePath.adminDashboard,
            builder: (context, state) => const AdminDashboardPage(),
          ),
          GoRoute(
            path: AppRoutePath.adminIaMonitor,
            builder: (context, state) => const AdminIAMonitorPage(),
          ),
          GoRoute(
            path: AppRoutePath.adminSeo,
            builder: (context, state) => const AdminSEOPage(),
          ),
          GoRoute(
            path: AppRoutePath.aiAssistant,
            builder: (context, state) => const AiAssistantPage(),
          ),

          // === POS (Point de vente) ===
          GoRoute(
            path: AppRoutePath.posDashboard,
            builder: (context, state) => const PosDashboardPage(),
          ),
          GoRoute(
            path: AppRoutePath.posCart,
            builder: (context, state) => const PosCartPage(),
          ),
          GoRoute(
            path: AppRoutePath.posCheckout,
            builder: (context, state) {
              final checkoutData = state.extra as Map<String, dynamic>?;
              return PosCheckoutPage(checkoutData: checkoutData);
            },
          ),
          GoRoute(
            path: AppRoutePath.posHistory,
            builder: (context, state) => const PosHistoryPage(),
          ),

          // === INVENTORY (Inventaire) ===
          GoRoute(
            path: AppRoutePath.inventoryDashboard,
            builder: (context, state) => const InventoryDashboardPage(),
          ),
          GoRoute(
            path: AppRoutePath.inventoryList,
            builder: (context, state) => const InventoryListPage(),
          ),
          GoRoute(
            path: AppRoutePath.inventoryMovements,
            builder: (context, state) => const InventoryMovementsPage(),
          ),
          GoRoute(
            path: AppRoutePath.inventoryAdjustments,
            builder: (context, state) => const InventoryAdjustmentsPage(),
          ),

          // === ACCOUNTING (Comptabilité) ===
          GoRoute(
            path: AppRoutePath.accountingDashboard,
            builder: (context, state) => const AccountingDashboardPage(),
          ),
          GoRoute(
            path: AppRoutePath.accountingJournal,
            builder: (context, state) => const AccountingJournalPage(),
          ),
          GoRoute(
            path: AppRoutePath.accountingLedger,
            builder: (context, state) => const AccountingLedgerPage(),
          ),
          GoRoute(
            path: AppRoutePath.accountingReports,
            builder: (context, state) => const AccountingReportsPage(),
          ),
          // === ANALYTICS (placeholder) ===
          GoRoute(
            path: AppRoutePath.analyticsUsage,
            builder: (context, state) => const AnalyticsUsagePage(),
          ),
          GoRoute(
            path: AppRoutePath.analyticsFinancial,
            builder: (context, state) => const AnalyticsFinancialPage(),
          ),
          GoRoute(
            path: AppRoutePath.analyticsCustom,
            builder: (context, state) => const AnalyticsCustomPage(),
          ),

          // === MENU (Restaurant) ===
          GoRoute(
            path: AppRoutePath.menuDashboard,
            builder: (context, state) => const MenuDashboardPage(),
          ),
          GoRoute(
            path: AppRoutePath.menuItems,
            builder: (context, state) => const MenuItemsPage(),
          ),
          GoRoute(
            path: AppRoutePath.menuCategories,
            builder: (context, state) => const MenuCategoriesPage(),
          ),
          GoRoute(
            path: AppRoutePath.menuPricing,
            builder: (context, state) => const MenuPricingPage(),
          ),

          // === TABLES (Restaurant) ===
          GoRoute(
            path: AppRoutePath.tablesDashboard,
            builder: (context, state) => const TablesDashboardPage(),
          ),
          GoRoute(
            path: AppRoutePath.tablesFloorPlan,
            builder: (context, state) => const TablesFloorPlanPage(),
          ),
          GoRoute(
            path: AppRoutePath.tablesReservations,
            builder: (context, state) => const TablesReservationsPage(),
          ),
          GoRoute(
            path: AppRoutePath.tablesStatus,
            builder: (context, state) => const TablesStatusPage(),
          ),

          // === BILLING ===
          GoRoute(
            path: AppRoutePath.billing,
            builder: (context, state) => const BillingDashboardPage(),
          ),
          GoRoute(
            path: AppRoutePath.billingInvoices,
            builder: (context, state) => const InvoicesHistoryPage(),
          ),
          GoRoute(
            path: '/billing/invoices/:id',
            builder: (context, state) => InvoiceDetailPage(
              invoiceId: state.pathParameters['id'],
            ),
          ),
          GoRoute(
            path: AppRoutePath.billingPaymentMethods,
            builder: (context, state) => const PaymentMethodsPage(),
          ),
          GoRoute(
            path: AppRoutePath.billingPayments,
            builder: (context, state) => const PaymentsHistoryPage(),
          ),
          GoRoute(
            path: AppRoutePath.billingSubscription,
            builder: (context, state) => const SubscriptionDetailsPage(),
          ),
          GoRoute(
            path: AppRoutePath.billingSubscriptionChange,
            builder: (context, state) => const SubscriptionChangePage(),
          ),
          GoRoute(
            path: AppRoutePath.billingSubscriptionCancel,
            builder: (context, state) => const SubscriptionCancelPage(),
          ),

          // === PROFILE ===
          GoRoute(
            path: AppRoutePath.profile,
            builder: (context, state) => const ProfileEditPage(),
          ),
          GoRoute(
            path: AppRoutePath.profileSecurity,
            builder: (context, state) => const SecurityPage(),
          ),
          GoRoute(
            path: AppRoutePath.profileNotifications,
            builder: (context, state) => const NotificationsPage(),
          ),
          GoRoute(
            path: AppRoutePath.profileSessions,
            builder: (context, state) => const SessionsPage(),
          ),
          GoRoute(
            path: AppRoutePath.profileApiKeys,
            builder: (context, state) => const profile.ApiKeysPage(),
          ),
        ],
      ),
    ],
  );
});
