import 'dart:io';
import 'dart:isolate';

import 'package:flora_orm/flora_orm.dart';
import 'package:flora_orm/src/bloc/test_model.dart';
import 'package:flora_orm/src/context/sqflite_common_store_context.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

OrmContext _orm(String dir, {bool sharedAccess = false}) => OrmContext(
  dbVersion: 1,
  engine: DbEngine.sqfliteCommon,
  dbName: 'file_test.db',
  tables: const <Model>[TestModel()],
  directory: () async => dir,
  sharedAccess: sharedAccess,
);

Future<void> _insert(String dir, int count) async {
  final orm = _orm(dir, sharedAccess: true);
  final TestModelStore store = orm.getStore(const TestModel());
  for (var i = 0; i < count; i++) {
    await store.insert(TestModel(testInt: i, intList: const [1]));
  }
  await orm.dbContext.close();
}

// Top level, so the closure sent to the isolate captures only its arguments.
Future<void> _insertInIsolate(String dir, int count) =>
    Isolate.run(() => _insert(dir, count));

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tmp;

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('flora_orm');
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => '/documents',
    );
  });
  tearDown(() => tmp.deleteSync(recursive: true));

  Future<Object?> pragma(OrmContext orm, String name) async {
    final context = orm.dbContext as SqfliteCommonStoreContext;
    final rows = await (await context.database).rawQuery('PRAGMA $name');
    return rows.first.values.first;
  }

  test(
    'the database is in the chosen directory, also after copyWith',
    () async {
      final orm = _orm(tmp.path).copyWith(dbVersion: 2);
      expect(await orm.dbContext.getDbPath(), tmp.path);
      await orm.dbContext.getVersion();
      expect(File('${tmp.path}/file_test.db').existsSync(), isTrue);
      await orm.dbContext.close();
    },
  );

  test('without a directory it stays in the documents folder', () async {
    final orm = OrmContext(
      dbVersion: 1,
      engine: DbEngine.sqfliteCommon,
      dbName: 'a.db',
      tables: const <Model>[TestModel()],
    );
    expect(await orm.dbContext.getDbPath(), '/documents');
  });

  test('sharedAccess opens in WAL mode and waits for a lock', () async {
    final orm = _orm(tmp.path, sharedAccess: true);
    expect(await pragma(orm, 'journal_mode'), 'wal');
    expect(await pragma(orm, 'busy_timeout'), 5000);
    await orm.dbContext.close();
  });

  test('without sharedAccess the journal mode is unchanged', () async {
    final orm = _orm(tmp.path);
    expect(await pragma(orm, 'journal_mode'), 'delete');
    await orm.dbContext.close();
  });

  test('isolates that write at the same time lose nothing', () async {
    final dir = tmp.path;
    await _insert(dir, 1);
    await Future.wait([for (var i = 0; i < 4; i++) _insertInIsolate(dir, 50)]);
    final orm = _orm(dir, sharedAccess: true);
    final TestModelStore store = orm.getStore(const TestModel());
    expect(await store.getCount(), 201);
    await orm.dbContext.close();
  });
}
