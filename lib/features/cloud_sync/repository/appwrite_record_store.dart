import 'dart:convert';
import 'package:appwrite/appwrite.dart';
import 'package:crypto/crypto.dart';
import 'package:linkvault/features/cloud_sync/domain/appwrite_configuration.dart';
import 'cloud_record_store.dart';

class AppwriteRecordStore implements CloudRecordStore {
  AppwriteRecordStore(this._tables, this._configuration);
  final TablesDB _tables;
  final AppwriteConfiguration _configuration;

  @override
  Future<Map<String, String>> readAll(String ownerId) async {
    final result = <String, String>{};
    String? cursor;
    while (true) {
      final page = await _tables.listRows(
        databaseId: _configuration.databaseId,
        tableId: _configuration.tableId,
        queries: [
          Query.equal('ownerId', ownerId),
          Query.limit(100),
          Query.orderAsc(r'$id'),
          if (cursor != null) Query.cursorAfter(cursor),
        ],
      );
      for (final row in page.rows) {
        result[row.data['entityKey'] as String] = row.data['payload'] as String;
      }
      if (page.rows.length < 100) return result;
      cursor = page.rows.last.$id;
    }
  }

  @override
  Future<void> write(String ownerId, String key, String payload) async {
    final id = sha256
        .convert(utf8.encode('$ownerId\n$key'))
        .toString()
        .substring(0, 32);
    final data = {'ownerId': ownerId, 'entityKey': key, 'payload': payload};
    await _tables.upsertRow(
      databaseId: _configuration.databaseId,
      tableId: _configuration.tableId,
      rowId: id,
      data: data,
      permissions: [
        Permission.read(Role.user(ownerId, 'verified')),
        Permission.update(Role.user(ownerId, 'verified')),
        Permission.delete(Role.user(ownerId, 'verified')),
      ],
    );
  }
}
