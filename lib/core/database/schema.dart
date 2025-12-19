import 'package:powersync/powersync.dart';

// PowerSync Schema for Crochet Studio
final schema = Schema([
  Table('profiles', [
    Column.uuid('id', primaryKey: true),
    Column.text('username'),
    Column.text('theme_preference'),
  ]),
  Table('yarn_stash', [
    Column.uuid('id', primaryKey: true),
    Column.uuid('user_id'),
    Column.text('brand'),
    Column.text('colorway'),
    Column.text('dye_lot'),
    Column.real('quantity'),
    Column.text('weight'),
    Column.text('photo_url'),
  ]),
  Table('projects', [
    Column.uuid('id', primaryKey: true),
    Column.uuid('user_id'),
    Column.text('title'),
    Column.text('status'),
    Column.text('pattern_pdf_path'),
    Column.timestamp('started_at'),
  ]),
  Table('counters', [
    Column.uuid('id', primaryKey: true),
    Column.uuid('project_id'),
    Column.text('label'),
    Column.integer('current_count'),
    Column.integer('max_count'),
  ]),
]);
