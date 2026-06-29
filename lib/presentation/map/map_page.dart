import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/preschool.dart';
import '../../providers/preschool_providers.dart';
import '../widgets/svg_icon.dart';
import '../widgets/type_tag.dart';

class MapPage extends ConsumerStatefulWidget {
  const MapPage({super.key});

  @override
  ConsumerState<MapPage> createState() => _MapPageState();
}

class _MapPageState extends ConsumerState<MapPage> {
  final _mapController = MapController();
  Preschool? _selected;
  LatLng _center = const LatLng(23.6978, 120.9605);
  LatLng? _userLocation;
  final Set<String> _selectedTypes = {};
  bool _penaltyOnly = false;

  static const _allTypes = ['公立', '非營利', '準公共', '私立'];

  static (Color, Color) _typeChipColors(String type) {
    switch (type) {
      case '公立':   return (AppTheme.publicSchoolBg, AppTheme.publicSchoolText);
      case '非營利': return (AppTheme.nonprofitBg, AppTheme.nonprofitText);
      case '準公共': return (AppTheme.semiPublicBg, AppTheme.semiPublicText);
      default:       return (AppTheme.privateBg, AppTheme.privateText);
    }
  }

  static Color _markerLegendColor(String? type) {
    switch (type) {
      case '公立':
        return const Color(0xFF3BAF6A);
      case '非營利':
        return const Color(0xFF4A82D9);
      case '準公共':
        return const Color(0xFFE88830);
      case '私立':
        return const Color(0xFF9B72D9);
      default:
        return AppTheme.primary;
    }
  }

  static String _markerAsset(String? type) {
    switch (type) {
      case '公立':
        return 'assets/icons/map/marker-public.svg';
      case '非營利':
        return 'assets/icons/map/marker-nonprofit.svg';
      case '準公共':
        return 'assets/icons/map/marker-semi-public.svg';
      case '私立':
        return 'assets/icons/map/marker-private.svg';
      default:
        return 'assets/icons/map/marker-public.svg';
    }
  }

  static Color? _markerTint(String? type) {
    switch (type) {
      case null:
        return AppTheme.primary;
      case '公立':
      case '非營利':
      case '準公共':
      case '私立':
        return null;
      default:
        return AppTheme.primary;
    }
  }

  @override
  void initState() {
    super.initState();
    _locateUser();
  }

  Future<void> _locateUser() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return;
      }
      final pos = await Geolocator.getCurrentPosition();
      if (!mounted) {
        return;
      }
      setState(() {
        _userLocation = LatLng(pos.latitude, pos.longitude);
        _center = _userLocation!;
      });
      _mapController.move(_center, 13);
    } catch (_) {}
  }

  List<Preschool> _applyFilter(List<Preschool> list) {
    var result = list;
    if (_selectedTypes.isNotEmpty) {
      result = result.where((p) => p.type != null && _selectedTypes.contains(p.type)).toList();
    }
    if (_penaltyOnly) {
      result = result.where((p) => p.hasPenalty).toList();
    }
    return result;
  }

  String? _distanceLabel(Preschool p) {
    if (_userLocation == null || p.latitude == null || p.longitude == null) {
      return null;
    }
    const calc = Distance();
    final meters = calc.as(
      LengthUnit.Meter,
      _userLocation!,
      LatLng(p.latitude!, p.longitude!),
    );
    if (meters < 1000) return '距離 ${meters.round()} 公尺';
    return '距離 ${(meters / 1000).toStringAsFixed(1)} 公里';
  }

  @override
  Widget build(BuildContext context) {
    final preschoolsAsync = ref.watch(mapPreschoolsProvider);
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      body: Stack(
        children: [
          // 地圖（全螢幕）
          preschoolsAsync.when(
            data: (list) => FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _center,
                initialZoom: 11,
                onTap: (_, _) => setState(() => _selected = null),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.speckit.preschool_finder',
                ),
                MarkerLayer(markers: _buildMarkers(_applyFilter(list))),
              ],
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('地圖載入失敗：$e')),
          ),

          Positioned(
            left: 16,
            bottom: bottomPadding + 16,
            child: _buildLegend(),
          ),

          // [2] Filter chips — 每個 chip 個別套 BackdropFilter，列本身無背景
          Positioned(
            top: topPadding,
            left: 0,
            right: 0,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  _buildFilterChip(
                    label: '全部',
                    selected: _selectedTypes.isEmpty && !_penaltyOnly,
                    onTap: () => setState(() {
                      _selectedTypes.clear();
                      _penaltyOnly = false;
                      _selected = null;
                    }),
                  ),
                  const SizedBox(width: 8),
                  ..._allTypes.map((type) {
                    final selected = _selectedTypes.contains(type);
                    final (activeBg, activeFg) = _typeChipColors(type);
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _buildFilterChip(
                        label: type,
                        selected: selected,
                        activeBg: activeBg,
                        activeFg: activeFg,
                        onTap: () => setState(() {
                          selected
                              ? _selectedTypes.remove(type)
                              : _selectedTypes.add(type);
                          _selected = null;
                        }),
                      ),
                    );
                  }),
                  _buildFilterChip(
                    label: '有裁罰',
                    selected: _penaltyOnly,
                    activeBg: AppTheme.penaltyRed,
                    activeFg: Colors.white,
                    prefixIcon: const _StarIcon(),
                    onTap: () => setState(() {
                      _penaltyOnly = !_penaltyOnly;
                      _selected = null;
                    }),
                  ),
                ],
              ),
            ),
          ),

          // 定位按鈕（浮動）
          Positioned(
            right: 16,
            bottom: _selected != null ? 240 : 100,
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              elevation: 4,
              shadowColor: Colors.black26,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: _locateUser,
                child: const SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(Icons.my_location, color: AppTheme.primary, size: 22),
                ),
              ),
            ),
          ),

          // 摘要卡片
          if (_selected != null) _buildInfoPanel(_selected!, bottomPadding),

        ],
      ),
    );
  }

  // [2] 每個 chip 個別套 ClipRRect + BackdropFilter
  Widget _buildFilterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    Color? activeBg,
    Color? activeFg,
    Widget? prefixIcon,
  }) {
    final fg = selected ? (activeFg ?? Colors.white) : AppTheme.textPrimary;
    final bg = selected
        ? (activeBg ?? AppTheme.primary).withValues(alpha: 0.95)
        : Colors.white.withValues(alpha: 0.94);
    final borderColor = selected
        ? (activeBg ?? AppTheme.primary).withValues(alpha: 0.8)
        : Colors.white.withValues(alpha: 0.7);

    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(100),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(100),
              border: Border.all(color: borderColor, width: 1.5),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2)),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (prefixIcon != null) ...[
                  ColorFiltered(
                    colorFilter: ColorFilter.mode(fg, BlendMode.srcIn),
                    child: prefixIcon,
                  ),
                  const SizedBox(width: 5),
                ],
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    color: fg,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Marker> _buildMarkers(List<Preschool> list) {
    return list
        .where((p) => p.latitude != null && p.longitude != null)
        .map((p) {
          final isSelected = _selected?.id == p.id;
          return Marker(
            point: LatLng(p.latitude!, p.longitude!),
            width: isSelected ? 58 : 48,
            height: isSelected ? 58 : 48,
            child: GestureDetector(
              onTap: () => setState(() => _selected = p),
              child: _MarkerIcon(
                type: p.type,
                hasPenalty: p.hasPenalty,
                penaltyCount: p.penaltyCount,
                isSelected: isSelected,
              ),
            ),
          );
        })
        .toList();
  }

  Widget _buildInfoPanel(Preschool p, double bottomPadding) {
    final distLabel = _distanceLabel(p);
    return Positioned(
      left: 16,
      right: 16,
      bottom: bottomPadding + 90,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2D2419).withValues(alpha: 0.14),
              blurRadius: 24,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 拖曳把手
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 2),
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0DBD4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 名稱 + 裁罰 badge
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          p.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                      if (p.hasPenalty) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppTheme.penaltyRed,
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            '${p.penaltyCount} 筆裁罰',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  // TypeTag + 地址
                  Row(
                    children: [
                      if (p.type != null) ...[
                        TypeTag(type: p.type!),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 13,
                              color: AppTheme.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                '${p.city}${p.district} ${p.address}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.textSecondary,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // [4] 分隔線
                  const Divider(height: 1, color: Color(0xFFF5F2EE)),
                  // Footer：距離 + CTA
                  Padding(
                    padding: const EdgeInsets.only(top: 10, bottom: 14),
                    child: Row(
                      children: [
                        if (distLabel != null) ...[
                          const Icon(
                            Icons.access_time_outlined,
                            size: 14,
                            color: AppTheme.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            distLabel,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                        const Spacer(),
                        GestureDetector(
                          onTap: () => context.push(
                            '/preschool/${p.id}',
                            extra: {'name': p.name},
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.primary,
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: const Text(
                              '查看詳情',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// [3] Marker — 類型語義色 + 裁罰 badge
class _MarkerIcon extends StatelessWidget {
  final String? type;
  final bool hasPenalty;
  final int penaltyCount;
  final bool isSelected;

  const _MarkerIcon({
    this.type,
    required this.hasPenalty,
    required this.penaltyCount,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    final asset = _MapMarkerAssets.assetForType(type);
    final tint = _MapMarkerAssets.tintForType(type);
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        // 選中外圈光暈
        if (isSelected)
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _MapMarkerAssets.colorForType(type).withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
          ),
        // 類型 SVG Pin
        AnimatedScale(
          scale: isSelected ? 1.1 : 1.0,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          child: SvgIcon(
            asset,
            size: 40,
            color: tint,
          ),
        ),
        // 裁罰 badge（右上角紅色數字）
        if (hasPenalty)
          Positioned(
            top: -5,
            right: -5,
            child: Container(
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: AppTheme.penaltyRed,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
                boxShadow: const [
                  BoxShadow(color: Colors.black26, blurRadius: 3, offset: Offset(0, 1)),
                ],
              ),
              child: Center(
                child: Text(
                  '$penaltyCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 8.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _MapMarkerAssets {
  static Color colorForType(String? type) {
    return _MapPageState._markerLegendColor(type);
  }

  static String assetForType(String? type) {
    return _MapPageState._markerAsset(type);
  }

  static Color? tintForType(String? type) {
    return _MapPageState._markerTint(type);
  }
}

Widget _buildLegend() {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.96),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppTheme.border),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF2D2419).withValues(alpha: 0.08),
          blurRadius: 12,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          '圖例',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            _LegendItem(label: '公立', color: const Color(0xFF3BAF6A)),
            _LegendItem(label: '非營利', color: const Color(0xFF4A82D9)),
            _LegendItem(label: '準公共', color: const Color(0xFFE88830)),
            _LegendItem(label: '私立', color: const Color(0xFF9B72D9)),
            _LegendItem(label: '裁罰', color: AppTheme.penaltyRed, isPenalty: true),
          ],
        ),
      ],
    ),
  );
}

class _LegendItem extends StatelessWidget {
  final String label;
  final Color color;
  final bool isPenalty;

  const _LegendItem({
    required this.label,
    required this.color,
    this.isPenalty = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: isPenalty ? Colors.white : Colors.transparent,
              width: isPenalty ? 1 : 0,
            ),
            boxShadow: const [
              BoxShadow(color: Colors.black12, blurRadius: 2, offset: Offset(0, 1)),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppTheme.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

// 「有裁罰」chip 的星形圖示（對應原型 SVG path）
class _StarIcon extends StatelessWidget {
  const _StarIcon();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(12, 12),
      painter: _StarPainter(),
    );
  }
}

class _StarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = ui.Path()
      ..moveTo(size.width * 0.5, size.height * 0.083)
      ..lineTo(size.width * 0.625, size.height * 0.375)
      ..lineTo(size.width * 0.917, size.height * 0.375)
      ..lineTo(size.width * 0.667, size.height * 0.542)
      ..lineTo(size.width * 0.75, size.height * 0.833)
      ..lineTo(size.width * 0.5, size.height * 0.667)
      ..lineTo(size.width * 0.25, size.height * 0.833)
      ..lineTo(size.width * 0.333, size.height * 0.542)
      ..lineTo(size.width * 0.083, size.height * 0.375)
      ..lineTo(size.width * 0.375, size.height * 0.375)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_StarPainter oldDelegate) => false;
}
