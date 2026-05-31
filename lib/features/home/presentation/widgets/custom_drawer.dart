import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../styles/styles.dart';

class _ProfileData {
  final String? username;
  final String? photoUrl;
  _ProfileData({this.username, this.photoUrl});
}

class CustomDrawer extends StatelessWidget {
  final bool isLoggedIn;
  final User? currentUser;
  final VoidCallback? onProfileUpdated;
  final VoidCallback? onSignOutCompleted;

  const CustomDrawer({
    super.key,
    required this.isLoggedIn,
    this.currentUser,
    this.onProfileUpdated,
    this.onSignOutCompleted,
  });

  Future<_ProfileData> _fetchProfileData() async {
    if (!isLoggedIn || currentUser == null) return _ProfileData();
    final supabase = Supabase.instance.client;
    try {
      final response = await supabase
          .from('profiles')
          .select('username, photo_url')
          .eq('uuid', currentUser!.id)
          .single();
      final username  = response['username'] as String?;
      final fileName  = response['photo_url'] as String?;
      String? signedUrl;
      if (fileName != null && fileName.isNotEmpty) {
        signedUrl = await supabase.storage
            .from('avatars')
            .createSignedUrl(fileName, 60);
      }
      return _ProfileData(username: username, photoUrl: signedUrl);
    } catch (e) {
      debugPrint('Drawer fetchProfile: $e');
      return _ProfileData();
    }
  }

  Future<void> _performSignOut(BuildContext context, AppLocalizations l10n) async {
    try {
      await Supabase.instance.client.auth.signOut();
      if (context.mounted) context.pop();
      onSignOutCompleted?.call();
    } on Exception catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(l10n.drawerSignOutError(e.toString())),
          backgroundColor: Styles.dangerColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ));
      }
    }
  }

  void _showSignOutConfirmation(BuildContext context, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: Styles.dangerColor.withOpacity(0.1),
                  shape: BoxShape.circle),
              child:
                  Icon(Icons.logout_rounded, color: Styles.dangerColor, size: 22),
            ),
            const SizedBox(width: 12),
            Text(l10n.drawerSignOutTitle,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w700)),
          ],
        ),
        content: Text(l10n.drawerSignOutBody,
            style: const TextStyle(fontSize: 14, height: 1.5)),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: Text(l10n.cancelButton)),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Styles.dangerColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            onPressed: () {
              Navigator.of(dialogCtx).pop();
              _performSignOut(context, l10n);
            },
            child: Text(l10n.signOut),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Drawer(
      child: Column(
        children: [
          // Header
          FutureBuilder<_ProfileData>(
            future: isLoggedIn
                ? _fetchProfileData()
                : Future.value(_ProfileData()),
            builder: (context, snapshot) {
              String? username;
              final email = currentUser?.email;
              ImageProvider? imageProvider;
              Widget? avatarChild;

              if (snapshot.connectionState == ConnectionState.done &&
                  snapshot.hasData && isLoggedIn) {
                final data = snapshot.data!;
                username = data.username;
                if (data.photoUrl != null) {
                  imageProvider = NetworkImage(data.photoUrl!);
                }
              }

              if (snapshot.connectionState == ConnectionState.waiting &&
                  isLoggedIn) {
                avatarChild = const SizedBox(
                  width: 28, height: 28,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2),
                );
              } else if (imageProvider == null) {
                avatarChild = Icon(
                  isLoggedIn ? Icons.person_rounded : Icons.lock_open_rounded,
                  size: 32,
                  color: Colors.white,
                );
              }

              return Container(
                width: double.infinity,
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 20,
                  left: 20, right: 20, bottom: 24,
                ),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Styles.primaryColor, Styles.primaryDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: isLoggedIn
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 32,
                            backgroundColor: Colors.white.withOpacity(0.2),
                            backgroundImage: imageProvider,
                            child: avatarChild,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            username?.isNotEmpty == true
                                ? username!
                                : (email?.split('@').first ?? l10n.profileUsername),
                            style: const TextStyle(
                              color: Colors.white, fontSize: 18,
                              fontWeight: FontWeight.w800, letterSpacing: -0.3,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          if (email != null)
                            Text(
                              email,
                              style: TextStyle(
                                  color: Colors.white.withOpacity(0.65),
                                  fontSize: 12),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(
                              color: Styles.safeColor.withOpacity(0.25),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                  color: Styles.safeColor.withOpacity(0.5)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 6, height: 6,
                                  decoration: const BoxDecoration(
                                      color: Styles.safeColor,
                                      shape: BoxShape.circle),
                                ),
                                const SizedBox(width: 5),
                                Text(l10n.drawerOnline,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: Colors.white.withOpacity(0.15),
                            child: avatarChild,
                          ),
                          const SizedBox(height: 14),
                          const Text('QR Shield',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800)),
                          const SizedBox(height: 4),
                          Text(l10n.drawerLoginPrompt,
                              style: TextStyle(
                                  color: Colors.white.withOpacity(0.7),
                                  fontSize: 12)),
                        ],
                      ),
              );
            },
          ),

          // Nav items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _navTile(context,
                    icon: Icons.qr_code_scanner_rounded,
                    label: l10n.drawerScanQr,
                    onTap: () {
                      context.pop();
                      context.goNamed('scan');
                    }),
                _navTile(context,
                    icon: Icons.history_rounded,
                    label: l10n.drawerHistory,
                    onTap: () {
                      context.pop();
                      context.goNamed('history');
                    }),
                _navTile(context,
                    icon: Icons.person_outline_rounded,
                    label: l10n.drawerProfile,
                    onTap: () async {
                      context.pop();
                      await context.pushNamed('profile');
                      onProfileUpdated?.call();
                    }),
                _sectionLabel(l10n.drawerSectionTools,
                    Icons.security_rounded, Styles.primaryColor),
                _navTile(context,
                    icon: Icons.construction_rounded,
                    label: l10n.drawerTools,
                    onTap: () {
                      context.pop();
                      context.goNamed('tools');
                    }),
                _sectionLabel(l10n.drawerSectionSettings,
                    Icons.tune_rounded, Colors.grey.shade400),
                _navTile(context,
                    icon: Icons.settings_rounded,
                    label: l10n.drawerSettings,
                    onTap: () {
                      context.pop();
                      context.goNamed('settings');
                    }),
                const Divider(height: 24),
                if (isLoggedIn)
                  _navTile(context,
                      icon: Icons.logout_rounded,
                      label: l10n.signOut,
                      color: Styles.dangerColor,
                      onTap: () => _showSignOutConfirmation(context, l10n))
                else ...[
                  _navTile(context,
                      icon: Icons.login_rounded,
                      label: l10n.signIn,
                      onTap: () {
                        context.pop();
                        context.goNamed('login');
                      }),
                  _navTile(context,
                      icon: Icons.app_registration_rounded,
                      label: l10n.register,
                      onTap: () {
                        context.pop();
                        context.goNamed('register');
                      }),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String title, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
      child: Row(
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 6),
          Text(title,
              style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: color,
                  letterSpacing: 1.2)),
        ],
      ),
    );
  }

  Widget _navTile(BuildContext context,
      {required IconData icon,
      required String label,
      required VoidCallback onTap,
      Color? color}) {
    final effectiveColor =
        color ?? Theme.of(context).iconTheme.color;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        child: Row(
          children: [
            Icon(icon, size: 20, color: effectiveColor),
            const SizedBox(width: 16),
            Text(label,
                style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w500, color: color)),
          ],
        ),
      ),
    );
  }
}
