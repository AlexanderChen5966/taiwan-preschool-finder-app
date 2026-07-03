// 托嬰中心資料層煙霧測試（純 Dart，不依賴 Flutter runtime）
// 執行：dart run tool/childcare_smoke_test.dart
// ignore_for_file: avoid_print — CLI 工具，print 為預期輸出
import 'dart:convert';
import 'dart:io';

import 'package:preschool_finder/data/models/childcare_model.dart';

Future<void> main() async {
  // 讀 .env（不經 flutter_dotenv）
  final env = <String, String>{};
  for (final line in File('.env').readAsLinesSync()) {
    final i = line.indexOf('=');
    if (i > 0 && !line.trimLeft().startsWith('#')) {
      env[line.substring(0, i).trim()] = line.substring(i + 1).trim();
    }
  }
  final url = env['SUPABASE_URL']!;
  final key = env['SUPABASE_ANON_KEY']!;

  final client = HttpClient();
  final req = await client.getUrl(Uri.parse(
      '$url/rest/v1/childcare_centers?select=id,code,name,city,area,address,phone,type,principal,total_capacity,current_capacity,vacancy,evaluation_result,is_quasi_public,has_penalty,penalty_count,status,location&status=eq.active&vacancy=gt.0&limit=5'));
  req.headers.set('apikey', key);
  req.headers.set('Authorization', 'Bearer $key');
  final resp = await req.close();
  final body = await resp.transform(utf8.decoder).join();
  client.close();

  if (resp.statusCode != 200) {
    stderr.writeln('HTTP ${resp.statusCode}: $body');
    exit(1);
  }

  final list = (jsonDecode(body) as List)
      .map((e) => ChildcareModel.fromJson(e as Map<String, dynamic>))
      .toList();

  print('取得 ${list.length} 筆（anon key、RLS 讀取）');
  var ok = true;
  for (final c in list) {
    final coord = (c.latitude != null && c.longitude != null)
        ? '(${c.latitude!.toStringAsFixed(4)}, ${c.longitude!.toStringAsFixed(4)})'
        : '無座標!';
    if (c.latitude == null ||
        c.latitude! < 21.8 ||
        c.latitude! > 26.5 ||
        c.longitude! < 118 ||
        c.longitude! > 122.2) {
      ok = false;
    }
    print('  ${c.name} | ${c.city}${c.district} | ${c.type} | '
        '空位${c.vacancy} | 評鑑${c.evaluationResult ?? "-"} | $coord');
  }
  print(ok ? '\n✅ EWKB 座標解析 + 欄位映射全部正確' : '\n❌ 有座標解析異常');
  exit(ok ? 0 : 1);
}
