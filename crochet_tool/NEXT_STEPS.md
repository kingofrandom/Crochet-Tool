# Next Steps After Tables Created

## ✅ Completed
- [x] Supabase credentials configured
- [x] Database tables created

## 🔲 Remaining Setup Steps

### 1. Row Level Security (RLS) Policies ⚠️ IMPORTANT

You need to enable RLS and create policies so users can only access their own data.

**Quick Setup:**

1. Go to **SQL Editor** in Supabase dashboard
2. Run this to enable RLS on all tables:

```sql
-- Enable RLS on all tables
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE yarn_stash ENABLE ROW LEVEL SECURITY;
ALTER TABLE projects ENABLE ROW LEVEL SECURITY;
ALTER TABLE counters ENABLE ROW LEVEL SECURITY;
ALTER TABLE shopping_list ENABLE ROW LEVEL SECURITY;
ALTER TABLE queue ENABLE ROW LEVEL SECURITY;
ALTER TABLE patterns ENABLE ROW LEVEL SECURITY;
ALTER TABLE file_uploads ENABLE ROW LEVEL SECURITY;
```

3. Then create policies for all tables:

**Option A: Use the complete SQL script (Recommended)**
   - Open the file `setup_rls_policies.sql` in this directory
   - Copy the entire contents
   - Paste into Supabase SQL Editor
   - Click "Run" to create all policies at once

**Option B: Create policies manually**
   - See `SUPABASE_TABLES_SETUP.md` for individual table examples
   - Create policies one table at a time

The `setup_rls_policies.sql` file contains all policies for:
- `profiles`
- `yarn_stash`
- `projects`
- `counters` (with special logic to check project ownership)
- `shopping_list`
- `queue`
- `patterns` (includes public pattern visibility)
- `file_uploads`

### 2. Storage Buckets

Create storage buckets for file uploads:

1. Go to **Storage** in Supabase dashboard
2. Click **New bucket**
3. Create these buckets (set to **Public** for now):
   - `yarn-photos`
   - `pattern-photos`
   - `pattern-pdfs`
   - `project-photos`
   - `project-files`

### 3. Test the App

1. **Restart the app** (if it's running)
2. **Try signing up** - Create a new account
3. **Try adding yarn** - Add a yarn to your stash
4. **Try uploading an image** - Test file upload functionality

## Testing Checklist

- [ ] Can sign up for new account
- [ ] Can log in
- [ ] Can add yarn to stash
- [ ] Can upload yarn photo
- [ ] Can create a project
- [ ] Can add items to shopping list
- [ ] Can add patterns
- [ ] Can upload pattern images

## Troubleshooting

### "Permission denied" errors
- Check that RLS policies are created
- Verify policies use `auth.uid() = user_id`

### File uploads fail
- Verify storage buckets are created
- Check bucket names match exactly (case-sensitive)
- Ensure buckets are set to Public or have proper policies

### Data not syncing
- PowerSync needs to be configured (if using sync)
- For now, data is stored locally and will sync when PowerSync is set up

## PowerSync Setup (Optional - for offline sync)

If you want full offline sync with PowerSync:
1. Set up PowerSync in your Supabase project
2. Configure sync rules in `PowerSync.yaml`
3. The app will automatically sync when online

For now, the app works with local storage (PowerSync SQLite) and will sync to Supabase when PowerSync is configured.

