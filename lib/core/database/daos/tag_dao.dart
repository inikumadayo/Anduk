import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'tag_dao.g.dart';

@DriftAccessor(tables: [TagsTable, WargaTagsTable, KkTagsTable])
class TagDao extends DatabaseAccessor<AppDatabase> with _$TagDaoMixin {
  TagDao(super.attachedDatabase);

  Stream<List<TagRow>> watchAllTags({String? scope}) {
    final query = select(tagsTable)
      ..orderBy([
        (t) => OrderingTerm.asc(t.scope),
        (t) => OrderingTerm.asc(t.nama),
      ]);
    if (scope != null) {
      query.where((t) => t.scope.equals(scope));
    }
    return query.watch();
  }

  Future<int> createTag({
    required String nama,
    required String warna,
    required String scope,
  }) {
    return into(tagsTable).insert(
      TagsTableCompanion.insert(
        nama: nama.trim(),
        warna: Value(warna),
        scope: Value(scope),
      ),
    );
  }

  Future<void> updateTag({
    required int id,
    required String nama,
    required String warna,
  }) {
    return (update(tagsTable)..where((t) => t.id.equals(id))).write(
      TagsTableCompanion(
        nama: Value(nama.trim()),
        warna: Value(warna),
      ),
    );
  }

  Future<int> deleteTag(int id) {
    return (delete(tagsTable)..where((t) => t.id.equals(id))).go();
  }

  Stream<List<TagRow>> watchTagsForWarga(int wargaId) {
    final query = select(tagsTable).join([
      innerJoin(wargaTagsTable, wargaTagsTable.tagId.equalsExp(tagsTable.id)),
    ])
      ..where(wargaTagsTable.wargaId.equals(wargaId))
      ..orderBy([OrderingTerm.asc(tagsTable.nama)]);

    return query.watch().map(
          (rows) => rows.map((r) => r.readTable(tagsTable)).toList(),
        );
  }

  Future<void> setTagsForWarga(int wargaId, List<int> tagIds) {
    return transaction(() async {
      await (delete(wargaTagsTable)..where((t) => t.wargaId.equals(wargaId)))
          .go();
      for (final tagId in tagIds.toSet()) {
        await into(wargaTagsTable).insert(
          WargaTagsTableCompanion.insert(wargaId: wargaId, tagId: tagId),
          mode: InsertMode.insertOrIgnore,
        );
      }
    });
  }

  Stream<List<TagRow>> watchTagsForKk(String noKk) {
    final query = select(tagsTable).join([
      innerJoin(kkTagsTable, kkTagsTable.tagId.equalsExp(tagsTable.id)),
    ])
      ..where(kkTagsTable.noKk.equals(noKk))
      ..orderBy([OrderingTerm.asc(tagsTable.nama)]);

    return query.watch().map(
          (rows) => rows.map((r) => r.readTable(tagsTable)).toList(),
        );
  }

  Future<void> setTagsForKk(String noKk, List<int> tagIds) {
    return transaction(() async {
      await (delete(kkTagsTable)..where((t) => t.noKk.equals(noKk))).go();
      for (final tagId in tagIds.toSet()) {
        await into(kkTagsTable).insert(
          KkTagsTableCompanion.insert(noKk: noKk, tagId: tagId),
          mode: InsertMode.insertOrIgnore,
        );
      }
    });
  }

  /// Menambahkan satu atau beberapa tag ke banyak warga sekaligus tanpa menghapus tag lama.
  Future<void> addTagsToWargaBulk(
    Iterable<int> wargaIds,
    Iterable<int> tagIds,
  ) {
    final wIds = wargaIds.toSet();
    final tIds = tagIds.toSet();
    if (wIds.isEmpty || tIds.isEmpty) return Future.value();
    return transaction(() async {
      for (final wargaId in wIds) {
        for (final tagId in tIds) {
          await into(wargaTagsTable).insert(
            WargaTagsTableCompanion.insert(wargaId: wargaId, tagId: tagId),
            mode: InsertMode.insertOrIgnore,
          );
        }
      }
    });
  }

  /// Melepas satu atau beberapa tag dari banyak warga sekaligus.
  Future<int> removeTagsFromWargaBulk(
    Iterable<int> wargaIds,
    Iterable<int> tagIds,
  ) {
    final wIds = wargaIds.toSet();
    final tIds = tagIds.toSet();
    if (wIds.isEmpty || tIds.isEmpty) return Future.value(0);
    return transaction(() async {
      return (delete(wargaTagsTable)
            ..where(
              (t) => t.wargaId.isIn(wIds) & t.tagId.isIn(tIds),
            ))
          .go();
    });
  }
}
