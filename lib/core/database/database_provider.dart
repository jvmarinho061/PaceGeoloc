import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

final databaseProvider = Provider<Database>(
  (ref) => throw UnimplementedError(
    'databaseProvider precisa ser sobrescrito com o banco aberto.',
  ),
);
