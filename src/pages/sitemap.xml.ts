import type { APIRoute } from "astro";
import { getTools, getCategories } from "@/lib/supabase";

const SITE = "https://switchthestack.com";

function url(path: string, priority: string, changefreq: string) {
  return `  <url>
    <loc>${SITE}${path}</loc>
    <changefreq>${changefreq}</changefreq>
    <priority>${priority}</priority>
  </url>`;
}

export const GET: APIRoute = async () => {
  const [tools, categories] = await Promise.all([getTools(), getCategories()]);

  // Generate comparison pairs within same category
  const comparePaths: string[] = [];
  const seen = new Set<string>();
  for (const a of tools) {
    for (const b of tools) {
      if (a.id === b.id || a.category_id !== b.category_id) continue;
      const key = [a.slug, b.slug].sort().join("--");
      if (seen.has(key)) continue;
      seen.add(key);
      comparePaths.push(`/compare/${a.slug}-vs-${b.slug}`);
    }
  }

  const staticPages = [
    url("/", "1.0", "daily"),
    url("/tools", "0.9", "daily"),
  ];

  const categoryPages = categories.map((c) =>
    url(`/category/${c.slug}`, "0.8", "weekly")
  );

  const toolPages = tools.map((t) =>
    url(`/tools/${t.slug}`, "0.8", "weekly")
  );

  const alternativePages = tools.map((t) =>
    url(`/alternatives/${t.slug}`, "0.7", "weekly")
  );

  const comparePages = comparePaths.map((p) => url(p, "0.6", "monthly"));

  const allUrls = [
    ...staticPages,
    ...categoryPages,
    ...toolPages,
    ...alternativePages,
    ...comparePages,
  ].join("\n");

  const xml = `<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
${allUrls}
</urlset>`;

  return new Response(xml, {
    headers: {
      "Content-Type": "application/xml",
      "Cache-Control": "public, max-age=3600",
    },
  });
};
