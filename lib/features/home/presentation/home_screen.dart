import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_shield/features/home/presentation/widgets/custom_drawer.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../styles/styles.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final supabase = Supabase.instance.client;
  // Nota: currentUser DEBE ser actualizado al llamar a _checkLoginStatus
  User? _currentUser = Supabase.instance.client.auth.currentUser;
  bool _isLoggedIn = false;

  // Variable para gestionar el estado del Future de la foto
  late Future<String?> _photoUrlFuture;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
    // Inicializar el Future
    _photoUrlFuture = _fetchPhotoUrl();
  }

  void _checkLoginStatus() {
    final latestUser = supabase.auth.currentUser;

    setState(() {
      _currentUser = latestUser;
      _isLoggedIn = latestUser != null;
      _photoUrlFuture = _fetchPhotoUrl();
    });
  }

  // --- FUNCIÓN REQUERIDA: Obtener la URL de la foto ---
  Future<String?> _fetchPhotoUrl() async {
    if (!_isLoggedIn || _currentUser == null) return null;

    try {
      final response = await supabase
          .from('profiles')
          .select('photo_url')
          .eq('uuid', _currentUser!.id)
          .single();

      final fileName = response['photo_url'] as String?;
      if (fileName == null || fileName.isEmpty) {
        return null;
      }

      final signedUrl = await supabase.storage
          .from('avatars')
          .createSignedUrl(fileName, 60);

      return signedUrl;

    } catch (e) {
      print('Error al obtener la URL de la foto para el AppBar: $e');
      return null;
    }
  }

  void _refreshPhoto() {
    setState(() {
      _photoUrlFuture = _fetchPhotoUrl();
    });
  }

  void _onUserSignedOut() {

    _checkLoginStatus();
    if (Scaffold.of(context).isDrawerOpen) {
      context.pop();
    }

    context.goNamed('home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --- APP BAR ---
      appBar: AppBar(
        title: const Text('QR Shield'),
        backgroundColor: Styles.primaryColor,
        elevation: 0,
        actions: [
          if (_isLoggedIn)
            Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: FutureBuilder<String?>(
                future: _photoUrlFuture,
                builder: (context, snapshot) {
                  ImageProvider<Object>? imageProvider;
                  Widget? childIcon;

                  if (snapshot.connectionState == ConnectionState.done && snapshot.data != null) {
                    imageProvider = NetworkImage(snapshot.data!);
                  } else if (snapshot.connectionState == ConnectionState.waiting) {
                    childIcon = const SizedBox(
                        width: 15,
                        height: 15,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                    );
                  } else {
                    childIcon = const Icon(Icons.person, color: Colors.white, size: 20);
                  }

                  return IconButton(
                    icon: CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.white.withOpacity(0.3),
                      backgroundImage: imageProvider,
                      child: childIcon,
                    ),
                    onPressed: () async {
                      await context.pushNamed('profile');
                      _refreshPhoto();
                    },
                  );
                },
              ),
            ),
        ],
      ),

      // ---  DRAWER (Menú Lateral) ---

      drawer: CustomDrawer(
        isLoggedIn: _isLoggedIn,
        currentUser: _currentUser,
        onProfileUpdated: _refreshPhoto,
        onSignOutCompleted: _onUserSignedOut,
      ),

      // --- CUERPO PRINCIPAL ---
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Bienvenido a QR Shield',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: () {
                context.goNamed('scan');
              },
              icon: const Icon(Icons.qr_code_scanner, size: 30),
              label: const Text('Escanear Código', style: TextStyle(fontSize: 18)),
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Styles.primaryColor,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}