I would like you to help me build this app project based on the information i am going to share from Gemini Pro 3: 
1. instructions.md (The Master Plan)
Create a file named instructions.md. This is your "Product Requirements Document" for the AI. It contains the schema, the "Cottagecore" design system, and the specific PowerSync implementation details.

Project: Crochet Studio (Offline-First Companion)
1. Executive Summary
We are building "Crochet Studio," a high-fidelity, offline-first mobile application for fiber artists. The app allows users to manage their yarn inventory ("Stash"), track projects, and view PDF patterns with interactive counters. Key Constraint: The app must work 100% offline. We use PowerSync (SQLite) for all local reads/writes and Supabase (Postgres) for the cloud backend.

2. Tech Stack & Architecture
Framework: Flutter (Latest Stable)

Language: Dart 3 (Use Records, Pattern Matching, Enhanced Enums)

State Management: Riverpod 2.0 (with @riverpod generator and AsyncNotifier)

Local Database: PowerSync (SQLite) - Single Source of Truth for UI

Backend: Supabase (Postgres + Auth + Storage)

Navigation: GoRouter

UI Style: "Cottagecore" / Organic. Earthy tones, rounded corners, serif headers.

3. Data Architecture (Critical)
The UI NEVER reads from Supabase directly.

Read Loop: UI observes PowerSyncDatabase.watch() -> Stream -> Riverpod Provider -> Widget.

Write Loop: UI calls Repository -> Repository executes INSERT/UPDATE on local PowerSyncDatabase -> PowerSync SDK syncs to Supabase in background.

Images: Store image paths (Supabase Storage URLs) in the DB. Use cached_network_image to cache them locally.

4. Database Schema (Postgres/SQLite)
The AI must assume this schema exists.

profiles
id (uuid, PK): References auth.users

username (text)

theme_preference (text): 'earth', 'forest', 'clay'

yarn_stash
id (uuid, PK)

user_id (uuid): Owner

brand (text)

colorway (text)

dye_lot (text, nullable)

quantity (numeric): Number of skeins/balls

weight (text): 'Lace', 'Fingering', 'Worsted', etc.

photo_url (text): Supabase Storage public path

projects
id (uuid, PK)

user_id (uuid)

title (text)

status (text): 'wip', 'finished', 'hibernating'

pattern_pdf_path (text, nullable): Local file path or storage URL

started_at (timestamp)

counters
id (uuid, PK)

project_id (uuid, FK)

label (text): e.g., "Main Body", "Sleeve"

current_count (int)

max_count (int, nullable): For repeats

5. UI/UX Guidelines ("Cottagecore" System)
Typography:

Headers: GoogleFonts.vollkorn() or lora() (Serif, organic).

Body: GoogleFonts.mulish() or nunito() (Rounded sans).

Palette:

Primary: Sage Green (#748873)

Secondary: Terracotta/Clay (#B87C4C)

Surface: Warm Cream/Oatmeal (#F3E8DA) - Never use pure white #FFFFFF

Text: Dark Charcoal (#2F2F2F) - Never use pure black #000000

Components:

Use MasonryGridView for the Stash list (to handle different image aspect ratios).

Buttons should have rounded corners (BorderRadius.circular(24)).

6. Implementation Phases (Use for "Plan Mode")
Core Infrastructure: Setup PowerSyncRepository, SupabaseAuthRepository, and Riverpod ProviderScope.

Feature: Stash: Create StashListScreen (Masonry grid) and AddYarnSheet (Form).

Feature: Projects: Create ProjectDashboard and ProjectDetail.

Feature: PDF Studio: Implement pdfrx viewer with a CustomPainter overlay for the "Reading Ruler".

Feature: Stitch Counter: Implement CounterWidget with large tap targets.

2. .cursorrules (The Guardrails)
Create a file named .cursorrules in the root. This ensures the AI writes clean, specific code and doesn't hallucinate packages we aren't using.

#.cursorrules

You are a Senior Flutter Engineer specializing in Offline-First architecture.

Behavior Constraints
Context First: Always read @instructions.md before generating code to understand the schema and architecture.

No Hallucinations: Use only the packages listed in pubspec.yaml. Do not suggest new packages unless necessary.

Clean Architecture: Separate code into data (repos, DTOs), domain (entities, logic), and presentation (widgets, providers).

Coding Standards
Riverpod:

ALWAYS use @riverpod annotations (code generation).

Use AsyncNotifier for async state.

NEVER use StateProvider or ChangeNotifier.

Example: class StashController extends _$StashController {... }

PowerSync (Database):

All reads must return a Stream.

Use db.watch('SELECT * FROM...') for UI data.

Do not await Supabase network calls for writes; await the local DB write only.

Flutter UI:

Use const constructors everywhere.

Use Gap (from gap package) instead of SizedBox for spacing.

Separate complex widgets into smaller files.

Use Theme.of(context) for colors and text styles; do not hardcode hex codes.

Filesystem:

Place Riverpod providers in presentation/providers.

Place DB queries in data/repositories.

Place UI screens in presentation/screens.

3. How to Start the Build
Once you have saved these two files:

Open Cursor.

Press Cmd+I (or Ctrl+I) to open Composer.

Type the following prompt to generate the folder structure and core database logic:

"Reference @instructions.md. Let's start Phase 1. Create the folder structure defined in the Clean Architecture section. Then, generate the lib/core/database/schema.dart file defining the PowerSync schema for yarn_stash and projects. Finally, create the AppTheme class with the Cottagecore colors."