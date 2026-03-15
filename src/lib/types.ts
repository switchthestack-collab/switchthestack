export interface Category {
  id: number;
  name: string;
  slug: string;
  description: string;
  icon_name: string;
  tool_count: number;
}

export interface Tool {
  id: number;
  name: string;
  slug: string;
  tagline: string;
  description: string;
  website_url: string;
  logo_url: string | null;
  pricing_type: "free" | "freemium" | "paid" | "contact";
  starting_price_usd: number | null;
  category_id: number;
  category?: Category;
  founded_year: number | null;
  is_featured: boolean;
  created_at: string;
}

export interface ToolFeature {
  id: number;
  tool_id: number;
  feature_name: string;
  has_feature: boolean;
  notes: string | null;
}

export interface Alternative {
  id: number;
  tool_id: number;
  alternative_tool_id: number;
  rank: number;
  tool?: Tool;
  alternative_tool?: Tool;
}

export interface SEOProps {
  title: string;
  description: string;
  canonical: string;
  ogImage?: string;
  noindex?: boolean;
  jsonLd?: object | object[];
}
