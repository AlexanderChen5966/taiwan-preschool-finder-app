import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_mode_provider.dart';
import '../../providers/childcare_providers.dart';
import '../../providers/penalty_providers.dart';
import '../widgets/childcare_penalty_card.dart';
import '../widgets/penalty_card.dart';
import '../widgets/svg_icon.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isChildcare = ref.watch(appModeProvider) == AppMode.childcare;
    final latestAsync = ref.watch(latestPenaltiesProvider);
    final latestCcAsync = ref.watch(latestChildcarePenaltiesProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => isChildcare
              ? ref.refresh(latestChildcarePenaltiesProvider.future)
              : ref.refresh(latestPenaltiesProvider.future),
          color: AppTheme.primary,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _Header(isChildcare: isChildcare),
              ),
              SliverToBoxAdapter(
                child: _SearchBar(
                  hint: isChildcare ? '搜尋托嬰中心名稱…' : '搜尋園所名稱或地址…',
                  onTap: () => context.push('/search'),
                ),
              ),
              SliverToBoxAdapter(
                child: _SectionHeader(
                  title: '最新裁罰紀錄',
                  onViewAll: () => context.go('/penalties'),
                ),
              ),
              // 托嬰中心模式：crc 兒少法裁罰 feed（含未比對案件）
              if (isChildcare)
                latestCcAsync.when(
                  data: (list) {
                    final items = list.take(5).toList();
                    if (items.isEmpty) {
                      return const SliverToBoxAdapter(
                          child: _ChildcarePenaltyNotice());
                    }
                    return SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                      sliver: SliverList.separated(
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, i) =>
                            ChildcarePenaltyCard(penalty: items[i], compact: true),
                      ),
                    );
                  },
                  loading: () => const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (e, _) => SliverFillRemaining(
                    hasScrollBody: false,
                    child: _ErrorState(
                      message: e.toString(),
                      onRetry: () =>
                          ref.invalidate(latestChildcarePenaltiesProvider),
                    ),
                  ),
                )
              else
                latestAsync.when(
                  data: (list) {
                    final items = list.take(5).toList();
                    if (items.isEmpty) {
                      return const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(child: Text('目前無裁罰紀錄')),
                      );
                    }
                    return SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                      sliver: SliverList.separated(
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, i) => PenaltyCard(
                          penalty: items[i],
                          showPreschoolName: true,
                          compact: true,
                        ),
                      ),
                    );
                  },
                  loading: () => const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (e, _) => SliverFillRemaining(
                    hasScrollBody: false,
                    child: _ErrorState(
                      message: e.toString(),
                      onRetry: () => ref.invalidate(latestPenaltiesProvider),
                    ),
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 16)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChildcarePenaltyNotice extends StatelessWidget {
  const _ChildcarePenaltyNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, size: 18, color: AppTheme.infoIconStroke),
              SizedBox(width: 6),
              Text(
                '目前無公開裁罰紀錄',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            '依《兒少權法》§107，托嬰中心僅「停辦」等級處分才會公開揭露，'
            '一般違規不在此列，建議仍向地方社會局查證。',
            style: TextStyle(fontSize: 12, color: AppTheme.hintText, height: 1.5),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final bool isChildcare;
  const _Header({required this.isChildcare});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
      child: Row(
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Center(
                  child: SvgIcon(
                    'assets/icons/ui/logo-pin.svg',
                    size: 22,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isChildcare ? '托嬰中心查詢' : '幼兒園查詢',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    isChildcare ? '全台 1,900+ 托嬰中心資料' : '全台 8,600+ 園所資料',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF7A6E66),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Spacer(),
          GestureDetector(
            onTap: () {},
            child: const SvgIcon(
              'assets/icons/ui/notification-bell.svg',
              size: 24,
              color: AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  final String hint;
  final VoidCallback onTap;

  const _SearchBar({required this.hint, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFEDE8E1), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2D2419).withValues(alpha: 0.06),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Row(
            children: [
              const SvgIcon(
                'assets/icons/tab/search.svg',
                size: 18,
                color: Color(0xFFB8B0A8),
              ),
              const SizedBox(width: 10),
              Text(
                hint,
                style: const TextStyle(
                  color: Color(0xFFB8B0A8),
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onViewAll;

  const _SectionHeader({
    required this.title,
    required this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          GestureDetector(
            onTap: onViewAll,
            child: const Text(
              '查看全部',
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_outlined, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            const Text(
              '無法載入資料',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: onRetry,
              child: const Text('重試'),
            ),
          ],
        ),
      ),
    );
  }
}
