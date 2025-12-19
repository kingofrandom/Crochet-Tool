import 'package:powersync/powersync.dart';

// PowerSync Schema for Crochet Studio
// Note: SQLite uses TEXT for UUIDs and timestamps
// Primary keys are defined in the actual SQL schema, not in PowerSync Schema definition
const schema = Schema([
  Table('profiles', [
    Column.text('id'),
    Column.text('username'),
    Column.text('theme_preference'),
  ]),
  Table('yarn_stash', [
    Column.text('id'),
    Column.text('user_id'),
    Column.text('brand'),
    Column.text('colorway'),
    Column.text('dye_lot'),
    Column.real('quantity'),
    Column.text('weight'),
    Column.text('photo_url'),
    Column.text('notes'), // Personal notes about the yarn
    Column.text('purchase_location'), // Where purchased
    Column.real('purchase_price'), // Price paid
    Column.text('purchase_date'), // When purchased
    Column.real('yardage'), // Total yards/meters
    Column.text('fiber_content'), // Fiber type (wool, cotton, etc.)
    Column.text('created_at'), // When added to stash
    Column.text('updated_at'), // Last modified
  ]),
  Table('projects', [
    Column.text('id'),
    Column.text('user_id'),
    Column.text('title'),
    Column.text('status'),
    Column.text('pattern_pdf_path'),
    Column.text('started_at'),
    Column.text('notes'), // Project notes and progress updates
    Column.text('completed_at'), // When project was finished
    Column.text('pattern_name'), // Name of the pattern
    Column.text('pattern_designer'), // Pattern designer name
    Column.text('difficulty'), // Difficulty level
  ]),
  Table('counters', [
    Column.text('id'),
    Column.text('project_id'),
    Column.text('label'),
    Column.integer('current_count'),
    Column.integer('max_count'),
  ]),
  Table('shopping_list', [
    Column.text('id'),
    Column.text('user_id'),
    Column.text('item_name'),
    Column.text('category'), // 'yarn', 'hook', 'needle', 'accessory', 'other'
    Column.text('quantity'),
    Column.text('notes'),
    Column.integer('is_completed'), // 0 or 1 (SQLite boolean)
    Column.text('created_at'),
    Column.text('updated_at'),
  ]),
  Table('queue', [
    Column.text('id'),
    Column.text('user_id'),
    Column.text('item_type'), // 'pattern', 'project'
    Column.text('item_id'), // ID of the pattern or project
    Column.text('item_title'),
    Column.integer('position'), // Order in queue
    Column.text('notes'),
    Column.text('created_at'),
  ]),
  Table('patterns', [
    Column.text('id'),
    Column.text('user_id'),
    Column.text('title'),
    Column.text('designer'),
    Column.text('difficulty'), // 'beginner', 'intermediate', 'advanced'
    Column.text('category'), // 'amigurumi', 'blanket', 'garment', etc.
    Column.text('pattern_url'), // URL to pattern PDF or external link
    Column.text('pattern_file_path'), // Local file path if downloaded
    Column.text('photo_url'),
    Column.text('notes'),
    Column.integer('is_public'), // 0 or 1
    Column.text('created_at'),
    Column.text('updated_at'),
  ]),
  Table('file_uploads', [
    Column.text('id'),
    Column.text('user_id'),
    Column.text('local_path'),
    Column.text('bucket'),
    Column.text('remote_path'),
    Column.text('file_type'), // 'image', 'pdf', etc.
    Column.text('status'), // 'pending', 'uploading', 'completed', 'failed'
    Column.text('entity_type'), // 'yarn', 'pattern', 'project'
    Column.text('entity_id'),
    Column.text('error_message'),
    Column.integer('progress'), // 0-100
    Column.text('created_at'),
    Column.text('updated_at'),
  ]),
]);
