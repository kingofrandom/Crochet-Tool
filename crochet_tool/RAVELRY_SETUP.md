# Ravelry Integration Setup Guide

This guide explains how to set up Ravelry API integration for enhanced pattern import functionality in Crochet Studio.

## Overview

The app supports importing patterns from Ravelry and other pattern websites using:
- **Ravelry API** (when credentials are configured) - Provides comprehensive, structured data
- **HTML Parsing** (fallback) - Works for any website with Open Graph metadata

## Features

✅ **Automatic Pattern Import**
- Import patterns from Ravelry URLs
- Extract pattern title, designer, description, images
- Get yarn weight, hook sizes, yardage requirements
- Import difficulty level, category, and gauge information

✅ **Works Without API**
- Falls back to HTML parsing if API credentials aren't configured
- Still extracts basic pattern information
- Works with any pattern website

✅ **Enhanced with API**
- More reliable and complete data
- Higher quality images
- Better accuracy for technical details
- Faster extraction

## Setup Instructions

### Step 1: Deploy the Edge Function

1. **Install Supabase CLI** (if not already installed):
   ```bash
   npm install -g supabase
   ```

2. **Link to your Supabase project**:
   ```bash
   cd crochet_tool
   supabase link --project-ref YOUR_PROJECT_REF
   ```

3. **Deploy the Edge Function**:
   ```bash
   supabase functions deploy parse-pattern-url
   ```

### Step 2: Configure Ravelry API Credentials (Optional but Recommended)

#### Get Ravelry API Access

1. **Create a Ravelry Account** (if you don't have one):
   - Visit https://www.ravelry.com/
   - Sign up for a free account

2. **Apply for API Access**:
   - Go to https://www.ravelry.com/api
   - Click "Request API Access" or "Create a new app"
   - Fill out the application:
     - **App Name**: "Crochet Studio"
     - **Description**: "Mobile app for tracking crochet projects and patterns"
     - **Website**: Your app's website or GitHub repository
   - Submit and wait for approval (typically 1-2 business days)

3. **Get Your Credentials**:
   - Once approved, go to https://www.ravelry.com/api
   - Find your app and copy:
     - **Username** (API Key)
     - **Password** (API Secret)

#### Add Credentials to Supabase

**Option A: Supabase Dashboard (Recommended)**

1. Go to your Supabase Dashboard
2. Navigate to **Edge Functions** → **Settings** or **Secrets**
3. Add two secrets:
   - **Name**: `RAVELRY_USERNAME`
   - **Value**: Your Ravelry API username
   
   - **Name**: `RAVELRY_PASSWORD`
   - **Value**: Your Ravelry API password

**Option B: Supabase CLI**

```bash
supabase secrets set RAVELRY_USERNAME=your_username
supabase secrets set RAVELRY_PASSWORD=your_password
```

### Step 3: Verify Setup

1. **Check Edge Function Logs**:
   - Go to Supabase Dashboard → Edge Functions → `parse-pattern-url`
   - View logs to see if API is being used

2. **Test Pattern Import**:
   - Open the app
   - Go to **Patterns** tab
   - Tap **"+"** to add a pattern
   - Paste a Ravelry URL (e.g., `https://www.ravelry.com/patterns/library/granny-square`)
   - Tap **"Import"**
   - Verify that pattern details are extracted

## Usage

### Importing Patterns

1. **From Pattern Generator Screen**:
   - Navigate to **Generate** tab
   - Enter a pattern URL
   - Tap **"Import Pattern"**
   - Review extracted data
   - Optionally add to library

2. **From Add Pattern Dialog**:
   - Go to **Patterns** tab
   - Tap **"+"** button
   - Paste URL in the "Import from URL" section
   - Tap **"Import"**
   - Form will be pre-filled with extracted data
   - Review and edit as needed
   - Tap **"Add"** to save

### Supported URLs

- ✅ **Ravelry Patterns**: `https://www.ravelry.com/patterns/library/pattern-name`
- ✅ **Any website with Open Graph metadata**
- ✅ **Pattern blogs and shops**
- ✅ **Etsy pattern listings** (basic info)

## What Gets Extracted

### From Ravelry API (when configured):
- Pattern name and designer
- Complete description
- High-quality pattern images
- Yarn weight specifications
- Hook sizes (US and metric)
- Yardage requirements (min/max)
- Difficulty level (Beginner, Easy, Intermediate, Advanced)
- Pattern category
- Gauge information
- Finished dimensions
- Free/paid status
- Suggested yarns

### From HTML Parsing (fallback):
- Pattern name (from Open Graph or page title)
- Basic description
- Pattern images
- Designer name (when available)
- Basic yarn/hook information

## Rate Limits

- **With API**: 10,000 requests per day per app
- **Without API**: Subject to website rate limiting
- The app automatically handles rate limits and errors

## Troubleshooting

### "Failed to import pattern"
- Check that the URL is valid and accessible
- Verify your internet connection
- Some websites may block automated requests
- Try a different pattern URL

### "Authorization required" error
- Ensure you're logged into the app
- Check that Supabase authentication is working
- Verify Edge Function is deployed correctly

### API not being used
- Check Edge Function logs in Supabase dashboard
- Verify secrets are set correctly (`RAVELRY_USERNAME` and `RAVELRY_PASSWORD`)
- Check that secret names match exactly (case-sensitive)
- Wait a minute after setting secrets and try again

### Still using HTML parsing
- This is normal if API credentials aren't configured
- HTML parsing still works for most websites
- Configure API credentials for enhanced data quality

## Security Notes

- ✅ Credentials stored securely in Supabase Edge Function secrets
- ✅ Never exposed to client apps
- ✅ Only accessible to Edge Functions
- ✅ Transmitted over HTTPS only
- ✅ User authentication required for all requests

## Next Steps

After setting up Ravelry integration:

1. **Test with various pattern URLs**
2. **Configure additional pattern sources** (if needed)
3. **Enhance pattern data** with additional fields
4. **Add pattern favorites and collections** (future feature)

## Support

For issues or questions:
- Check Edge Function logs in Supabase dashboard
- Review the Edge Function code in `supabase/functions/parse-pattern-url/index.ts`
- See Ravelry API documentation: https://www.ravelry.com/api

