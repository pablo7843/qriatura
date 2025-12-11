import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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

  // --- Obtener datos y URL firmada de la foto ---
  Future<_ProfileData> _fetchProfileData() async {
    if (!isLoggedIn || currentUser == null) {
      return _ProfileData();
    }

    final supabase = Supabase.instance.client;
    String? username;
    String? signedUrl;

    try {
      final response = await supabase
          .from('profiles')
          .select('username, photo_url')
          .eq('uuid', currentUser!.id)
          .single();

      username = response['username'] as String?;
      final fileName = response['photo_url'] as String?;

      if (fileName != null && fileName.isNotEmpty) {
        signedUrl = await supabase.storage
            .from('avatars')
            .createSignedUrl(fileName, 60);
      }
    } catch (e) {
      print('Error al obtener datos del perfil para el Drawer: $e');
    }

    return _ProfileData(username: username, photoUrl: signedUrl);
  }

  // Método para cerrar sesión
  Future<void> _signOut(BuildContext context) async {

    try {
      await Supabase.instance.client.auth.signOut();
      // Cierra el drawer
      if (context.mounted) context.pop();
      // Llama al callback para forzar la actualización en HomeScreen
      if (onSignOutCompleted != null) {
        onSignOutCompleted!();
      }

    } on Exception catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al cerrar sesión: ${e.toString()}'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // --- HEADER DEL DRAWER  ---
          FutureBuilder<_ProfileData>(
            future: isLoggedIn ? _fetchProfileData() : Future.value(_ProfileData()),
            builder: (context, snapshot) {

              String displayName = isLoggedIn
                  ? (currentUser?.email ?? 'Usuario/a')
                  : 'Sin Sesión';
              ImageProvider<Object>? imageProvider;
              Widget? childIcon;

              if (snapshot.connectionState == ConnectionState.done && snapshot.hasData && isLoggedIn) {
                final profileData = snapshot.data!;

                if (profileData.username != null && profileData.username!.isNotEmpty) {
                  displayName = profileData.username!;
                } else if (currentUser?.email != null) {
                  displayName = currentUser!.email!;
                }

                if (profileData.photoUrl != null) {
                  imageProvider = NetworkImage(profileData.photoUrl!);
                } else {
                  childIcon = const Icon(
                    Icons.person,
                    size: 35,
                    color: Color(0xFF3D5AFE),
                  );
                }
              } else if (!isLoggedIn) {
                childIcon = const Icon(
                  Icons.lock_open,
                  size: 35,
                  color: Color(0xFF3D5AFE),
                );
              }

              if (snapshot.connectionState == ConnectionState.waiting && isLoggedIn) {
                childIcon = const SizedBox(
                    width: 30,
                    height: 30,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                );
              }

              return DrawerHeader(
                decoration: const BoxDecoration(
                  color: Color(0xFF3D5AFE),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.white,
                      backgroundImage: imageProvider,
                      child: childIcon,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      displayName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      isLoggedIn ? 'Conectado' : 'Por favor, inicia sesión',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          // --- BOTONES DE NAVEGACIÓN ---
          ListTile(
            leading: const Icon(Icons.qr_code_scanner),
            title: const Text('Escanear QR'),
            onTap: () {
              context.pop();
              context.goNamed('scan');
            },
          ),

          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('Historial'),
            onTap: () {
              context.pop();
              context.goNamed('history');
            },
          ),

          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Perfil'),
            onTap: () async {
              context.pop();
              await context.pushNamed('profile');
              if (onProfileUpdated != null) {
                onProfileUpdated!();
              }
            },
          ),

          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Configuración'),
            onTap: () {
              context.pop();
              context.goNamed('settings');
            },
          ),

          // --- Pie de página y Botones de Autenticación ---
          const Divider(),

          if (isLoggedIn)
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Cerrar Sesión', style: TextStyle(color: Colors.red)),
              onTap: () => _signOut(context),
            )
          else
            Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.login),
                  title: const Text('Iniciar Sesión'),
                  onTap: () {
                    context.pop();
                    context.goNamed('login');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.app_registration),
                  title: const Text('Registrarse'),
                  onTap: () {
                    context.pop();
                    context.goNamed('register');
                  },
                ),
              ],
            ),
        ],
      ),
    );
  }
}