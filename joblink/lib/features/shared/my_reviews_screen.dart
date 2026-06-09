import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../models/review.dart';
import '../../providers/app_providers.dart';
import '../widgets/app_components.dart';
import '../widgets/app_widgets.dart';
import '../widgets/review_list_widget.dart';

class MyReviewsScreen extends ConsumerStatefulWidget {
  const MyReviewsScreen({super.key});

  @override
  ConsumerState<MyReviewsScreen> createState() => _MyReviewsScreenState();
}

class _MyReviewsScreenState extends ConsumerState<MyReviewsScreen>
    with SingleTickerProviderStateMixin {
  MyReviewsResult? _data;
  String? _error;
  bool _loading = true;
  late final TabController _tabs = TabController(length: 2, vsync: this);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await ref.read(userServiceProvider).getMyReviews();
      if (mounted) {
        setState(() {
          _data = data;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(l10n.myReviews),
        bottom: TabBar(
          controller: _tabs,
          tabs: [
            Tab(text: l10n.reviewsReceived),
            Tab(text: l10n.reviewsGiven),
          ],
        ),
      ),
      body: _loading
          ? const LoadingView()
          : _error != null
              ? ErrorView(message: _error!, onRetry: _load)
              : RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: _load,
                  child: TabBarView(
                    controller: _tabs,
                    children: [
                      ListView(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        children: [
                          ReviewListWidget(reviews: _data!.received),
                        ],
                      ),
                      ListView(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        children: [
                          ReviewListWidget(reviews: _data!.given),
                        ],
                      ),
                    ],
                  ),
                ),
    );
  }
}
