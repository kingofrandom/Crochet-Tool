# Testing Guide for My Stitch Addiction

## Beta testing docs

Use these files for the current beta loop:

- `BETA_RC_CHECKLIST.md` — pre-TestFlight beta release gate.
- `BETA_TEST_MISSIONS.md` — weekly tester missions.
- `BETA_FEEDBACK_FORM.md` — feedback form fields, response sheet triage columns, and reminder copy.
- `BETA_REPORT_TEMPLATE.md` — weekly beta triage summary.

## Quick Start - Web Testing (Easiest)

The app can run directly in your browser using Chrome:

```bash
cd crochet_tool
flutter run -d chrome
```

This will:
- Launch Chrome automatically
- Hot reload on code changes (press `r` in terminal)
- Hot restart (press `R` in terminal)
- Open DevTools (press `d` in terminal)

## Testing on iOS Simulator

1. **Install CocoaPods** (required for iOS):
   ```bash
   sudo gem install cocoapods
   ```

2. **Install iOS dependencies**:
   ```bash
   cd crochet_tool/ios
   pod install
   cd ..
   ```

3. **List available simulators**:
   ```bash
   flutter emulators
   ```

4. **Launch a simulator**:
   ```bash
   flutter emulators --launch <emulator_id>
   ```

5. **Run the app**:
   ```bash
   flutter run
   ```

## Testing on Android Emulator

1. **Install Android Studio** from https://developer.android.com/studio

2. **Set up Android SDK**:
   - Open Android Studio
   - Go to Tools > SDK Manager
   - Install Android SDK Platform-Tools and an Android version (e.g., Android 13)

3. **Create an emulator**:
   - Open Android Studio
   - Go to Tools > Device Manager
   - Click "Create Device"
   - Choose a device (e.g., Pixel 5)
   - Download and select a system image
   - Finish setup

4. **Run the app**:
   ```bash
   flutter run
   ```

## Testing on Physical Device

### iOS Device:
1. Connect your iPhone via USB
2. Trust the computer on your iPhone
3. Enable Developer Mode on iPhone (Settings > Privacy & Security > Developer Mode)
4. Run: `flutter run`

### Android Device:
1. Enable Developer Options on your Android device
2. Enable USB Debugging
3. Connect via USB
4. Run: `flutter run`

## Important Notes

### Supabase Configuration Required
Before testing authentication and image uploads, you need to:

1. **Set up Supabase**:
   - Create a project at https://supabase.com
   - Get your project URL and anon key
   - Update `lib/core/supabase/supabase.dart`:
     ```dart
     const String supabaseUrl = 'YOUR_SUPABASE_URL';
     const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
     ```

2. **Create Storage Bucket**:
   - In Supabase Dashboard, go to Storage
   - Create a bucket named `yarn-photos`
   - Set it to public or configure RLS policies

3. **Set up PowerSync** (if using sync):
   - Configure PowerSync in your Supabase project
   - Update PowerSync.yaml with your sync rules

### Features That Work Offline
- Viewing yarn stash (from local PowerSync database)
- Viewing projects
- Managing counters
- All CRUD operations (synced when online)

### Features That Require Supabase
- Authentication (login/signup)
- Image uploads
- Cloud sync (PowerSync)

## Troubleshooting

### "Command not found: flutter"
- Make sure Flutter is in your PATH
- Run: `export PATH="/opt/homebrew/share/flutter/bin:$PATH"`
- Or add to `~/.zshrc` permanently

### iOS Build Errors
- Run: `cd ios && pod install && cd ..`
- Make sure Xcode is installed and updated

### Android Build Errors
- Make sure Android SDK is properly installed
- Check `ANDROID_HOME` environment variable
- Run: `flutter doctor --android-licenses`

### Web Build Issues
- Some packages may not support web
- Camera and some native features won't work on web
- Use mobile simulator/device for full feature testing

## Development Tips

- **Hot Reload**: Press `r` in terminal while app is running
- **Hot Restart**: Press `R` in terminal
- **Quit**: Press `q` in terminal
- **DevTools**: Press `d` to open Flutter DevTools
- **Clear**: Press `c` to clear the console

