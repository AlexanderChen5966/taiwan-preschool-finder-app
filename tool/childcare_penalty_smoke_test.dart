// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';
import 'package:preschool_finder/data/models/childcare_penalty_model.dart';

Future<void> main() async {
  final env = <String, String>{};
  for (final line in File('.env').readAsLinesSync()) {
    final i = line.indexOf('=');
    if (i > 0 && !line.trimLeft().startsWith('#')) {
      env[line.substring(0, i).trim()] = line.substring(i + 1).trim();
    }
  }
  final client = HttpClient();
  final req = await client.getUrl(Uri.parse(
      '${env['SUPABASE_URL']}/rest/v1/childcare_penalties?select=*,childcare_centers(id,name,city,area)&order=penalty_date.desc&limit=6'));
  req.headers.set('apikey', env['SUPABASE_ANON_KEY']!);
  req.headers.set('Authorization', 'Bearer ${env['SUPABASE_ANON_KEY']}');
  final resp = await req.close();
  final body = await resp.transform(utf8.decoder).join();
  client.close();
  if (resp.statusCode != 200) { stderr.writeln('HTTP ${resp.statusCode}: $body'); exit(1); }
  final list = (jsonDecode(body) as List)
      .map((e) => ChildcarePenaltyModel.fromJson(e as Map<String, dynamic>)).toList();
  print('取得 ${list.length} 筆（anon key）');
  for (final p in list) {
    print('  ${p.penaltyDate} | ${p.institutionName} | matched=${p.isMatched}'
        '${p.isMatched ? "→${p.centerName}" : ""} | 未立案=${p.isUnregistered}');
  }
  exit(0);
}
