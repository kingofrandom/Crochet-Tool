-- Quick SQL script to verify all required tables exist
-- Run this in Supabase SQL Editor

-- Check if all required tables exist
SELECT 
  table_name,
  CASE 
    WHEN table_name IN (
      'profiles', 'yarn_stash', 'projects', 'counters', 
      'shopping_list', 'queue', 'patterns', 'file_uploads'
    ) THEN '✅ Required'
    ELSE '⚠️  Optional'
  END as status
FROM information_schema.tables 
WHERE table_schema = 'public' 
  AND table_name IN (
    'profiles', 'yarn_stash', 'projects', 'counters', 
    'shopping_list', 'queue', 'patterns', 'file_uploads'
  )
ORDER BY table_name;

-- Check table columns for yarn_stash (example)
SELECT 
  column_name,
  data_type,
  is_nullable
FROM information_schema.columns
WHERE table_schema = 'public' 
  AND table_name = 'yarn_stash'
ORDER BY ordinal_position;

-- Check if RLS is enabled
SELECT 
  tablename,
  CASE 
    WHEN rowsecurity THEN '✅ Enabled'
    ELSE '❌ Disabled'
  END as rls_status
FROM pg_tables
WHERE schemaname = 'public'
  AND tablename IN (
    'profiles', 'yarn_stash', 'projects', 'counters', 
    'shopping_list', 'queue', 'patterns', 'file_uploads'
  )
ORDER BY tablename;

