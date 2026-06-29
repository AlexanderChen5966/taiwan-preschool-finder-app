import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../core/constants/api_constants.dart';
import '../../models/preschool_model.dart';

class PreschoolLocalDataSource {
  Box<String> get _box => Hive.box<String>(ApiConstants.hivePreschoolBox);

  static const String _tsPrefix = '__ts__';

  void cache(PreschoolModel preschool) {
    _box.put(preschool.id, preschool.toJsonString());
    _box.put('$_tsPrefix${preschool.id}',
        DateTime.now().millisecondsSinceEpoch.toString());
  }

  PreschoolModel? get(String id) {
    // 無時間戳（舊版 App 寫入）一律視為過期，避免髒資料永久殘留
    final tsStr = _box.get('$_tsPrefix$id');
    final ts = int.tryParse(tsStr ?? '') ?? 0;
    final age = DateTime.now().millisecondsSinceEpoch - ts;
    if (age > ApiConstants.cacheExpiryDays * 86400 * 1000) {
      _box.delete(id);
      _box.delete('$_tsPrefix$id');
      return null;
    }
    final raw = _box.get(id);
    if (raw == null) return null;
    return PreschoolModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }
}
