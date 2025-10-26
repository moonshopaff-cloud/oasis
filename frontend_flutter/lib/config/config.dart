// ignore_for_file: constant_identifier_names

const OASIS_SUPABASE_URL = String.fromEnvironment(
  'SUPABASE_URL',
  defaultValue: 'http://127.0.0.1:8000',
);

const OASIS_SUPABASE_ANON_KEY = String.fromEnvironment(
  'SUPABASE_ANON_KEY',
  defaultValue: 'sb_publishable_ACJWlzQHlZjBrEguHvfOxg_3BJgxAaH',
);

const OASIS_BRAND_NAME = String.fromEnvironment(
  'OASIS_BRAND_NAME',
  defaultValue: 'Oasis SaaS 2025',
);

const STRIPE_PUBLIC_KEY = String.fromEnvironment(
  'STRIPE_PUBLIC_KEY',
  defaultValue: '',
);

const OASIS_AI_API_KEY = String.fromEnvironment(
  'OASIS_AI_API_KEY',
  defaultValue: '',
);
