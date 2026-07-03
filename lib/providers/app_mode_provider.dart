import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 全域資料模式：幼兒園 / 托嬰中心。
/// 所有頁面（首頁、地圖、搜尋、裁罰）watch 此 provider 決定資料來源，
/// 三個 bottom tab 結構不變（見規劃文件 §3.2）。
enum AppMode {
  preschool, // 幼兒園
  childcare, // 托嬰中心
}

final appModeProvider = StateProvider<AppMode>((ref) => AppMode.preschool);
