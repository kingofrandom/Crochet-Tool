# Supabase Setup Guide

## Where to Add Your Credentials

Update the file: `lib/core/supabase/supabase.dart`

## Steps

1. **Get your Supabase credentials:**
   - Go to your Supabase project dashboard: https://app.supabase.com
   - Select your project
   - Go to **Settings** → **API**
   - Copy your **Project URL** (looks like: `https://xxxxx.supabase.co`)
   - Copy your **anon/public key** (starts with `eyJ...`)

2. **Update the credentials in the code:**
   
   Open `crochet_tool/lib/core/supabase/supabase.dart` and replace:
   
   ```dart
   const String supabaseUrl = 'https://placeholder.supabase.co';
   const String supabaseAnonKey = 'placeholder-anon-key';
   ```
   
   With your actual credentials:
   
   ```dart
   const String supabaseUrl = 'https://your-project-id.supabase.co';
   const String supabaseAnonKey = 'your-actual-anon-key-here';
   ```

## Example

```dart
// Before (placeholder)
const String supabaseUrl = 'https://placeholder.supabase.co';
const String supabaseAnonKey = 'placeholder-anon-key';

// After (your real credentials)
const String supabaseUrl = 'https://abcdefghijklmnop.supabase.co';
const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImFiY2RlZmdoaWprbG1ub3AiLCJyb2xlIjoiYW5vbiIsImlhdCI6MTYzODk2NzI5MCwiZXhwIjoxOTU0NTQzMjkwfQ.example';
```

## Security Note

⚠️ **Important:** The anon key is safe to include in client-side code. It's designed to be public and is restricted by Row Level Security (RLS) policies in your database.

However, **never commit your service_role key** (which has admin access) to your codebase.

## After Adding Credentials

1. **Restart the app** - Hot reload won't pick up the changes
2. **Test authentication** - Try logging in or signing up
3. **Test file uploads** - Try uploading an image

## Setting Up Storage Buckets

For file uploads to work, you'll need to create storage buckets in Supabase:

1. Go to **Storage** in your Supabase dashboard
2. Create these buckets:
   - `yarn-photos` (for yarn stash photos)
   - `pattern-photos` (for pattern cover images)
   - `pattern-pdfs` (for pattern PDF files)
   - `project-photos` (for project progress photos)
   - `project-files` (for other project files)

3. Set bucket policies:
   - For public access: Set bucket to **Public**
   - For private access: Configure RLS policies

## Setting Up Database Tables

Make sure your Supabase database has the required tables. The app uses PowerSync for offline sync, but the tables should exist in Supabase:

- `profiles`
- `yarn_stash`
- `projects`
- `counters`
- `shopping_list`
- `queue`
- `patterns`
- `file_uploads`

## Troubleshooting

### "Invalid API key" error
- Double-check you copied the **anon key**, not the service_role key
- Make sure there are no extra spaces or line breaks

### "Failed to initialize Supabase"
- Verify your project URL is correct
- Check that your Supabase project is active
- Ensure you have internet connection

### File uploads fail
- Check that storage buckets are created
- Verify bucket names match exactly (case-sensitive)
- Check bucket permissions/policies

