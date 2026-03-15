import { useState, useMemo, useEffect } from "react";
import Fuse from "fuse.js";

interface Tool {
  name: string;
  slug: string;
  tagline: string;
  logo_url: string | null;
  pricing_type: string;
  category?: { name: string; slug: string };
}

interface Props {
  tools: Tool[];
  placeholder?: string;
}

export default function SearchBar({ tools, placeholder = "Search 50+ SaaS tools..." }: Props) {
  const [query, setQuery] = useState("");
  const [isOpen, setIsOpen] = useState(false);

  const fuse = useMemo(
    () =>
      new Fuse(tools, {
        keys: [
          { name: "name", weight: 0.5 },
          { name: "tagline", weight: 0.3 },
          { name: "category.name", weight: 0.2 },
        ],
        threshold: 0.3,
        includeScore: true,
      }),
    [tools]
  );

  const results = useMemo(() => {
    if (query.trim().length < 2) return [];
    return fuse.search(query).slice(0, 8);
  }, [query, fuse]);

  useEffect(() => {
    setIsOpen(results.length > 0);
  }, [results]);

  // Close on escape
  useEffect(() => {
    const handler = (e: KeyboardEvent) => {
      if (e.key === "Escape") setIsOpen(false);
    };
    window.addEventListener("keydown", handler);
    return () => window.removeEventListener("keydown", handler);
  }, []);

  const pricingColors: Record<string, string> = {
    free: "text-green-600 bg-green-50",
    freemium: "text-blue-600 bg-blue-50",
    paid: "text-gray-600 bg-gray-50",
    contact: "text-purple-600 bg-purple-50",
  };

  return (
    <div className="relative w-full max-w-2xl mx-auto">
      <div className="relative">
        <svg
          className="absolute left-4 top-1/2 -translate-y-1/2 w-5 h-5 text-gray-400"
          fill="none"
          viewBox="0 0 24 24"
          stroke="currentColor"
        >
          <path
            strokeLinecap="round"
            strokeLinejoin="round"
            strokeWidth={2}
            d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z"
          />
        </svg>
        <input
          type="search"
          value={query}
          onChange={(e) => setQuery(e.target.value)}
          onFocus={() => results.length > 0 && setIsOpen(true)}
          placeholder={placeholder}
          className="w-full pl-12 pr-4 py-4 text-base rounded-xl border border-gray-200 bg-white shadow-sm focus:outline-none focus:ring-2 focus:ring-brand-500 focus:border-transparent"
          aria-label="Search SaaS tools"
          aria-expanded={isOpen}
          aria-autocomplete="list"
          role="combobox"
        />
        {query && (
          <button
            onClick={() => { setQuery(""); setIsOpen(false); }}
            className="absolute right-4 top-1/2 -translate-y-1/2 text-gray-400 hover:text-gray-600"
            aria-label="Clear search"
          >
            <svg className="w-5 h-5" fill="none" viewBox="0 0 24 24" stroke="currentColor">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M6 18L18 6M6 6l12 12" />
            </svg>
          </button>
        )}
      </div>

      {isOpen && results.length > 0 && (
        <div
          className="absolute top-full left-0 right-0 mt-2 bg-white rounded-xl border border-gray-100 shadow-xl z-50 overflow-hidden"
          role="listbox"
        >
          {results.map(({ item: tool }) => (
            <a
              key={tool.slug}
              href={`/tools/${tool.slug}`}
              className="flex items-center gap-3 px-4 py-3 hover:bg-gray-50 transition-colors group"
              role="option"
              aria-selected="false"
            >
              <div className="w-9 h-9 rounded-lg bg-gray-50 border border-gray-100 flex items-center justify-center flex-shrink-0 overflow-hidden">
                {tool.logo_url ? (
                  <img src={tool.logo_url} alt="" className="w-7 h-7 object-contain" />
                ) : (
                  <span className="text-sm font-bold text-gray-300">
                    {tool.name.charAt(0)}
                  </span>
                )}
              </div>
              <div className="flex-1 min-w-0">
                <div className="flex items-center gap-2">
                  <span className="font-medium text-gray-900 group-hover:text-brand-700 transition-colors">
                    {tool.name}
                  </span>
                  <span
                    className={`text-xs px-2 py-0.5 rounded-full font-medium ${
                      pricingColors[tool.pricing_type] ?? pricingColors.paid
                    }`}
                  >
                    {tool.pricing_type}
                  </span>
                </div>
                <p className="text-xs text-gray-500 truncate">{tool.tagline}</p>
              </div>
              {tool.category && (
                <span className="text-xs text-gray-400 flex-shrink-0">{tool.category.name}</span>
              )}
            </a>
          ))}
          <div className="border-t border-gray-50 px-4 py-2.5">
            <a
              href={`/tools?q=${encodeURIComponent(query)}`}
              className="text-sm text-brand-600 hover:text-brand-700 font-medium"
            >
              See all results for "{query}" →
            </a>
          </div>
        </div>
      )}
    </div>
  );
}
