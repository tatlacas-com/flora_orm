# 4.4.0

* `OrmContext(directory: ...)` chooses the folder of the database file. The default is still the documents folder.
* `OrmContext(sharedAccess: true)` opens the database in WAL mode with a busy wait, so a background isolate and the app can use it at the same time.

# 4.3.0

* requires `analyzer` 13 or 14 (was `^8.4.0`), so the package resolves on Flutter 3.50, whose `flutter_test` needs `analyzer >=13`. Generated code is unchanged.

# 4.2.3

 * introduce restorationId on models

# 4.2.2

* remove unused collectionId

# 4.2.1

* fix map type casting to Map<String, dynamic>
* remove nullable access when there is early return

# 4.2.0

* use analyzer 8.4.0

## 4.1.0

* upgraded packages major versions. 
* upgrade sdk to 3.10.0

## 4.0.1

* rever analyzer upgrade - breaks when used along other popular packages which have not upgraded

## 4.0.0

* migrated from `Entity` to `Model` for improved architecture alignment and consistency

## 3.3.2

* FIX: isEmpty list query

## 3.3.1

* FIX: conditions that do not require args

## 3.3.0

* BREAKING_CHANGES: refactored `LocalDataSource` -> `Store`
* BREAKING_CHANGES: renamed `OrmConditions`.
* Added more `OrmConditions`

## 3.2.0

* BREAKING_CHANGES: removed `CopyWith`. Use `ValueGetter` instead

## 3.1.1

* fix default value setting from OrmColumn annotation
## 3.1.0

* BREAKING_CHANGES: refactor class naming to 'clean' names
## 2.1.1

* fix map casting in entity
## 2.1.0

* refactor to OrmContext and XxxxStore

## 2.0.27

* formatting updates

## 2.0.26

* refactor code generation - fix analysis issues

## 2.0.25

* refactor enum type column generation
## 2.0.24

* Fix defaultValue specify required type
## 2.0.23

* Fix defaultValue specify required type

## 2.0.22

* Fix encoded defaultValue
## 2.0.21

## 2.0.20

## 2.0.19

* Throw on error in transaction
## 2.0.18

* Fix .migrations.dart generation

## 2.0.17

* 

## 2.0.16

* Bug fixes

## 2.0.15

* Add support for Map columns

## 2.0.14

* Bug fix column name for collectionId

## 2.0.11

* add collectionId to Entity for grouping entities

## 2.0.10

* 

## 2.0.9

*
## 2.0.8

*

## 2.0.7

* Use isolates for inserList, insertOrUpdateList 
* use transactions for delete

## 2.0.6

* Update documentation

## 2.0.5

* Update README.md

## 2.0.4

* bug fixes

## 2.0.3

* enforce delete require either `where` or `all = true`
* add createTableAt

## 2.0.2

* 

## 2.0.1

* Compatible with dependency constraint lower bounds

## 2.0.0

* Fix constraints lower bounds

## 1.0.9

* Remove deprecated code

## 1.0.8

* Fix backward compatibility issues

## 1.0.7

* Update README.md
* Updated example project

## 1.0.6

* Update README.md

## 1.0.4

* Update README.md

## 1.0.3

* Update README.md

## 1.0.2

* Update README.md

## 1.0.1

* Initial public release