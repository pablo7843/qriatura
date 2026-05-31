import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../l10n/app_localizations.dart';
import '../../../service/history_service.dart';
import '../../../styles/styles.dart';
import 'widgets/custom_drawer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _supabase = Supabase.instance.client;
  User? _currentUser;
  bool _isLoggedIn = false;

  late Future<String?> _photoFuture;
  late Future<Map<String, int>> _statsFuture;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final user = _supabase.auth.currentUser;
    setState(() {
      _currentUser = user;
      _isLoggedIn  = user != null;
      _photoFuture = _fetchPhotoUrl();
      _statsFuture = HistoryService().getStatsSummary();
    });
  }

  Future<String?> _fetchPhotoUrl() async {
    if (!_isLoggedIn || _currentUser == null) return null;
    try {
      final resp = await _supabase
          .from('profiles')
          .select('photo_url')
          .eq('uuid', _currentUser!.id)
          .single();
      final fileName = resp['photo_url'] as String?;
      if (fileName == null || fileName.isEmpty) return null;
      return await _supabase.storage
          .from('avatars')
          .createSignedUrl(fileName, 60);
    } catch (e) {
      debugPrint('fetchPhotoUrl: $e');
      return null;
    }
  }

  List<String> _tips(AppLocalizations l10n) => [
    l10n.homeTip0, l10n.homeTip1, l10n.homeTip2, l10n.homeTip3,
    l10n.homeTip4, l10n.homeTip5, l10n.homeTip6,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          if (_isLoggedIn)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FutureBuilder<String?>(
                future: _photoFuture,
                builder: (context, snap) {
                  ImageProvider? img;
                  Widget? child;
                  if (snap.connectionState == ConnectionState.done &&
                      snap.data != null) {
                    img = NetworkImage(snap.data!);
                  } else if (snap.connectionState == ConnectionState.waiting) {
                    child = const SizedBox(
                      width: 16, height: 16,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2),
                    );
                  } else {
                    child = const Icon(Icons.person_rounded,
                        color: Colors.white, size: 20);
                  }
                  return IconButton(
                    icon: CircleAvatar(
                      radius: 17,
                      backgroundColor: Colors.white.withOpacity(0.25),
                      backgroundImage: img,
                      child: child,
                    ),
                    onPressed: () async {
                      await context.pushNamed('profile');
                      _loadData();
                    },
                  );
                },
              ),
            ),
        ],
      ),
      drawer: CustomDrawer(
        isLoggedIn: _isLoggedIn,
        currentUser: _currentUser,
        onProfileUpdated: _loadData,
        onSignOutCompleted: () {
          _loadData();
          if (Scaffold.of(context).isDrawerOpen) context.pop();
          context.goNamed('home');
        },
      ),
      body: RefreshIndicator(
        onRefresh: () async => _loadData(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              _buildHero(l10n),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                child: Column(
                  children: [
                    _buildScanButton(context, l10n),
                    const SizedBox(height: 24),
                    if (_isLoggedIn)
                      _buildStats(l10n)
                    else
                      _buildLoginPrompt(context, l10n),
                    const SizedBox(height: 24),
                    _buildTip(l10n),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHero(AppLocalizations l10n) {
    final displayName =
        _currentUser?.email?.split('@').first ?? '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 44),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF3D5AFE), Color(0xFF1A237E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              shape: BoxShape.circle,
              border: Border.all(
                  color: Colors.white.withOpacity(0.25), width: 1.5),
            ),
            child: const Icon(Icons.shield_rounded, size: 52, color: Colors.white),
          ),
          const SizedBox(height: 18),
          Text(l10n.homeWelcome, style: Styles.homeTitle, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            _isLoggedIn && displayName.isNotEmpty
                ? l10n.homeGreeting(displayName)
                : l10n.homeTagline,
            style: Styles.homeSubtitle,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildScanButton(BuildContext context, AppLocalizations l10n) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () => context.goNamed('scan'),
        icon: const Icon(Icons.qr_code_scanner_rounded, size: 24),
        label: Text(l10n.homeScanButton),
        style: ElevatedButton.styleFrom(
          foregroundColor: Colors.white,
          backgroundColor: Styles.primaryColor,
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 8,
          shadowColor: Styles.primaryColor.withOpacity(0.45),
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  Widget _buildStats(AppLocalizations l10n) {
    return FutureBuilder<Map<String, int>>(
      future: _statsFuture,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const SizedBox(
              height: 80, child: Center(child: CircularProgressIndicator()));
        }
        final stats = snap.data ?? {};
        final total = stats['total'] ?? 0;
        if (total == 0) return const SizedBox();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(l10n.homeActivity,
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey.shade600)),
                TextButton.icon(
                  onPressed: () => context.goNamed('history'),
                  icon: const Icon(Icons.history_rounded, size: 16),
                  label: Text(l10n.homeSeeAll),
                  style: TextButton.styleFrom(
                      foregroundColor: Styles.primaryColor,
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      textStyle: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _statCard(l10n.homeStatTotal, total, Colors.blueAccent,
                    Icons.qr_code_scanner_rounded),
                const SizedBox(width: 10),
                _statCard(l10n.homeStatSafe, stats['safe'] ?? 0,
                    Styles.safeColor, Icons.verified_rounded),
                const SizedBox(width: 10),
                _statCard(l10n.homeStatWarning, stats['warning'] ?? 0,
                    Styles.warningColor, Icons.warning_amber_rounded),
                const SizedBox(width: 10),
                _statCard(l10n.homeStatDanger, stats['dangerous'] ?? 0,
                    Styles.dangerColor, Icons.gpp_bad_rounded),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _statCard(String label, int count, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.07),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 5),
            Text(count.toString(),
                style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w800,
                    color: color, letterSpacing: -0.5)),
            Text(label,
                style: TextStyle(
                    fontSize: 10,
                    color: color.withOpacity(0.8),
                    fontWeight: FontWeight.w600),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginPrompt(BuildContext context, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Styles.primaryColor.withOpacity(0.06),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Styles.primaryColor.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Styles.primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.lock_rounded,
                color: Styles.primaryColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.homeLoginPromptTitle,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 14)),
                const SizedBox(height: 4),
                Text(l10n.homeLoginPromptBody,
                    style: TextStyle(
                        fontSize: 12, height: 1.4,
                        color: Colors.grey.shade500)),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () => context.goNamed('login'),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    foregroundColor: Styles.primaryColor,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(l10n.homeLoginPromptButton,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 13)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTip(AppLocalizations l10n) {
    final tips = _tips(l10n);
    final tip  = tips[DateTime.now().day % tips.length];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.amber.withOpacity(0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.amber.withOpacity(0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.lightbulb_rounded,
                color: Colors.amber.shade700, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.securityTip,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 13)),
                const SizedBox(height: 4),
                Text(tip,
                    style: TextStyle(
                        fontSize: 13, height: 1.4,
                        color: Colors.grey.shade600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
