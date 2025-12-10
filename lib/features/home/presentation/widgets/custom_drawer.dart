import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _ProfileData {
  final String? username;
  final String? photoUrl; // URL firmada de la foto

  _ProfileData({this.username, this.photoUrl});
}

class CustomDrawer extends StatelessWidget {
  final bool isLoggedIn;
  final User? currentUser;
  // NUEVO: Función de callback para notificar al HomeScreen
  final VoidCallback? onProfileUpdated;

  const CustomDrawer({
    super.key,
    required this.isLoggedIn,
    this.currentUser,
    this.onProfileUpdated, // Recibimos el callback
  });

  // --- FUNCIÓN UNIFICADA: Obtener datos y URL firmada de la foto ---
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
  // --------------------------------------------------------

  // Método para cerrar sesión
  Future<void> _signOut(BuildContext context) async {
    try {
      await Supabase.instance.client.auth.signOut();
      if (context.mounted) context.pop();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al cerrar sesión: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // --- HEADER DEL DRAWER (Perfil y Foto) ---
          FutureBuilder<_ProfileData>(
            future: _fetchProfileData(),
            builder: (context, snapshot) {

              String displayName = currentUser?.email ?? 'Usuario/a';
              ImageProvider<Object>? imageProvider;
              Widget? childIcon;

              if (snapshot.connectionState == ConnectionState.done && snapshot.hasData) {
                final profileData = snapshot.data!;

                if (profileData.username != null) {
                  displayName = profileData.username!;
                }

                if (profileData.photoUrl != null) {
                  imageProvider = NetworkImage(profileData.photoUrl!);
                } else {
                  childIcon = Icon(
                    isLoggedIn ? Icons.person : Icons.lock_open,
                    size: 35,
                    color: const Color(0xFF3D5AFE),
                  );
                }
              } else if (snapshot.connectionState == ConnectionState.waiting) {
                displayName = 'Cargando...';
                childIcon = const CircularProgressIndicator(color: Color(0xFF3D5AFE));
              } else {
                childIcon = Icon(
                  isLoggedIn ? Icons.person : Icons.lock_open,
                  size: 35,
                  color: const Color(0xFF3D5AFE),
                );
              }

              return DrawerHeader(
                decoration: const BoxDecoration(
                  color: Color(0xFF3D5AFE),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Avatar/Foto
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.white,
                      backgroundImage: imageProvider,
                      child: childIcon,
                    ),
                    const SizedBox(height: 10),
                    // Nombre/Email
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
                    // Estado
                    Text(
                      isLoggedIn ? 'Conectado' : 'Sin Sesión',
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
              // TODO: context.goNamed('history');
            },
          ),

          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Perfil'),
            onTap: () async {
              context.pop(); // Cierra el drawer

              // Navega al perfil y espera a que la pantalla de perfil se cierre
              await context.pushNamed('profile');

              // Si la foto se actualizó, notifica al HomeScreen para que recargue el Future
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
              // ⬅️ CAMBIO APLICADO: Navegación correcta a la ruta 'settings'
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