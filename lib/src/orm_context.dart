// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flora_orm/engines/shared_preference_engine.dart';
import 'package:flora_orm/engines/sqflite_common_engine.dart';
import 'package:flora_orm/engines/sqflite_in_memory_engine.dart';
import 'package:flora_orm/engines/sqflite_storage.dart';
import 'package:flora_orm/flora_orm.dart';

@Deprecated('Use OrmContext instead')
typedef OrmManager = OrmContext;

class OrmContext extends Equatable {
  OrmContext({
    required int dbVersion,
    required String dbName,
    required List<ModelBase> tables,
    DbEngine engine = DbEngine.sqflite,
    this.directory,
    this.sharedAccess = false,
  }) : assert(dbName.trim().isNotEmpty, 'dbName should not be empty') {
    if (kIsWeb && !engine.suppportsWeb) {
      engine = DbEngine.sharedPreferences;
    } else if (Platform.isWindows && !engine.suppportsWindows) {
      engine = DbEngine.sqfliteCommon;
    } else if (Platform.isLinux && !engine.suppportsLinux) {
      engine = DbEngine.sqfliteCommon;
    } else if (Platform.isMacOS && !engine.suppportsLinux) {
      engine = DbEngine.sqfliteCommon;
    }
    _engine = engine;
    final databaseName = dbName.trim();
    dbContext = switch (_engine) {
      DbEngine.inMemory => SqfliteInMemoryStoreContext(
        dbVersion: dbVersion,
        dbName: databaseName,
        tables: tables,
      ),
      DbEngine.sqfliteCommon => SqfliteCommonStoreContext(
        dbVersion: dbVersion,
        dbName: databaseName,
        tables: tables,
        directory: directory,
        sharedAccess: sharedAccess,
      ),
      DbEngine.sqflite => SqfliteStoreContext(
        dbVersion: dbVersion,
        dbName: databaseName,
        tables: tables,
        directory: directory,
        sharedAccess: sharedAccess,
      ),
      DbEngine.sharedPreferences => SharedPreferenceStoreContext(
        dbName: databaseName,
        dbVersion: dbVersion,
        tables: tables,
      ),
    };
  }

  /// Where the database file is kept, such as the app's support folder; the
  /// documents folder when null. Used by the `sqflite` and `sqfliteCommon`
  /// engines. An existing database is not moved.
  final Future<String> Function()? directory;

  /// Set this when another isolate or process may use the database at the same
  /// time, such as a background notification handler. Used by the `sqflite`
  /// and `sqfliteCommon` engines.
  final bool sharedAccess;

  late final StoreContext dbContext;

  late final DbEngine _engine;
  DbEngine get engine => _engine;

  OrmEngine<TModel, TMeta, StoreContext<TModel>> getStore<
    TModel extends ModelBase,
    TMeta extends ModelMeta<TModel>
  >(TModel t) {
    return switch (dbContext) {
          SharedPreferenceStoreContext() =>
            SharedPreferenceEngine<TModel, TMeta>(t, dbContext: dbContext),
          SqfliteInMemoryStoreContext() => SqfliteInMemoryEngine<TModel, TMeta>(
            t,
            dbContext: dbContext,
          ),
          SqfliteCommonStoreContext() => SqfliteCommonEngine<TModel, TMeta>(
            t,
            dbContext: dbContext,
          ),
          _ => SqfliteEngine<TModel, TMeta>(t, dbContext: dbContext),
        }
        as OrmEngine<TModel, TMeta, StoreContext<TModel>>;
  }

  @override
  List<Object?> get props => [_engine];

  OrmContext copyWith({
    DbEngine? engine,
    int? dbVersion,
    String? dbName,
    List<ModelBase>? tables,
    Future<String> Function()? directory,
    bool? sharedAccess,
  }) {
    return OrmContext(
      engine: engine ?? _engine,
      dbName: dbName ?? dbContext.dbName,
      dbVersion: dbVersion ?? dbContext.dbVersion,
      tables: tables ?? dbContext.tables,
      directory: directory ?? this.directory,
      sharedAccess: sharedAccess ?? this.sharedAccess,
    );
  }
}
