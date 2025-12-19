# 🧶 Crochet Studio

> An offline-first, AI-powered companion app for fiber artists to manage their yarn stash, track projects, and organize patterns.

[![Flutter](https://img.shields.io/badge/Flutter-3.2+-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.2+-0175C2?logo=dart)](https://dart.dev)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

## ✨ Features

### 🏠 Core Functionality
- **Yarn Stash Management**: Track your yarn inventory with photos, details, and purchase information
- **Project Tracking**: Manage multiple crochet projects with status, notes, and progress
- **Pattern Library**: Store and organize PDF patterns with metadata
- **Shopping List**: Keep track of supplies you need to purchase
- **Project Queue**: Organize your upcoming projects in priority order
- **Interactive Counters**: Voice-activated and manual counters for pattern tracking

### 🎨 Design
- **Cottagecore Aesthetic**: Warm, earthy color palette with rounded corners and cozy typography
- **Offline-First**: Full functionality without internet connection
- **Cross-Platform**: iOS, Android, Web, macOS, Linux, and Windows support

### 🔧 Technical Features
- **PowerSync Integration**: Real-time sync with Supabase when online
- **Supabase Backend**: Authentication, storage, and database
- **PDF Viewer**: Interactive PDF pattern viewer with reading ruler
- **Image Compression**: Automatic image optimization for storage
- **Voice Commands**: Hands-free interaction for counters
- **File Upload Queue**: Automatic retry for failed uploads when connectivity is restored

## 🏗️ Architecture

### Tech Stack
- **Framework**: Flutter 3.2+
- **Language**: Dart 3.2+ (using Records, Pattern Matching, Enhanced Enums)
- **State Management**: Riverpod 2.0 with `@riverpod` generator
- **Navigation**: GoRouter
- **Local Database**: PowerSync (SQLite)
- **Backend**: Supabase (PostgreSQL + Storage)
- **Code Generation**: Freezed, JSON Serialization, Riverpod Generator

### Project Structure
```
crochet_tool/
├── lib/
│   ├── core/              # Core functionality
│   │   ├── database/      # PowerSync schema and setup
│   │   ├── supabase/      # Supabase client initialization
│   │   └── theme/         # AppTheme and design system
│   ├── data/              # Data layer
│   │   ├── repositories/ # Data repositories
│   │   └── services/      # Business logic services
│   ├── domain/            # Domain layer
│   │   └── entities/      # Business entities (Freezed models)
│   └── presentation/      # UI layer
│       ├── providers/     # Riverpod providers
│       ├── screens/       # App screens
│       └── widgets/        # Reusable widgets
├── android/               # Android platform code
├── ios/                   # iOS platform code
├── web/                   # Web platform code
├── macos/                 # macOS platform code
├── linux/                 # Linux platform code
└── windows/               # Windows platform code
```

### Design System
- **Primary Colors**: Warm earth tones (sage green, terracotta, cream)
- **Typography**: 
  - Headers: Vollkorn / Lora (serif)
  - Body: Mulish / Nunito (sans-serif)
- **Style**: Rounded corners, soft shadows, cozy spacing

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.2 or higher
- Dart SDK 3.2 or higher
- Supabase account (for backend services)
- PowerSync account (for offline sync)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/kingofrandom/Crochet-Tool.git
   cd Crochet-Tool/crochet_tool
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate code**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Configure Supabase**
   - Create a Supabase project at [supabase.com](https://supabase.com)
   - Update `lib/core/supabase/supabase.dart` with your credentials:
     ```dart
     const String supabaseUrl = 'YOUR_SUPABASE_URL';
     const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
     ```

5. **Set up database**
   - Run the SQL scripts in `SUPABASE_TABLES_SETUP.md` to create tables
   - Run `setup_rls_policies.sql` to configure Row Level Security
   - Create storage buckets (see `NEXT_STEPS.md`)

6. **Run the app**
   ```bash
   flutter run
   ```

### Platform-Specific Setup

#### iOS
```bash
cd ios
pod install
cd ..
flutter run -d ios
```

#### Android
No additional setup required. Ensure you have Android Studio and SDK installed.

#### Web
```bash
flutter run -d chrome
```

## 📱 Usage

### First Time Setup
1. Sign up for an account or log in
2. Your profile will be created automatically
3. Start adding yarn to your stash
4. Create your first project

### Managing Your Stash
- Tap the "Stash" tab to view all your yarn
- Use the "+" button to add new yarn
- Include photos, brand, colorway, and purchase details
- Images are automatically compressed and uploaded

### Creating Projects
- Navigate to "Projects" tab
- Create a new project and link a PDF pattern
- Use counters to track your progress
- Add notes and update status as you work

### Working Offline
- All data is stored locally using PowerSync
- Changes sync automatically when connectivity is restored
- File uploads are queued and retried automatically

## 🔒 Security

- **Row Level Security (RLS)**: All database tables use RLS policies
- **User Isolation**: Users can only access their own data
- **Secure Storage**: Files are stored in private Supabase buckets
- **Authentication**: Supabase Auth handles user authentication

## 📚 Documentation

- **[NEXT_STEPS.md](crochet_tool/NEXT_STEPS.md)**: Setup guide for Supabase RLS and storage
- **[SUPABASE_TABLES_SETUP.md](crochet_tool/SUPABASE_TABLES_SETUP.md)**: Database schema and table creation
- **[STORAGE_IMPLEMENTATION_GUIDE.md](crochet_tool/STORAGE_IMPLEMENTATION_GUIDE.md)**: File upload system documentation
- **[QUICK_START.md](crochet_tool/QUICK_START.md)**: Quick start guide

## 🧪 Testing

```bash
# Run all tests
flutter test

# Run tests for a specific file
flutter test test/widget_test.dart
```

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Built with [Flutter](https://flutter.dev)
- Backend powered by [Supabase](https://supabase.com)
- Offline sync by [PowerSync](https://powersync.co)
- Design inspired by the cottagecore aesthetic

## 📧 Contact

For questions or support, please open an issue on GitHub.

---

**Made with ❤️ for the fiber arts community**
