import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from 'npm:@supabase/supabase-js@2';

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "GET, POST, PUT, DELETE, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type, Authorization, X-Client-Info, Apikey",
};

interface PatternData {
  title?: string;
  designer?: string;
  description?: string;
  imageUrl?: string;
  savedImageUrl?: string;
  photoUrls?: string[];
  savedPhotoUrls?: string[];
  thumbnailUrl?: string;
  yarnWeight?: string;
  hookSize?: string;
  hookSizes?: string[];
  yardage?: string;
  difficulty?: string;
  category?: string;
  notes?: string;
  sourceUrl: string;
  gauge?: string;
  finishedDimensions?: string;
  suggestedYarns?: Array<{ brand?: string; name?: string; colorway?: string }>;
  craft?: string;
  published?: string;
  language?: string;
  patternFileUrl?: string;
  savedPatternFileUrl?: string;
  isFree?: boolean;
  purchaseUrl?: string;
}

function isRavelryUrl(url: string): boolean {
  return url.includes('ravelry.com/patterns/');
}

function extractRavelryPatternId(url: string): string | null {
  const match = url.match(/\/patterns\/library\/([^\/\?]+)/i);
  return match ? match[1] : null;
}

async function fetchRavelryPattern(patternId: string): Promise<PatternData | null> {
  const username = Deno.env.get('RAVELRY_USERNAME');
  const password = Deno.env.get('RAVELRY_PASSWORD');

  if (!username || !password) {
    console.log('Ravelry credentials not configured, falling back to HTML parsing');
    return null;
  }

  try {
    const auth = btoa(`${username}:${password}`);
    const apiUrl = `https://api.ravelry.com/patterns/${patternId}.json`;

    const response = await fetch(apiUrl, {
      headers: {
        'Authorization': `Basic ${auth}`,
        'Accept': 'application/json',
      },
    });

    if (!response.ok) {
      console.error(`Ravelry API error: ${response.status} ${response.statusText}`);
      return null;
    }

    const json = await response.json();
    const pattern = json.pattern;

    if (!pattern) {
      return null;
    }

    const data: PatternData = {
      title: pattern.name,
      designer: pattern.pattern_author?.name,
      description: pattern.notes_html?.replace(/<[^>]*>/g, '').substring(0, 500),
      imageUrl: pattern.first_photo?.medium_url || pattern.first_photo?.small_url,
      sourceUrl: `https://www.ravelry.com/patterns/library/${patternId}`,
      category: pattern.pattern_categories?.[0]?.name,
      difficulty: pattern.difficulty_average ? getDifficultyLabel(pattern.difficulty_average) : undefined,
      craft: pattern.craft?.name,
      language: pattern.languages?.[0],
      published: pattern.published ? new Date(pattern.published).getFullYear().toString() : undefined,
      isFree: pattern.free || false,
      purchaseUrl: pattern.permalink,
    };

    // Extract all photo URLs from photos array
    if (pattern.photos && Array.isArray(pattern.photos)) {
      data.photoUrls = pattern.photos
        .slice(0, 10)
        .map((photo: any) => photo.medium2_url || photo.medium_url || photo.small_url)
        .filter(Boolean);

      if (data.photoUrls.length > 0) {
        data.thumbnailUrl = data.photoUrls[0];
      }
    }

    // Extract pattern file download URL if available
    if (pattern.download_location && pattern.download_location.url) {
      data.patternFileUrl = pattern.download_location.url;
    } else if (pattern.pdf_url) {
      data.patternFileUrl = pattern.pdf_url;
    }

    // Hook/Needle sizes
    if (pattern.pattern_needle_sizes && pattern.pattern_needle_sizes.length > 0) {
      data.hookSizes = pattern.pattern_needle_sizes.map((size: any) => {
        if (size.us) return `US ${size.us}`;
        if (size.metric) return `${size.metric}mm`;
        return size.name || '';
      }).filter(Boolean);
      data.hookSize = data.hookSizes[0];
    }

    // Yardage
    if (pattern.yardage_max) {
      if (pattern.yardage_min && pattern.yardage_min !== pattern.yardage_max) {
        data.yardage = `${pattern.yardage_min}-${pattern.yardage_max}`;
      } else {
        data.yardage = String(pattern.yardage_max);
      }
    }

    // Yarn weight
    if (pattern.yarn_weight) {
      data.yarnWeight = pattern.yarn_weight.name;
    }

    // Gauge
    if (pattern.gauge) {
      data.gauge = `${pattern.gauge} stitches and ${pattern.row_gauge || '?'} rows = 4 inches`;
    } else if (pattern.gauge_description) {
      data.gauge = pattern.gauge_description;
    }

    // Finished dimensions/sizes
    if (pattern.sizes_available) {
      data.finishedDimensions = pattern.sizes_available;
    }

    // Suggested yarns
    if (pattern.packs && pattern.packs.length > 0) {
      data.suggestedYarns = pattern.packs.map((pack: any) => ({
        brand: pack.yarn_name?.split(' ')[0],
        name: pack.yarn_name,
        colorway: pack.colorway,
      }));
    }

    const notesLines = [];
    if (pattern.free) {
      notesLines.push('Free pattern');
    }
    if (pattern.craft?.name) {
      notesLines.push(`Craft: ${pattern.craft.name}`);
    }
    if (pattern.pattern_type?.name) {
      notesLines.push(`Type: ${pattern.pattern_type.name}`);
    }
    if (notesLines.length > 0) {
      data.notes = notesLines.join(' • ');
    }

    return data;
  } catch (error) {
    console.error('Error fetching from Ravelry API:', error);
    return null;
  }
}

function getDifficultyLabel(average: number): string {
  if (average <= 2) return 'beginner';
  if (average <= 4) return 'easy';
  if (average <= 6) return 'intermediate';
  if (average <= 8) return 'intermediate';
  return 'advanced';
}

function normalizeDifficulty(difficulty: string | undefined): string | undefined {
  if (!difficulty) return undefined;

  const normalized = difficulty.toLowerCase().trim();

  if (normalized.includes('beginner') || normalized.includes('easy')) {
    return 'beginner';
  }
  if (normalized.includes('intermediate')) {
    return 'intermediate';
  }
  if (normalized.includes('advanced') || normalized.includes('expert') || normalized.includes('experienced')) {
    return 'advanced';
  }

  return undefined;
}

function extractMetaTags(html: string): Record<string, string> {
  const meta: Record<string, string> = {};
  
  const ogTitleMatch = html.match(/<meta[^>]*property=["']og:title["'][^>]*content=["']([^"']*)["']/i);
  if (ogTitleMatch) meta.ogTitle = ogTitleMatch[1];
  
  const ogDescMatch = html.match(/<meta[^>]*property=["']og:description["'][^>]*content=["']([^"']*)["']/i);
  if (ogDescMatch) meta.ogDescription = ogDescMatch[1];
  
  const ogImageMatch = html.match(/<meta[^>]*property=["']og:image["'][^>]*content=["']([^"']*)["']/i);
  if (ogImageMatch) meta.ogImage = ogImageMatch[1];
  
  const titleMatch = html.match(/<title[^>]*>([^<]*)<\/title>/i);
  if (titleMatch) meta.title = titleMatch[1];
  
  const descMatch = html.match(/<meta[^>]*name=["']description["'][^>]*content=["']([^"']*)["']/i);
  if (descMatch) meta.description = descMatch[1];
  
  return meta;
}

function parseRavelryPattern(html: string, url: string): PatternData {
  const meta = extractMetaTags(html);
  const data: PatternData = { sourceUrl: url };

  data.title = meta.ogTitle || meta.title;
  data.description = meta.ogDescription || meta.description;
  data.imageUrl = meta.ogImage;

  const designerMatch = html.match(/by\s+<a[^>]*>([^<]+)<\/a>/i) ||
                        html.match(/"author"[^>]*>\s*<[^>]*>([^<]+)</i);
  if (designerMatch) data.designer = designerMatch[1].trim();

  const yarnWeightMatch = html.match(/Yarn weight[^:]*:\s*(?:<[^>]*>)?([^<\n]+)/i);
  if (yarnWeightMatch) data.yarnWeight = yarnWeightMatch[1].trim();

  const hookMatch = html.match(/Needle size[^:]*:\s*(?:<[^>]*>)?([^<\n]+)/i) ||
                    html.match(/Hook size[^:]*:\s*(?:<[^>]*>)?([^<\n]+)/i) ||
                    html.match(/(?:US\s+)?([A-Z]\s*\/\s*\d+(?:\.\d+)?\s*mm)/i);
  if (hookMatch) data.hookSize = hookMatch[1].trim();

  const yardageMatch = html.match(/Yardage[^:]*:\s*(?:<[^>]*>)?(\d+)\s*-?\s*(\d+)?\s*yards?/i) ||
                       html.match(/(\d+)\s*-?\s*(\d+)?\s*yards?/i);
  if (yardageMatch) {
    data.yardage = yardageMatch[2] ? `${yardageMatch[1]}-${yardageMatch[2]}` : yardageMatch[1];
  }

  const gaugeMatch = html.match(/Gauge[^:]*:\s*(?:<[^>]*>)?([^<\n]+(?:stitches|st)[^<\n]*)/i);
  if (gaugeMatch) data.gauge = gaugeMatch[1].trim();

  const sizesMatch = html.match(/Sizes available[^:]*:\s*(?:<[^>]*>)?([^<\n]+)/i);
  if (sizesMatch) data.finishedDimensions = sizesMatch[1].trim();

  const craftMatch = html.match(/Craft[^:]*:\s*(?:<[^>]*>)?([^<\n]+)/i);
  if (craftMatch) data.craft = craftMatch[1].trim();

  const difficultyMatch = html.match(/Difficulty[^:]*:\s*(?:<[^>]*>)?([^<\n]+)/i);
  if (difficultyMatch) data.difficulty = normalizeDifficulty(difficultyMatch[1].trim());

  const categoryMatch = html.match(/Category[^:]*:\s*(?:<[^>]*>)?([^<\n]+)/i) ||
                        html.match(/"category"[^>]*>\s*<[^>]*>([^<]+)/i);
  if (categoryMatch) data.category = categoryMatch[1].trim();

  return data;
}

function parseGeneralPattern(html: string, url: string): PatternData {
  const meta = extractMetaTags(html);
  const data: PatternData = { sourceUrl: url };
  
  data.title = meta.ogTitle || meta.title;
  data.description = meta.ogDescription || meta.description;
  data.imageUrl = meta.ogImage;
  
  const designerMatch = html.match(/(?:by|designed by|author)\s*:?\s*<[^>]*>([^<]+)</i) ||
                        html.match(/(?:by|designed by|author)\s*:?\s*([A-Z][a-z]+\s+[A-Z][a-z]+)/i);
  if (designerMatch) data.designer = designerMatch[1].trim();
  
  const hookMatch = html.match(/(?:hook|crochet hook)\s*(?:size)?\s*:?\s*([A-Z]\s*\/\s*\d+(?:\.\d+)?\s*mm|\d+(?:\.\d+)?\s*mm)/i);
  if (hookMatch) data.hookSize = hookMatch[1].trim();
  
  const yarnWeightMatch = html.match(/(?:yarn weight|weight)\s*:?\s*<[^>]*>([^<]+)</i) ||
                          html.match(/(?:DK|Worsted|Fingering|Bulky|Sport|Aran|Lace)\s*(?:weight)?/i);
  if (yarnWeightMatch) data.yarnWeight = yarnWeightMatch[1] || yarnWeightMatch[0].trim();
  
  const yardageMatch = html.match(/(\d+)\s*(?:-\s*(\d+))?\s*(?:yards?|meters?)/i);
  if (yardageMatch) {
    data.yardage = yardageMatch[2] ? `${yardageMatch[1]}-${yardageMatch[2]}` : yardageMatch[1];
  }
  
  return data;
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response(null, {
      status: 200,
      headers: corsHeaders,
    });
  }

  try {
    const { url, saveImage = false } = await req.json();

    if (!url || typeof url !== 'string') {
      return new Response(
        JSON.stringify({ error: 'URL is required' }),
        {
          status: 400,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      );
    }

    const authHeader = req.headers.get('Authorization');
    if (!authHeader) {
      return new Response(
        JSON.stringify({ error: 'Authorization required' }),
        {
          status: 401,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      );
    }

    const token = authHeader.replace('Bearer ', '');
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_ANON_KEY') ?? ''
    );

    const { data: { user }, error: authError } = await supabase.auth.getUser(token);
    if (authError || !user) {
      return new Response(
        JSON.stringify({ error: 'Invalid token' }),
        {
          status: 401,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      );
    }

    let validUrl: URL;
    try {
      validUrl = new URL(url);
    } catch {
      return new Response(
        JSON.stringify({ error: 'Invalid URL format' }),
        {
          status: 400,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      );
    }

    let patternData: PatternData | null = null;

    if (isRavelryUrl(url)) {
      const patternId = extractRavelryPatternId(url);
      if (patternId) {
        patternData = await fetchRavelryPattern(patternId);
      }

      if (!patternData) {
        console.log('Falling back to HTML parsing for Ravelry pattern');
        const response = await fetch(validUrl.toString(), {
          headers: {
            'User-Agent': 'Mozilla/5.0 (compatible; CrochetStudio/1.0)',
          },
        });

        if (!response.ok) {
          return new Response(
            JSON.stringify({ error: `Failed to fetch URL: ${response.status} ${response.statusText}` }),
            {
              status: 502,
              headers: { ...corsHeaders, 'Content-Type': 'application/json' },
            }
          );
        }

        const html = await response.text();
        patternData = parseRavelryPattern(html, url);
      }
    } else {
      const response = await fetch(validUrl.toString(), {
        headers: {
          'User-Agent': 'Mozilla/5.0 (compatible; CrochetStudio/1.0)',
        },
      });

      if (!response.ok) {
        return new Response(
          JSON.stringify({ error: `Failed to fetch URL: ${response.status} ${response.statusText}` }),
          {
            status: 502,
            headers: { ...corsHeaders, 'Content-Type': 'application/json' },
          }
        );
      }

      const html = await response.text();
      patternData = parseGeneralPattern(html, url);
    }

    if (!patternData) {
      return new Response(
        JSON.stringify({ error: 'Failed to extract pattern data' }),
        {
          status: 500,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      );
    }

    return new Response(
      JSON.stringify({ success: true, data: patternData }),
      {
        status: 200,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      }
    );
    
  } catch (error) {
    console.error('Error parsing pattern URL:', error);
    return new Response(
      JSON.stringify({ error: error.message || 'Failed to parse pattern URL' }),
      {
        status: 500,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      }
    );
  }
});

