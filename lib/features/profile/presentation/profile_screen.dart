import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../l10n/app_localizations.dart';
import '../../../styles/styles.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _supabase  = Supabase.instance.client;
  String? _username;
  String? _photoUrl;
  File?   _newPhotoFile;
  bool    _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;
    try {
      final resp = await _supabase
          .from('profiles')
          .select('username, photo_url')
          .eq('uuid', user.id)
          .single();
      if (mounted) {
        setState(() {
          _username = resp['username'] as String?;
          _photoUrl = resp['photo_url'] as String?;
        });
      }
    } catch (e) {
      debugPrint('fetchProfile: $e');
    }
  }

  Future<String?> _getSignedUrl(String? fileName) async {
    if (fileName == null || fileName.isEmpty) return null;
    try {
      return await _supabase.storage
          .from('avatars')
          .createSignedUrl(fileName, 60);
    } on StorageException catch (e) {
      debugPrint('signedUrl: ${e.message}');
      return null;
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 60);
    if (picked != null) setState(() => _newPhotoFile = File(picked.path));
  }

  Future<void> _saveChanges() async {
    final l10n = AppLocalizations.of(context)!;
    if (_newPhotoFile == null) return;
    setState(() => _isLoading = true);
    try {
      final userId = _supabase.auth.currentUser!.id;
      final ext = _newPhotoFile!.path.split('.').last;
      final fileName = '$userId.$ext';
      await _supabase.storage.from('avatars').upload(
            fileName, _newPhotoFile!,
            fileOptions: const FileOptions(upsert: true),
          );
      await _supabase
          .from('profiles')
          .update({'photo_url': fileName}).eq('uuid', userId);
      if (mounted) {
        setState(() {
          _photoUrl = fileName;
          _newPhotoFile = null;
        });
        _snack(l10n.profilePhotoUpdated, isError: false);
      }
    } on StorageException catch (e) {
      if (mounted) _snack(AppLocalizations.of(context)!.profileStorageError(e.message), isError: true);
    } catch (_) {
      if (mounted) _snack(AppLocalizations.of(context)!.profileSaveError, isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _signOut() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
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
            Text(l10n.profileSignOutTitle,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w700)),
          ],
        ),
        content: Text(l10n.profileSignOutConfirm,
            style: const TextStyle(fontSize: 14, height: 1.5)),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(l10n.cancelButton)),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Styles.dangerColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.signOut),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await _supabase.auth.signOut();
      if (mounted) context.goNamed('home');
    }
  }

  void _snack(String msg, {required bool isError}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? Styles.dangerColor : Styles.safeColor,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n  = AppLocalizations.of(context)!;
    final user  = _supabase.auth.currentUser;
    final email = user?.email ?? l10n.noData;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileTitle)),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 36, 24, 36),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Styles.primaryColor, Styles.primaryDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      FutureBuilder<String?>(
                        future: _newPhotoFile != null
                            ? null
                            : _getSignedUrl(_photoUrl),
                        builder: (context, snap) {
                          ImageProvider? img;
                          Widget? child;
                          if (_newPhotoFile != null) {
                            img = FileImage(_newPhotoFile!);
                          } else if (snap.connectionState ==
                                  ConnectionState.done &&
                              snap.data != null) {
                            img = NetworkImage(snap.data!);
                          } else if (_photoUrl != null &&
                              snap.connectionState ==
                                  ConnectionState.waiting) {
                            child = const SizedBox(
                              width: 32, height: 32,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 3),
                            );
                          } else {
                            child = const Icon(Icons.person_rounded,
                                size: 52, color: Colors.white);
                          }
                          return CircleAvatar(
                            radius: 52,
                            backgroundColor: Colors.white.withOpacity(0.2),
                            backgroundImage: img,
                            child: child,
                          );
                        },
                      ),
                      GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                  color: Colors.black.withOpacity(0.15),
                                  blurRadius: 6)
                            ],
                          ),
                          child: const Icon(Icons.camera_alt_rounded,
                              color: Styles.primaryColor, size: 18),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    _username ?? '…',
                    style: const TextStyle(
                        color: Colors.white, fontSize: 20,
                        fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(email,
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.75),
                          fontSize: 13)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _infoCard(context, l10n),
                  const SizedBox(height: 20),
                  if (_newPhotoFile != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _isLoading ? null : _saveChanges,
                          icon: _isLoading
                              ? const SizedBox(
                                  width: 18, height: 18,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2))
                              : const Icon(Icons.save_rounded),
                          label: Text(l10n.profileSaveChanges),
                          style: Styles.elevatedButton(Styles.safeColor),
                        ),
                      ),
                    ),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _signOut,
                      icon: const Icon(Icons.logout_rounded),
                      label: Text(l10n.signOut),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Styles.dangerColor,
                        side: BorderSide(
                            color: Styles.dangerColor.withOpacity(0.5),
                            width: 1.5),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        textStyle: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15),
                      ),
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

  Widget _infoCard(BuildContext context, AppLocalizations l10n) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).dividerTheme.color ?? Colors.grey.shade200,
        ),
      ),
      child: Column(
        children: [
          _infoTile(context, icon: Icons.badge_rounded,
              label: l10n.profileUsername, value: _username ?? '…'),
          const Divider(height: 1),
          _infoTile(context, icon: Icons.email_rounded,
              label: l10n.profileEmail,
              value: _supabase.auth.currentUser?.email ?? l10n.noData),
        ],
      ),
    );
  }

  Widget _infoTile(BuildContext context,
      {required IconData icon,
      required String label,
      required String value}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Styles.primaryColor.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: Styles.primaryColor),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade500,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.3)),
                const SizedBox(height: 2),
                Text(value,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
