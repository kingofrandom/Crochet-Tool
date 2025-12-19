-- Row Level Security (RLS) Policies for Crochet Studio
-- Run this entire script in Supabase SQL Editor

-- ============================================
-- STEP 1: Enable RLS on all tables
-- ============================================

ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE yarn_stash ENABLE ROW LEVEL SECURITY;
ALTER TABLE projects ENABLE ROW LEVEL SECURITY;
ALTER TABLE counters ENABLE ROW LEVEL SECURITY;
ALTER TABLE shopping_list ENABLE ROW LEVEL SECURITY;
ALTER TABLE queue ENABLE ROW LEVEL SECURITY;
ALTER TABLE patterns ENABLE ROW LEVEL SECURITY;
ALTER TABLE file_uploads ENABLE ROW LEVEL SECURITY;

-- ============================================
-- STEP 2: Create RLS Policies for each table
-- ============================================

-- ============================================
-- PROFILES TABLE
-- ============================================

-- Users can view their own profile
CREATE POLICY "Users can view own profile"
  ON profiles FOR SELECT
  USING (auth.uid() = id);

-- Users can insert their own profile
CREATE POLICY "Users can insert own profile"
  ON profiles FOR INSERT
  WITH CHECK (auth.uid() = id);

-- Users can update their own profile
CREATE POLICY "Users can update own profile"
  ON profiles FOR UPDATE
  USING (auth.uid() = id);

-- Users can delete their own profile
CREATE POLICY "Users can delete own profile"
  ON profiles FOR DELETE
  USING (auth.uid() = id);

-- ============================================
-- YARN_STASH TABLE
-- ============================================

-- Users can view their own yarn stash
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

-- ============================================
-- PROJECTS TABLE
-- ============================================

-- Users can view their own projects
CREATE POLICY "Users can view own projects"
  ON projects FOR SELECT
  USING (auth.uid() = user_id);

-- Users can insert their own projects
CREATE POLICY "Users can insert own projects"
  ON projects FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Users can update their own projects
CREATE POLICY "Users can update own projects"
  ON projects FOR UPDATE
  USING (auth.uid() = user_id);

-- Users can delete their own projects
CREATE POLICY "Users can delete own projects"
  ON projects FOR DELETE
  USING (auth.uid() = user_id);

-- ============================================
-- COUNTERS TABLE
-- ============================================

-- Users can view counters for their own projects
CREATE POLICY "Users can view own counters"
  ON counters FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM projects 
      WHERE projects.id = counters.project_id 
      AND projects.user_id = auth.uid()
    )
  );

-- Users can insert counters for their own projects
CREATE POLICY "Users can insert own counters"
  ON counters FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM projects 
      WHERE projects.id = counters.project_id 
      AND projects.user_id = auth.uid()
    )
  );

-- Users can update counters for their own projects
CREATE POLICY "Users can update own counters"
  ON counters FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM projects 
      WHERE projects.id = counters.project_id 
      AND projects.user_id = auth.uid()
    )
  );

-- Users can delete counters for their own projects
CREATE POLICY "Users can delete own counters"
  ON counters FOR DELETE
  USING (
    EXISTS (
      SELECT 1 FROM projects 
      WHERE projects.id = counters.project_id 
      AND projects.user_id = auth.uid()
    )
  );

-- ============================================
-- SHOPPING_LIST TABLE
-- ============================================

-- Users can view their own shopping list
CREATE POLICY "Users can view own shopping list"
  ON shopping_list FOR SELECT
  USING (auth.uid() = user_id);

-- Users can insert their own shopping list items
CREATE POLICY "Users can insert own shopping list items"
  ON shopping_list FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Users can update their own shopping list items
CREATE POLICY "Users can update own shopping list items"
  ON shopping_list FOR UPDATE
  USING (auth.uid() = user_id);

-- Users can delete their own shopping list items
CREATE POLICY "Users can delete own shopping list items"
  ON shopping_list FOR DELETE
  USING (auth.uid() = user_id);

-- ============================================
-- QUEUE TABLE
-- ============================================

-- Users can view their own queue
CREATE POLICY "Users can view own queue"
  ON queue FOR SELECT
  USING (auth.uid() = user_id);

-- Users can insert their own queue items
CREATE POLICY "Users can insert own queue items"
  ON queue FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Users can update their own queue items
CREATE POLICY "Users can update own queue items"
  ON queue FOR UPDATE
  USING (auth.uid() = user_id);

-- Users can delete their own queue items
CREATE POLICY "Users can delete own queue items"
  ON queue FOR DELETE
  USING (auth.uid() = user_id);

-- ============================================
-- PATTERNS TABLE
-- ============================================

-- Users can view their own patterns OR public patterns
CREATE POLICY "Users can view own or public patterns"
  ON patterns FOR SELECT
  USING (
    auth.uid() = user_id 
    OR is_public = true
  );

-- Users can insert their own patterns
CREATE POLICY "Users can insert own patterns"
  ON patterns FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Users can update their own patterns
CREATE POLICY "Users can update own patterns"
  ON patterns FOR UPDATE
  USING (auth.uid() = user_id);

-- Users can delete their own patterns
CREATE POLICY "Users can delete own patterns"
  ON patterns FOR DELETE
  USING (auth.uid() = user_id);

-- ============================================
-- FILE_UPLOADS TABLE
-- ============================================

-- Users can view their own file uploads
CREATE POLICY "Users can view own file uploads"
  ON file_uploads FOR SELECT
  USING (auth.uid() = user_id);

-- Users can insert their own file uploads
CREATE POLICY "Users can insert own file uploads"
  ON file_uploads FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Users can update their own file uploads
CREATE POLICY "Users can update own file uploads"
  ON file_uploads FOR UPDATE
  USING (auth.uid() = user_id);

-- Users can delete their own file uploads
CREATE POLICY "Users can delete own file uploads"
  ON file_uploads FOR DELETE
  USING (auth.uid() = user_id);

-- ============================================
-- VERIFICATION QUERY
-- ============================================

-- Run this to verify all policies were created:
-- SELECT schemaname, tablename, policyname, permissive, roles, cmd, qual
-- FROM pg_policies
-- WHERE schemaname = 'public'
-- ORDER BY tablename, policyname;

