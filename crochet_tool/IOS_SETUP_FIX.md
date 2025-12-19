# iOS Simulator Setup Fix

## Current Issue
CocoaPods has a Ruby version mismatch. Here's how to fix it:

## Option 1: Fix CocoaPods (Recommended)

1. **Uninstall the broken CocoaPods**:
   ```bash
   brew uninstall cocoapods
   ```

2. **Install CocoaPods using the system Ruby**:
   ```bash
   sudo gem install cocoapods
   ```
   (You'll need to enter your password)

3. **Install iOS dependencies**:
   ```bash
   cd crochet_tool/ios
   pod install
   cd ..
   ```

4. **Open Xcode to create a simulator**:
   ```bash
   open -a Xcode
   ```
   - Go to Xcode > Settings > Platforms
   - Download iOS Simulator runtime if needed
   - Or go to Window > Devices and Simulators
   - Click "+" to create a new simulator

5. **Launch simulator and run**:
   ```bash
   open -a Simulator
   flutter run
   ```

## Option 2: Use macOS Desktop (Currently Running)

The app is currently running on macOS desktop, which works great for testing! Most features will work the same way.

To run on macOS:
```bash
flutter run -d macos
```

## Option 3: Use Web (Easiest)

For quick testing, web is the fastest:
```bash
flutter run -d chrome
```

## Option 4: Test on Physical iPhone

If you have an iPhone:

1. **Connect your iPhone via USB**
2. **Trust the computer** on your iPhone
3. **Enable Developer Mode**:
   - Settings > Privacy & Security > Developer Mode
   - Toggle it on and restart
4. **Run the app**:
   ```bash
   flutter run
   ```

## Quick Test Right Now

The app should be running on macOS desktop. Check for a new window that opened!

If you want to test on iOS Simulator, follow Option 1 above to fix CocoaPods first.

