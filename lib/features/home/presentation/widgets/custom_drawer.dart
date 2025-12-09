import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CustomDrawer extends StatelessWidget {
  final bool isLoggedIn;
  final User? currentUser;

  const CustomDrawer({
    super.key,
    required this.isLoggedIn,
    this.currentUser,
  });

  // Método para cerrar sesión
  Future<void> _signOut(BuildContext context) async {
    try {
      await Supabase.instance.client.auth.signOut();
      // Cerramos el drawer después de cerrar sesión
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
    final size = MediaQuery.of(context).size;

    // El widget DrawerWrapper nos permite personalizar el ancho y la animación
    return Drawer(
      // Este Builder es necesario para poder usar MediaQuery dentro del Drawer
      child: Builder(
        builder: (context) {
          return Container(
            // Definimos el ancho del 40%
            width: size.width * 0.70, // Usamos 70% para que sea visible la difuminación
            color: Colors.white,

            child: Column(
              children: [
                // --- HEADER DEL DRAWER (Perfil) ---
                DrawerHeader(
                  decoration: const BoxDecoration(
                    color: Color(0xFF3D5AFE),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Ícono/Imagen de perfil
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: Colors.white,
                        child: Icon(
                          isLoggedIn ? Icons.person : Icons.lock_open,
                          size: 35,
                          color: const Color(0xFF3D5AFE),
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Nombre/Email del usuario
                      Text(
                        isLoggedIn
                            ? currentUser?.email ?? 'Usuario'
                            : 'Bienvenido/a',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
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
                ),

                // --- BOTONES DE NAVEGACIÓN (Funcionales y Pendientes) ---

                // 1. Escanear QR
                ListTile(
                  leading: const Icon(Icons.qr_code_scanner),
                  title: const Text('Escanear QR'),
                  onTap: () {
                    context.pop(); // Cerrar el drawer
                    context.goNamed('scan');
                  },
                ),

                // 2. Historial (Pendiente)
                ListTile(
                  leading: const Icon(Icons.history),
                  title: const Text('Historial'),
                  onTap: () {
                    context.pop();
                    // TODO: context.goNamed('history');
                  },
                ),

                // 3. Perfil (Pendiente)
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: const Text('Perfil'),
                  onTap: () {
                    context.pop();
                    // TODO: context.goNamed('profile');
                  },
                ),

                // 4. Configuración (Pendiente)
                ListTile(
                  leading: const Icon(Icons.settings),
                  title: const Text('Configuración'),
                  onTap: () {
                    context.pop();
                    // TODO: context.goNamed('settings');
                  },
                ),

                const Spacer(), // Empuja el contenido restante hacia abajo

                const Divider(),

                // --- BOTONES DE AUTENTICACIÓN (Condicionales) ---

                if (isLoggedIn)
                // Opción 1: Usuario logueado -> Cerrar Sesión
                  ListTile(
                    leading: const Icon(Icons.logout, color: Colors.red),
                    title: const Text('Cerrar Sesión', style: TextStyle(color: Colors.red)),
                    onTap: () => _signOut(context),
                  )
                else
                // Opción 2: Usuario no logueado -> Login y Registro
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
                const SizedBox(height: 10),
              ],
            ),
          );
        },
      ),
    );
  }
}