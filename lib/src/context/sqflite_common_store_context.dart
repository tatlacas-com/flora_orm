import 'package:flora_orm/flora_orm.dart';
import 'package:flora_orm/src/context/sqflite_store_context_base.dart';
import 'package:flora_orm/src/open_options.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class SqfliteCommonStoreContext<TModel extends ModelBase>
    extends SqfliteStoreContextBase<TModel> {
  SqfliteCommonStoreContext({
    required super.dbName,
    required super.dbVersion,
    required super.tables,
    super.directory,
    super.sharedAccess,
  });

  SqfliteCommonStoreContext<TModel> copyWith({
    String? dbName,
    int? dbVersion,
    List<TModel>? tables,
    Future<String> Function()? directory,
    bool? sharedAccess,
  }) {
    return SqfliteCommonStoreContext<TModel>(
      dbName: dbName ?? this.dbName,
      dbVersion: dbVersion ?? this.dbVersion,
      tables: tables ?? this.tables,
      directory: directory ?? this.directory,
      sharedAccess: sharedAccess ?? this.sharedAccess,
    );
  }

  @override
  Future<String> getDbPath() async {
    return await directory?.call() ??
        (await getApplicationDocumentsDirectory()).path;
  }

  @override
  Future<String> getDbFullName() async {
    return join(await getDbPath(), dbName);
  }

  @override
  Future<Database> open() async {
    sqfliteFfiInit();

    final databaseFactory = databaseFactoryFfi;
    return databaseFactory.openDatabase(
      await getDbFullName(),
      options: SqfliteOpenDatabaseOptions(
        onConfigure: onDbConfigure,
        onCreate: onDbCreate,
        onUpgrade: onDbUpgrade,
        onDowngrade: onDbDowngrade,
        version: dbVersion,
      ),
    );
  }

  @override
  Future<int> getVersion() async {
    return (await database).getVersion();
  }
}
