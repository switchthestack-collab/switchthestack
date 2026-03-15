-- =============================================================================
-- SwitchTheStack — Supabase Schema & Seed Data
-- Run this in your Supabase SQL editor to get started
-- =============================================================================

-- ── Tables ────────────────────────────────────────────────────────────────────

create table if not exists categories (
  id          serial primary key,
  name        text not null,
  slug        text not null unique,
  description text not null default '',
  icon_name   text not null default 'productivity',
  tool_count  integer not null default 0
);

create table if not exists tools (
  id                  serial primary key,
  name                text not null,
  slug                text not null unique,
  tagline             text not null,
  description         text not null default '',
  website_url         text not null,
  logo_url            text,
  pricing_type        text not null check (pricing_type in ('free','freemium','paid','contact')),
  starting_price_usd  integer,
  category_id         integer references categories(id) on delete set null,
  founded_year        integer,
  is_featured         boolean not null default false,
  created_at          timestamptz not null default now()
);

create table if not exists tool_features (
  id           serial primary key,
  tool_id      integer not null references tools(id) on delete cascade,
  feature_name text not null,
  has_feature  boolean not null default true,
  notes        text
);

create table if not exists alternatives (
  id                    serial primary key,
  tool_id               integer not null references tools(id) on delete cascade,
  alternative_tool_id   integer not null references tools(id) on delete cascade,
  rank                  integer not null default 1,
  unique (tool_id, alternative_tool_id)
);

-- ── Indexes ───────────────────────────────────────────────────────────────────

create index if not exists tools_category_idx on tools(category_id);
create index if not exists tools_slug_idx on tools(slug);
create index if not exists alternatives_tool_idx on alternatives(tool_id);

-- ── Categories ────────────────────────────────────────────────────────────────

insert into categories (name, slug, description, icon_name, tool_count) values
  ('CRM',          'crm',          'Customer Relationship Management tools to track leads, contacts, and deals.',                       'crm',          8),
  ('Analytics',    'analytics',    'Data analytics and business intelligence platforms to understand your metrics.',                    'analytics',     6),
  ('Marketing',    'marketing',    'Email marketing, automation, and campaign management tools.',                                       'marketing',     7),
  ('Dev Tools',    'devtools',     'Developer tools, CI/CD, error tracking, and infrastructure.',                                      'devtools',      8),
  ('HR',           'hr',           'Human resources, recruiting, and people management platforms.',                                    'hr',            5),
  ('Finance',      'finance',      'Accounting, invoicing, and financial management software.',                                        'finance',       5),
  ('Support',      'support',      'Customer support, helpdesk, and live chat solutions.',                                             'support',       5),
  ('Productivity', 'productivity', 'Project management, collaboration, and note-taking tools to keep teams aligned.',                  'productivity',  8)
on conflict (slug) do nothing;

-- ── Tools ─────────────────────────────────────────────────────────────────────

-- CRM (category_id = 1)
insert into tools (name, slug, tagline, description, website_url, logo_url, pricing_type, starting_price_usd, category_id, is_featured) values
  ('Salesforce',   'salesforce',   'The world''s #1 CRM platform',                           'Salesforce is the leading cloud-based CRM platform trusted by companies of all sizes. It offers sales automation, marketing tools, customer service, and a powerful app ecosystem.',      'https://salesforce.com',   'https://logo.clearbit.com/salesforce.com',   'contact', null, 1, true),
  ('HubSpot',      'hubspot',      'Grow better with HubSpot''s all-in-one CRM',             'HubSpot offers a free CRM with powerful marketing, sales, and service hubs. It''s the go-to choice for inbound marketing and small-to-mid sized teams.',                                  'https://hubspot.com',      'https://logo.clearbit.com/hubspot.com',      'freemium', 45, 1, true),
  ('Pipedrive',    'pipedrive',    'The CRM built for sales teams',                          'Pipedrive is a sales-focused CRM designed to help small teams manage pipelines visually. It''s known for simplicity and ease of use.',                                                   'https://pipedrive.com',    'https://logo.clearbit.com/pipedrive.com',    'paid', 15, 1, false),
  ('Zoho CRM',     'zoho-crm',     'CRM software for growing businesses',                   'Zoho CRM provides a comprehensive set of sales and marketing features at a competitive price. It''s part of the broader Zoho ecosystem.',                                                 'https://zoho.com/crm',     'https://logo.clearbit.com/zoho.com',         'freemium', 14, 1, false),
  ('Close',        'close',        'The CRM built for inside sales',                        'Close is a sales engagement CRM built specifically for inside sales teams. It combines email, SMS, and calling into a single platform.',                                                  'https://close.com',        'https://logo.clearbit.com/close.com',        'paid', 49, 1, false),
  ('Attio',        'attio',        'The next generation CRM for modern teams',              'Attio is a flexible, data-driven CRM that lets you build custom workflows. It''s popular with fast-growing startups.',                                                                     'https://attio.com',        'https://logo.clearbit.com/attio.com',        'freemium', 29, 1, false)
on conflict (slug) do nothing;

-- Analytics (category_id = 2)
insert into tools (name, slug, tagline, description, website_url, logo_url, pricing_type, starting_price_usd, category_id, is_featured) values
  ('Mixpanel',     'mixpanel',     'Product analytics for modern teams',                    'Mixpanel helps teams understand user behaviour with event-based analytics, funnels, and retention reports. Best for product and growth teams.',                                            'https://mixpanel.com',     'https://logo.clearbit.com/mixpanel.com',     'freemium', 20, 2, true),
  ('Amplitude',    'amplitude',    'Digital analytics for product teams',                   'Amplitude provides deep product analytics with cohort analysis, behavioural segmentation, and experimentation tools.',                                                                     'https://amplitude.com',    'https://logo.clearbit.com/amplitude.com',    'freemium', 49, 2, true),
  ('Heap',         'heap',         'Auto-capture every user action',                       'Heap automatically captures all user interactions so you never miss data. It''s popular for retroactive analysis without needing to pre-define events.',                                    'https://heap.io',          'https://logo.clearbit.com/heap.io',          'freemium', 0, 2, false),
  ('PostHog',      'posthog',      'Open-source product analytics',                        'PostHog is an open-source analytics suite that includes session recording, feature flags, A/B testing, and funnels — all self-hostable.',                                                   'https://posthog.com',      'https://logo.clearbit.com/posthog.com',      'free', null, 2, false),
  ('Plausible',    'plausible',    'Privacy-friendly web analytics',                       'Plausible is a lightweight, open-source web analytics tool that doesn''t use cookies or track personal data. A great Google Analytics alternative.',                                       'https://plausible.io',     'https://logo.clearbit.com/plausible.io',     'paid', 9, 2, false)
on conflict (slug) do nothing;

-- Marketing (category_id = 3)
insert into tools (name, slug, tagline, description, website_url, logo_url, pricing_type, starting_price_usd, category_id, is_featured) values
  ('Mailchimp',    'mailchimp',    'Email marketing for everyone',                          'Mailchimp is one of the most popular email marketing platforms, offering automation, landing pages, and audience management. A go-to for small businesses.',                              'https://mailchimp.com',    'https://logo.clearbit.com/mailchimp.com',    'freemium', 13, 3, false),
  ('ActiveCampaign','activecampaign','Marketing automation & email marketing',             'ActiveCampaign combines email marketing, automation, and CRM in one platform. It''s known for powerful automation workflows.',                                                             'https://activecampaign.com','https://logo.clearbit.com/activecampaign.com','paid', 29, 3, true),
  ('Brevo',        'brevo',        'Email, SMS & marketing automation',                    'Brevo (formerly Sendinblue) is a full-featured marketing platform offering email, SMS, chat, and CRM at a competitive price.',                                                             'https://brevo.com',        'https://logo.clearbit.com/brevo.com',        'freemium', 25, 3, false),
  ('Klaviyo',      'klaviyo',      'The platform for e-commerce marketing',               'Klaviyo specialises in email and SMS marketing for e-commerce brands. It has deep integrations with Shopify and WooCommerce.',                                                             'https://klaviyo.com',      'https://logo.clearbit.com/klaviyo.com',      'freemium', 20, 3, false),
  ('ConvertKit',   'convertkit',   'Email marketing for creators',                        'ConvertKit (now Kit) is the email marketing platform built for bloggers, podcasters, and online creators. It focuses on simple automations and subscriber tagging.',                       'https://convertkit.com',   'https://logo.clearbit.com/convertkit.com',   'freemium', 9, 3, false)
on conflict (slug) do nothing;

-- Dev Tools (category_id = 4)
insert into tools (name, slug, tagline, description, website_url, logo_url, pricing_type, starting_price_usd, category_id, is_featured) values
  ('GitHub',       'github',       'Where the world builds software',                      'GitHub is the world''s largest code hosting platform, offering repositories, CI/CD with Actions, project management, and collaboration tools.',                                            'https://github.com',       'https://logo.clearbit.com/github.com',       'freemium', 4, 4, true),
  ('Sentry',       'sentry',       'Application monitoring and error tracking',            'Sentry provides real-time error monitoring for applications. It supports dozens of languages and frameworks, with actionable stack traces and performance monitoring.',                    'https://sentry.io',        'https://logo.clearbit.com/sentry.io',        'freemium', 26, 4, true),
  ('Datadog',      'datadog',      'Cloud monitoring and observability',                   'Datadog is a monitoring and analytics platform for cloud infrastructure, applications, and logs. Essential for DevOps and SRE teams.',                                                      'https://datadoghq.com',    'https://logo.clearbit.com/datadoghq.com',    'paid', 15, 4, false),
  ('Vercel',       'vercel',       'Build and deploy the best web experiences',            'Vercel is a cloud platform for frontend developers. It provides instant deployments, edge functions, and a global CDN, optimised for Next.js and modern frameworks.',                     'https://vercel.com',       'https://logo.clearbit.com/vercel.com',       'freemium', 20, 4, false),
  ('Supabase',     'supabase',     'The open source Firebase alternative',                'Supabase is an open-source backend platform built on Postgres. It provides authentication, storage, real-time subscriptions, and auto-generated APIs.',                                    'https://supabase.com',     'https://logo.clearbit.com/supabase.com',     'freemium', 25, 4, true),
  ('Linear',       'linear',       'The issue tracker for high-performance teams',        'Linear is a modern project management tool built for software teams. It focuses on speed, keyboard shortcuts, and clean design. Popular with engineering-led startups.',                   'https://linear.app',       'https://logo.clearbit.com/linear.app',       'freemium', 8, 4, false)
on conflict (slug) do nothing;

-- HR (category_id = 5)
insert into tools (name, slug, tagline, description, website_url, logo_url, pricing_type, starting_price_usd, category_id, is_featured) values
  ('Rippling',     'rippling',     'HR, IT, and Finance in one platform',                 'Rippling is a powerful HR platform that unifies payroll, benefits, device management, and app provisioning. Popular with fast-growing companies.',                                          'https://rippling.com',     'https://logo.clearbit.com/rippling.com',     'contact', null, 5, true),
  ('Gusto',        'gusto',        'Payroll, benefits, and HR for modern businesses',     'Gusto simplifies payroll, benefits, and HR for small and medium businesses. It''s known for its intuitive interface and full-service payroll.',                                             'https://gusto.com',        'https://logo.clearbit.com/gusto.com',        'paid', 40, 5, false),
  ('BambooHR',     'bamboohr',     'HR software for small and medium businesses',        'BambooHR is an all-in-one HR platform covering applicant tracking, onboarding, performance management, and time tracking.',                                                                 'https://bamboohr.com',     'https://logo.clearbit.com/bamboohr.com',     'contact', null, 5, false),
  ('Greenhouse',   'greenhouse',   'Applicant tracking for talent acquisition',          'Greenhouse is a leading recruiting software that helps companies attract, interview, and hire top talent. It integrates with over 400 HR tools.',                                            'https://greenhouse.io',    'https://logo.clearbit.com/greenhouse.io',    'contact', null, 5, false)
on conflict (slug) do nothing;

-- Finance (category_id = 6)
insert into tools (name, slug, tagline, description, website_url, logo_url, pricing_type, starting_price_usd, category_id, is_featured) values
  ('QuickBooks',   'quickbooks',   'Accounting software for small businesses',            'QuickBooks is the most widely used accounting software for small businesses in the US. It handles invoicing, expenses, payroll, and tax preparation.',                                     'https://quickbooks.intuit.com','https://logo.clearbit.com/intuit.com',  'paid', 30, 6, false),
  ('Xero',         'xero',         'Beautiful business accounting software',              'Xero is a cloud-based accounting platform popular with small businesses and accountants. It offers invoicing, bank reconciliation, and payroll.',                                           'https://xero.com',         'https://logo.clearbit.com/xero.com',         'paid', 15, 6, false),
  ('Stripe',       'stripe',       'Financial infrastructure for the internet',           'Stripe provides payment processing, billing, and financial infrastructure for businesses of all sizes. Widely used by SaaS companies for subscription billing.',                           'https://stripe.com',       'https://logo.clearbit.com/stripe.com',       'paid', 0, 6, true),
  ('Brex',         'brex',         'Financial services for growing businesses',          'Brex offers corporate cards, expense management, and banking tailored to startups and high-growth companies.',                                                                               'https://brex.com',         'https://logo.clearbit.com/brex.com',         'free', null, 6, false)
on conflict (slug) do nothing;

-- Support (category_id = 7)
insert into tools (name, slug, tagline, description, website_url, logo_url, pricing_type, starting_price_usd, category_id, is_featured) values
  ('Zendesk',      'zendesk',      'The complete customer service platform',              'Zendesk is the market-leading customer support platform with ticketing, live chat, analytics, and self-service portals.',                                                                   'https://zendesk.com',      'https://logo.clearbit.com/zendesk.com',      'paid', 55, 7, false),
  ('Intercom',     'intercom',     'AI-first customer service platform',                 'Intercom provides in-app messaging, live chat, and a powerful AI chatbot (Fin) to handle customer support at scale.',                                                                       'https://intercom.com',     'https://logo.clearbit.com/intercom.com',     'paid', 39, 7, true),
  ('Freshdesk',    'freshdesk',    'Helpdesk software for delightful customer support',  'Freshdesk is a cloud-based helpdesk platform with ticketing, automation, and self-service portals. A popular Zendesk alternative.',                                                         'https://freshdesk.com',    'https://logo.clearbit.com/freshdesk.com',    'freemium', 15, 7, false),
  ('Crisp',        'crisp',        'Messaging platform for startups and SMBs',           'Crisp is a customer messaging platform with live chat, email, and a shared inbox — great for small teams looking for an affordable Intercom alternative.',                                  'https://crisp.chat',       'https://logo.clearbit.com/crisp.chat',       'freemium', 25, 7, false)
on conflict (slug) do nothing;

-- Productivity (category_id = 8)
insert into tools (name, slug, tagline, description, website_url, logo_url, pricing_type, starting_price_usd, category_id, is_featured) values
  ('Notion',       'notion',       'The connected workspace for your notes, docs & projects', 'Notion is an all-in-one workspace for notes, wikis, databases, and project management. Loved by startups and knowledge workers.',                                                      'https://notion.so',        'https://logo.clearbit.com/notion.so',        'freemium', 8, 8, true),
  ('Slack',        'slack',        'Your productivity platform',                         'Slack is the leading team communication platform with channels, direct messages, and thousands of app integrations.',                                                                        'https://slack.com',        'https://logo.clearbit.com/slack.com',        'freemium', 7, 8, true),
  ('Asana',        'asana',        'Work management for teams',                          'Asana is a project and task management tool that helps teams plan, track, and complete work. Popular with marketing and ops teams.',                                                         'https://asana.com',        'https://logo.clearbit.com/asana.com',        'freemium', 10, 8, false),
  ('Loom',         'loom',         'Video messaging for work',                           'Loom lets you record and share video messages quickly. It''s used for async communication, demos, and feedback.',                                                                           'https://loom.com',         'https://logo.clearbit.com/loom.com',         'freemium', 12, 8, false),
  ('Confluence',   'confluence',   'The wiki and team collaboration tool',               'Confluence by Atlassian is a wiki and documentation tool used by engineering and ops teams to create and share knowledge.',                                                                 'https://atlassian.com/software/confluence', 'https://logo.clearbit.com/atlassian.com', 'freemium', 5, 8, false),
  ('Airtable',     'airtable',     'Part spreadsheet, part database, all powerful',      'Airtable combines the simplicity of a spreadsheet with the power of a database. It''s highly customisable and popular for tracking projects, content calendars, and CRMs.',               'https://airtable.com',     'https://logo.clearbit.com/airtable.com',     'freemium', 10, 8, false)
on conflict (slug) do nothing;

-- ── Tool Features ─────────────────────────────────────────────────────────────
-- Sample features for popular tools (used in comparison pages)

-- Salesforce features
insert into tool_features (tool_id, feature_name, has_feature)
select id, feat, true from tools, (values
  ('Contact Management'),
  ('Pipeline Management'),
  ('Email Integration'),
  ('Mobile App'),
  ('Custom Reports'),
  ('API Access'),
  ('Workflow Automation'),
  ('Third-party Integrations')
) as feats(feat)
where slug = 'salesforce'
on conflict do nothing;

-- HubSpot features
insert into tool_features (tool_id, feature_name, has_feature)
select t.id, feat, val from tools t, (values
  ('Contact Management',    true),
  ('Pipeline Management',   true),
  ('Email Integration',     true),
  ('Mobile App',            true),
  ('Custom Reports',        true),
  ('API Access',            true),
  ('Workflow Automation',   true),
  ('Third-party Integrations', true)
) as feats(feat, val)
where t.slug = 'hubspot'
on conflict do nothing;

-- Notion vs Confluence features
insert into tool_features (tool_id, feature_name, has_feature)
select t.id, feat, val from tools t, (values
  ('Real-time Collaboration', true),
  ('Database / Tables',       true),
  ('Templates',               true),
  ('Offline Mode',            false),
  ('Version History',         true),
  ('Guest Access',            true),
  ('API Access',              true)
) as feats(feat, val)
where t.slug = 'notion'
on conflict do nothing;

insert into tool_features (tool_id, feature_name, has_feature)
select t.id, feat, val from tools t, (values
  ('Real-time Collaboration', true),
  ('Database / Tables',       false),
  ('Templates',               true),
  ('Offline Mode',            false),
  ('Version History',         true),
  ('Guest Access',            false),
  ('API Access',              true)
) as feats(feat, val)
where t.slug = 'confluence'
on conflict do nothing;

-- Slack vs Teams features
insert into tool_features (tool_id, feature_name, has_feature)
select t.id, feat, val from tools t, (values
  ('Video Calls',             true),
  ('Screen Sharing',          true),
  ('File Sharing',            true),
  ('Thread Replies',          true),
  ('Workflow Automation',     true),
  ('Guest Accounts',          true),
  ('Message Search',          true)
) as feats(feat, val)
where t.slug = 'slack'
on conflict do nothing;

-- ── Alternatives ──────────────────────────────────────────────────────────────

-- Salesforce alternatives: HubSpot, Pipedrive, Zoho CRM, Close
insert into alternatives (tool_id, alternative_tool_id, rank)
select s.id, a.id, row_number() over ()
from tools s, tools a
where s.slug = 'salesforce'
  and a.slug in ('hubspot','pipedrive','zoho-crm','close','attio')
on conflict do nothing;

-- HubSpot alternatives: Salesforce, ActiveCampaign, Pipedrive
insert into alternatives (tool_id, alternative_tool_id, rank)
select s.id, a.id, row_number() over ()
from tools s, tools a
where s.slug = 'hubspot'
  and a.slug in ('salesforce','pipedrive','zoho-crm','activecampaign','close')
on conflict do nothing;

-- Notion alternatives: Confluence, Airtable
insert into alternatives (tool_id, alternative_tool_id, rank)
select s.id, a.id, row_number() over ()
from tools s, tools a
where s.slug = 'notion'
  and a.slug in ('confluence','airtable','asana')
on conflict do nothing;

-- Intercom alternatives: Zendesk, Freshdesk, Crisp
insert into alternatives (tool_id, alternative_tool_id, rank)
select s.id, a.id, row_number() over ()
from tools s, tools a
where s.slug = 'intercom'
  and a.slug in ('zendesk','freshdesk','crisp')
on conflict do nothing;

-- Zendesk alternatives
insert into alternatives (tool_id, alternative_tool_id, rank)
select s.id, a.id, row_number() over ()
from tools s, tools a
where s.slug = 'zendesk'
  and a.slug in ('intercom','freshdesk','crisp')
on conflict do nothing;

-- Amplitude alternatives
insert into alternatives (tool_id, alternative_tool_id, rank)
select s.id, a.id, row_number() over ()
from tools s, tools a
where s.slug = 'amplitude'
  and a.slug in ('mixpanel','posthog','heap','plausible')
on conflict do nothing;

-- Mixpanel alternatives
insert into alternatives (tool_id, alternative_tool_id, rank)
select s.id, a.id, row_number() over ()
from tools s, tools a
where s.slug = 'mixpanel'
  and a.slug in ('amplitude','posthog','heap','plausible')
on conflict do nothing;
