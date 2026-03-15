import { createClient } from "@supabase/supabase-js";
import type { Category, Tool, ToolFeature, Alternative } from "./types";

const supabaseUrl = import.meta.env.PUBLIC_SUPABASE_URL;
const supabaseAnonKey = import.meta.env.PUBLIC_SUPABASE_ANON_KEY;

const isConfigured =
  supabaseUrl &&
  supabaseAnonKey &&
  !supabaseUrl.includes("placeholder") &&
  !supabaseAnonKey.includes("placeholder");

const supabase = isConfigured
  ? createClient(supabaseUrl!, supabaseAnonKey!)
  : null;

// ── Fallback helpers ──────────────────────────────────────────────────────────

async function fromSupabaseOrSeed<T>(
  supabaseQuery: () => Promise<T>,
  seedFallback: () => Promise<T>
): Promise<T> {
  if (supabase) {
    return supabaseQuery();
  }
  return seedFallback();
}

// ── Categories ────────────────────────────────────────────────────────────────

export async function getCategories(): Promise<Category[]> {
  return fromSupabaseOrSeed(
    async () => {
      const { data, error } = await supabase!.from("categories").select("*").order("name");
      if (error) throw error;
      return data ?? [];
    },
    async () => {
      const { categories } = await import("@/data/seed");
      return [...categories].sort((a, b) => a.name.localeCompare(b.name));
    }
  );
}

export async function getCategoryBySlug(slug: string): Promise<Category | null> {
  return fromSupabaseOrSeed(
    async () => {
      const { data } = await supabase!.from("categories").select("*").eq("slug", slug).single();
      return data ?? null;
    },
    async () => {
      const { categories } = await import("@/data/seed");
      return categories.find((c) => c.slug === slug) ?? null;
    }
  );
}

// ── Tools ─────────────────────────────────────────────────────────────────────

export async function getTools(): Promise<Tool[]> {
  return fromSupabaseOrSeed(
    async () => {
      const { data, error } = await supabase!
        .from("tools")
        .select("*, category:categories(*)")
        .order("is_featured", { ascending: false })
        .order("name");
      if (error) throw error;
      return data ?? [];
    },
    async () => {
      const { tools } = await import("@/data/seed");
      return [...tools].sort((a, b) => {
        if (a.is_featured !== b.is_featured) return a.is_featured ? -1 : 1;
        return a.name.localeCompare(b.name);
      });
    }
  );
}

export async function getFeaturedTools(): Promise<Tool[]> {
  return fromSupabaseOrSeed(
    async () => {
      const { data, error } = await supabase!
        .from("tools")
        .select("*, category:categories(*)")
        .eq("is_featured", true)
        .limit(9);
      if (error) throw error;
      return data ?? [];
    },
    async () => {
      const { tools } = await import("@/data/seed");
      return tools.filter((t) => t.is_featured).slice(0, 9);
    }
  );
}

export async function getToolBySlug(slug: string): Promise<Tool | null> {
  return fromSupabaseOrSeed(
    async () => {
      const { data } = await supabase!
        .from("tools")
        .select("*, category:categories(*)")
        .eq("slug", slug)
        .single();
      return data ?? null;
    },
    async () => {
      const { tools } = await import("@/data/seed");
      return tools.find((t) => t.slug === slug) ?? null;
    }
  );
}

export async function getToolsByCategory(categoryId: number): Promise<Tool[]> {
  return fromSupabaseOrSeed(
    async () => {
      const { data, error } = await supabase!
        .from("tools")
        .select("*, category:categories(*)")
        .eq("category_id", categoryId)
        .order("is_featured", { ascending: false })
        .order("name");
      if (error) throw error;
      return data ?? [];
    },
    async () => {
      const { tools } = await import("@/data/seed");
      return tools
        .filter((t) => t.category_id === categoryId)
        .sort((a, b) => {
          if (a.is_featured !== b.is_featured) return a.is_featured ? -1 : 1;
          return a.name.localeCompare(b.name);
        });
    }
  );
}

// ── Features ──────────────────────────────────────────────────────────────────

export async function getToolFeatures(toolId: number): Promise<ToolFeature[]> {
  return fromSupabaseOrSeed(
    async () => {
      const { data, error } = await supabase!
        .from("tool_features")
        .select("*")
        .eq("tool_id", toolId)
        .order("feature_name");
      if (error) throw error;
      return data ?? [];
    },
    async () => {
      const { toolFeatures } = await import("@/data/seed");
      return toolFeatures
        .filter((f) => f.tool_id === toolId)
        .sort((a, b) => a.feature_name.localeCompare(b.feature_name));
    }
  );
}

export async function getFeaturesForTools(toolIds: number[]): Promise<ToolFeature[]> {
  return fromSupabaseOrSeed(
    async () => {
      const { data, error } = await supabase!
        .from("tool_features")
        .select("*")
        .in("tool_id", toolIds)
        .order("feature_name");
      if (error) throw error;
      return data ?? [];
    },
    async () => {
      const { toolFeatures } = await import("@/data/seed");
      return toolFeatures
        .filter((f) => toolIds.includes(f.tool_id))
        .sort((a, b) => a.feature_name.localeCompare(b.feature_name));
    }
  );
}

// ── Alternatives ──────────────────────────────────────────────────────────────

export async function getAlternativesForTool(toolId: number): Promise<Tool[]> {
  return fromSupabaseOrSeed(
    async () => {
      const { data, error } = await supabase!
        .from("alternatives")
        .select("alternative_tool:tools!alternatives_alternative_tool_id_fkey(*, category:categories(*))")
        .eq("tool_id", toolId)
        .order("rank");
      if (error) throw error;
      return (data ?? []).map((row: any) => row.alternative_tool).filter(Boolean);
    },
    async () => {
      const { alternatives, tools } = await import("@/data/seed");
      return alternatives
        .filter((a) => a.tool_id === toolId)
        .sort((a, b) => a.rank - b.rank)
        .map((a) => tools.find((t) => t.id === a.alternative_tool_id))
        .filter((t): t is Tool => t !== undefined);
    }
  );
}
