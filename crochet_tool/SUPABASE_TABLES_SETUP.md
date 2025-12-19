# Supabase Database Tables Setup

## Required Tables

Based on the app schema, you need these tables in your Supabase database:

### 1. `profiles`
```sql
CREATE TABLE profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id),
  username TEXT,
  theme_preference TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

### 2. `yarn_stash`
```sql
CREATE TABLE yarn_stash (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id),
  brand TEXT NOT NULL,
  colorway TEXT NOT NULL,
  dye_lot TEXT,
  quantity NUMERIC NOT NULL,
  weight TEXT NOT NULL,
  photo_url TEXT,
  notes TEXT,
  purchase_location TEXT,
  purchase_price NUMERIC,
  purchase_date TEXT,
  yardage NUMERIC,
  fiber_content TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

### 3. `projects`
```sql
CREATE TABLE projects (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id),
  title TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'wip',
  pattern_pdf_path TEXT,
  started_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  notes TEXT,
  completed_at TIMESTAMP WITH TIME ZONE,
  pattern_name TEXT,
  pattern_designer TEXT,
  difficulty TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

### 4. `counters`
```sql
CREATE TABLE counters (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  label TEXT NOT NULL,
  current_count INTEGER NOT NULL DEFAULT 0,
  max_count INTEGER,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

### 5. `shopping_list`
```sql
CREATE TABLE shopping_list (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id),
  item_name TEXT NOT NULL,
  category TEXT,
  quantity TEXT,
  notes TEXT,
  is_completed BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

### 6. `queue`
```sql
CREATE TABLE queue (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id),
  item_type TEXT NOT NULL, -- 'project' or 'pattern'
  item_id UUID NOT NULL,
  item_title TEXT NOT NULL,
  position INTEGER NOT NULL DEFAULT 0,
  notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

### 7. `patterns`
```sql
CREATE TABLE patterns (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id),
  title TEXT NOT NULL,
  designer TEXT,
  difficulty TEXT, -- 'beginner', 'intermediate', 'advanced'
  category TEXT, -- 'amigurumi', 'blanket', 'garment', etc.
  pattern_url TEXT,
  pattern_file_path TEXT,
  photo_url TEXT,
  notes TEXT,
  is_public BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

### 8. `file_uploads` (for offline upload queue)
```sql
CREATE TABLE file_uploads (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id),
  local_path TEXT NOT NULL,
  bucket TEXT NOT NULL,
  remote_path TEXT,
  file_type TEXT NOT NULL, -- 'image', 'pdf', etc.
  status TEXT NOT NULL DEFAULT 'pending', -- 'pending', 'uploading', 'completed', 'failed'
  entity_type TEXT, -- 'yarn', 'pattern', 'project'
  entity_id UUID,
  error_message TEXT,
  progress INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

## Row Level Security (RLS) Policies

You'll need to set up RLS policies so users can only access their own data:

### Enable RLS on all tables:
```sql
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE yarn_stash ENABLE ROW LEVEL SECURITY;
ALTER TABLE projects ENABLE ROW LEVEL SECURITY;
ALTER TABLE counters ENABLE ROW LEVEL SECURITY;
ALTER TABLE shopping_list ENABLE ROW LEVEL SECURITY;
ALTER TABLE queue ENABLE ROW LEVEL SECURITY;
ALTER TABLE patterns ENABLE ROW LEVEL SECURITY;
ALTER TABLE file_uploads ENABLE ROW LEVEL SECURITY;
```

### Example RLS Policy (for yarn_stash):
```sql
-- Users can only see their own yarn stash
CREATE POLICY "Users can view own yarn stash"
  ON yarn_stash FOR SELECT
  USING (auth.uid() = user_id);

-- Users can insert their own yarn stash
CREATE POLICY "Users can insert own yarn stash"
  ON yarn_stash FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Users can update their own yarn stash
CREATE POLICY "Users can update own yarn stash"
  ON yarn_stash FOR UPDATE
  USING (auth.uid() = user_id);

-- Users can delete their own yarn stash
CREATE POLICY "Users can delete own yarn stash"
  ON yarn_stash FOR DELETE
  USING (auth.uid() = user_id);
```

Apply similar policies to all other tables (profiles, projects, counters, shopping_list, queue, patterns, file_uploads).

## How to Verify Tables in Supabase Dashboard

1. **Go to your Supabase Dashboard**: https://app.supabase.com
2. **Select your project**
3. **Click on "Table Editor" in the left sidebar**
4. **You should see all your tables listed**

## Quick Verification Query

You can also run this SQL query in the SQL Editor to see all tables:

```sql
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
ORDER BY table_name;
```

This will show you all tables in your public schema.

