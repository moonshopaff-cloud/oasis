class AppRoutePath {
  static const login = '/login';
  static const register = '/register';
  static const verifyEmail = '/verify-email';
  static const resetPassword = '/reset-password';
  static const legal = '/legal';
  static const legalTerms = '/legal/terms';
  static const legalPrivacy = '/legal/privacy';

  static const consent = '/consent';

  static const onboardingOrgCreate = '/onboarding/create-org';
  static const onboardingOrgPrefs = '/onboarding/preferences';

  static const dashboard = '/dashboard';
  static const clients = '/clients';
  static const clientEdit = '/clients/edit';
  static const products = '/products';
  static const productEdit = '/products/edit';
  static const quotes = '/documents/quotes';
  static const quoteEdit = '/documents/quotes/edit';
  static const orders = '/documents/orders';
  static const orderEdit = '/documents/orders/edit';
  static const invoices = '/documents/invoices';
  static const invoiceEdit = '/documents/invoices/edit';
  static const invoicePdf = '/documents/invoices/pdf';
  static const exports = '/exports';
  static const exportsHistory = '/exports/history';
  static const marketplace = '/marketplace';
  static const marketplaceDetail = '/marketplace/detail';
  static const marketplaceCheckout = '/marketplace/checkout';
  static const account = '/account';
  static const settingsOrgProfile = '/settings/org';
  static const settingsUsers = '/settings/users';
  static const settingsTaxes = '/settings/taxes';
  static const settingsBranding = '/settings/branding';
  static const settingsPrivacy = '/settings/privacy';
  static const rgpdRequest = '/rgpd/requests';
  static const rgpdStatus = '/rgpd/status';
  static const adminAudit = '/admin/audit';
  static const adminLogs = '/admin/logs';
  static const adminApiKeys = '/admin/api-keys';
  static const adminReports = '/admin/reports';
  static const adminCompliance = '/admin/compliance';
  static const adminLimits = '/admin/limits';
  static const adminMarketplace = '/admin/marketplace';
  static const adminDashboard = '/admin/dashboard';
  static const adminIaMonitor = '/admin/ia-monitor';
  static const adminSeo = '/admin/seo';
  static const aiAssistant = '/ai/assistant';
  static const changelog = '/dashboard/changelog';
  static const status = '/dashboard/status';
  static const support = '/support';

  // AI
  static const aiCopilot = '/ai/copilot';
  static const aiWatchdog = '/ai/watchdog';
  static const aiMarketplace = '/ai/marketplace';

  // Marketing & Static Pages (v2026.1)
  static const pricing = '/pricing';
  static const about = '/about';
  static const marketplace2026 =
      '/marketplace-2026'; // New catalog-based marketplace
  static const account2026 =
      '/account-2026'; // New account page with quotas & RGPD

  // Billing
  static const billing = '/billing';
  static const billingInvoices = '/billing/invoices';
  static const billingPaymentMethods = '/billing/payment-methods';
  static const billingPayments = '/billing/payments';
  static const billingSubscription = '/billing/subscription';
  static const billingSubscriptionChange = '/billing/subscription/change';
  static const billingSubscriptionCancel = '/billing/subscription/cancel';

  // Profile
  static const profile = '/profile';
  static const profileSecurity = '/profile/security';
  static const profileNotifications = '/profile/notifications';
  static const profileSessions = '/profile/sessions';
  static const profileApiKeys = '/profile/api-keys';

  // Team
  static const team = '/team';
  static const teamInvite = '/team/invite';
  static const teamPermissions = '/team/permissions';
  static const teamGroups = '/team/groups';

  // Modules
  static const modulesActive = '/modules/active';
  static const modulesHistory = '/modules/history';

  // Analytics
  static const analyticsUsage = '/analytics/usage';
  static const analyticsFinancial = '/analytics/financial';
  static const analyticsCustom = '/analytics/custom';

  // Support (extended)
  static const helpKb = '/help/kb';
  static const supportTickets = '/support/tickets';
  static const supportTicketsNew = '/support/tickets/new';
  static const supportChat = '/support/chat';

  // Misc
  static const search = '/search';
  static const favorites = '/favorites';
  static const trash = '/trash';

  // POS (Point de vente)
  static const posDashboard = '/pos';
  static const posCart = '/pos/cart';
  static const posCheckout = '/pos/checkout';
  static const posHistory = '/pos/history';

  // Inventory (Inventaire)
  static const inventoryDashboard = '/inventory';
  static const inventoryList = '/inventory/list';
  static const inventoryMovements = '/inventory/movements';
  static const inventoryAdjustments = '/inventory/adjustments';

  // Accounting (Comptabilité)
  static const accountingDashboard = '/accounting';
  static const accountingJournal = '/accounting/journal';
  static const accountingLedger = '/accounting/ledger';
  static const accountingReports = '/accounting/reports';

  // Menu (Restaurant)
  static const menuDashboard = '/menu';
  static const menuItems = '/menu/items';
  static const menuCategories = '/menu/categories';
  static const menuPricing = '/menu/pricing';

  // Tables (Restaurant)
  static const tablesDashboard = '/tables';
  static const tablesFloorPlan = '/tables/floor-plan';
  static const tablesReservations = '/tables/reservations';
  static const tablesStatus = '/tables/status';
}
