import 'package:drift/drift.dart';

import '../../constants/dukcapil_constants.dart';
import '../app_database.dart';
import '../tables.dart';

part 'surat_dao.g.dart';

@DriftAccessor(tables: [DocxTemplatesTable, LogSuratTable, WargaTable])
class SuratDao extends DatabaseAccessor<AppDatabase> with _$SuratDaoMixin {
  SuratDao(super.attachedDatabase);

  // --- Multi-Template Word (.docx) ---

  Stream<List<DocxTemplateRow>> watchTemplates() {
    return (select(docxTemplatesTable)
          ..orderBy([(t) => OrderingTerm.asc(t.namaTemplate)]))
        .watch();
  }

  Future<List<DocxTemplateRow>> getAllTemplates() {
    return (select(docxTemplatesTable)
          ..orderBy([(t) => OrderingTerm.asc(t.namaTemplate)]))
        .get();
  }

  Future<DocxTemplateRow?> findTemplateById(int id) {
    return (select(docxTemplatesTable)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<int> insertTemplate({
    required String namaTemplate,
    required String kategori,
    required String filePath,
    required String placeholdersJson,
  }) {
    return into(docxTemplatesTable).insert(
      DocxTemplatesTableCompanion.insert(
        namaTemplate: namaTemplate.trim(),
        kategori: Value(kategori),
        filePath: filePath,
        placeholdersJson: Value(placeholdersJson),
        updatedAt: Value(DateTime.now().toIso8601String()),
      ),
    );
  }

  Future<int> deleteTemplate(int id) {
    return (delete(docxTemplatesTable)..where((t) => t.id.equals(id))).go();
  }

  // --- Auto-Nomor Surat & Buku Register Surat Keluar ---

  /// Mengambil nomor urut berikutnya untuk `tahunBuku` tertentu (otomatis reset per tahun).
  Future<int> getNextNoUrut(int tahunBuku) async {
    final row = await customSelect(
      'SELECT COALESCE(MAX(no_urut), 0) AS max_urut FROM log_surat WHERE tahun_buku = ?',
      variables: [Variable.withInt(tahunBuku)],
      readsFrom: {logSuratTable},
    ).getSingle();
    return row.read<int>('max_urut') + 1;
  }

  /// Memformat pola nomor surat dari Profil Wilayah (contoh: `{NO}/RT.{RT}-RW.{RW}/{BULAN_ROMAWI}/{TAHUN}`).
  static String formatNomorSurat({
    required String pattern,
    required int noUrut,
    required String rt,
    required String rw,
    required DateTime tanggal,
  }) {
    final noPadded = noUrut.toString().padLeft(3, '0');
    final bulanRomawi = DukcapilConstants.bulanRomawi[tanggal.month - 1];
    final rtClean = rt.isEmpty ? '000' : rt;
    final rwClean = rw.isEmpty ? '000' : rw;
    final tahun = tanggal.year.toString();

    return pattern
        .replaceAll('{NO}', noPadded)
        .replaceAll('{no_urut}', noPadded)
        .replaceAll('{RT}', rtClean)
        .replaceAll('{rt}', rtClean)
        .replaceAll('{RW}', rwClean)
        .replaceAll('{rw}', rwClean)
        .replaceAll('{BULAN_ROMAWI}', bulanRomawi)
        .replaceAll('{bulan_romawi}', bulanRomawi)
        .replaceAll('{TAHUN}', tahun)
        .replaceAll('{tahun}', tahun);
  }

  Future<int> insertLogSurat({
    required String nomorSurat,
    required int noUrut,
    required int tahunBuku,
    int? templateId,
    required String namaJenisSurat,
    int? wargaId,
    required String namaWargaSnapshot,
    required String nikWargaSnapshot,
    required String keperluan,
    required String tanggalTerbit,
  }) {
    return into(logSuratTable).insert(
      LogSuratTableCompanion.insert(
        nomorSurat: nomorSurat.trim(),
        noUrut: noUrut,
        tahunBuku: tahunBuku,
        templateId: Value(templateId),
        namaJenisSurat: namaJenisSurat.trim(),
        wargaId: Value(wargaId),
        namaWargaSnapshot: namaWargaSnapshot.trim(),
        nikWargaSnapshot: Value(nikWargaSnapshot.trim()),
        keperluan: Value(keperluan.trim()),
        tanggalTerbit: tanggalTerbit,
      ),
    );
  }

  Stream<List<LogSuratRow>> watchLogSurat({
    int? tahunBuku,
    String searchQuery = '',
  }) {
    final whereParts = <String>['1 = 1'];
    final vars = <Variable<Object>>[];

    if (tahunBuku != null) {
      whereParts.add('tahun_buku = ?');
      vars.add(Variable.withInt(tahunBuku));
    }

    final trimmed = searchQuery.trim();
    if (trimmed.isNotEmpty) {
      final like = '%$trimmed%';
      whereParts.add(
        '(nomor_surat LIKE ? OR nama_jenis_surat LIKE ? OR nama_warga_snapshot LIKE ? OR keperluan LIKE ?)',
      );
      vars.addAll([
        Variable.withString(like),
        Variable.withString(like),
        Variable.withString(like),
        Variable.withString(like),
      ]);
    }

    return customSelect(
      '''
      SELECT * FROM log_surat
      WHERE ${whereParts.join(' AND ')}
      ORDER BY tanggal_terbit DESC, id DESC
      ''',
      variables: vars,
      readsFrom: {logSuratTable},
    ).watch().map((rows) => rows.map((r) => logSuratTable.map(r.data)).toList());
  }

  Future<List<LogSuratRow>> getLogSuratOnce({int? tahunBuku}) {
    final query = select(logSuratTable)
      ..orderBy([
        (t) => OrderingTerm.desc(t.tanggalTerbit),
        (t) => OrderingTerm.desc(t.id),
      ]);
    if (tahunBuku != null) {
      query.where((t) => t.tahunBuku.equals(tahunBuku));
    }
    return query.get();
  }

  Future<int> deleteLogSurat(int id) {
    return (delete(logSuratTable)..where((t) => t.id.equals(id))).go();
  }
}
