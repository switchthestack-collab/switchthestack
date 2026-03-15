import type { Tool, Category } from "./types";

const SITE_URL = import.meta.env.PUBLIC_SITE_URL ?? "https://switchthestack.com";
const SITE_NAME = "SwitchTheStack";

export function getSiteUrl(path = "") {
  return `${SITE_URL}${path}`;
}

// ── JSON-LD generators ────────────────────────────────────────────────────────

export function websiteJsonLd() {
  return {
    "@context": "https://schema.org",
    "@type": "WebSite",
    name: SITE_NAME,
    url: SITE_URL,
    description: "Discover and compare the best SaaS tools for your business.",
    potentialAction: {
      "@type": "SearchAction",
      target: {
        "@type": "EntryPoint",
        urlTemplate: `${SITE_URL}/tools?q={search_term_string}`,
      },
      "query-input": "required name=search_term_string",
    },
  };
}

export function softwareApplicationJsonLd(tool: Tool) {
  return {
    "@context": "https://schema.org",
    "@type": "SoftwareApplication",
    name: tool.name,
    url: tool.website_url,
    description: tool.description,
    applicationCategory: "BusinessApplication",
    operatingSystem: "Web",
    offers:
      tool.pricing_type === "free"
        ? { "@type": "Offer", price: "0", priceCurrency: "USD" }
        : tool.starting_price_usd
        ? {
            "@type": "Offer",
            price: tool.starting_price_usd.toString(),
            priceCurrency: "USD",
          }
        : undefined,
  };
}

export function itemListJsonLd(tools: Tool[], listName: string, listUrl: string) {
  return {
    "@context": "https://schema.org",
    "@type": "ItemList",
    name: listName,
    url: listUrl,
    numberOfItems: tools.length,
    itemListElement: tools.map((tool, i) => ({
      "@type": "ListItem",
      position: i + 1,
      name: tool.name,
      url: getSiteUrl(`/tools/${tool.slug}`),
    })),
  };
}

export function breadcrumbJsonLd(crumbs: { name: string; url: string }[]) {
  return {
    "@context": "https://schema.org",
    "@type": "BreadcrumbList",
    itemListElement: crumbs.map((crumb, i) => ({
      "@type": "ListItem",
      position: i + 1,
      name: crumb.name,
      item: crumb.url,
    })),
  };
}

export function articleJsonLd(opts: {
  title: string;
  description: string;
  url: string;
  datePublished?: string;
}) {
  return {
    "@context": "https://schema.org",
    "@type": "Article",
    headline: opts.title,
    description: opts.description,
    url: opts.url,
    publisher: {
      "@type": "Organization",
      name: SITE_NAME,
      url: SITE_URL,
    },
    datePublished: opts.datePublished ?? new Date().toISOString(),
  };
}

// ── Title / description helpers ───────────────────────────────────────────────

export function toolPageMeta(tool: Tool) {
  return {
    title: `${tool.name} Review, Pricing & Alternatives 2025 — ${SITE_NAME}`,
    description: `${tool.tagline}. Explore ${tool.name} pricing, features, and the best alternatives. Updated 2025.`,
  };
}

export function categoryPageMeta(category: Category) {
  return {
    title: `Best ${category.name} Software in 2025 — ${SITE_NAME}`,
    description: `Compare the top ${category.name} tools and software. Find the right ${category.name} solution for your business. Updated 2025.`,
  };
}

export function comparePageMeta(toolA: Tool, toolB: Tool) {
  return {
    title: `${toolA.name} vs ${toolB.name}: Full Comparison 2025 — ${SITE_NAME}`,
    description: `Compare ${toolA.name} and ${toolB.name} side-by-side. Pricing, features, and which is right for your team. Updated 2025.`,
  };
}

export function alternativesPageMeta(tool: Tool) {
  return {
    title: `Best ${tool.name} Alternatives in 2025 (Free & Paid) — ${SITE_NAME}`,
    description: `Looking to switch from ${tool.name}? Discover the top ${tool.name} alternatives with pricing, features, and honest comparisons.`,
  };
}
