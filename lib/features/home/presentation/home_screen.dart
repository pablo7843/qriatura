import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../styles/styles.dart';
// Importamos el nuevo Drawer personalizado
import 'widgets/custom_drawer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final supabase = Supabase.instance.client;
  bool _isLoggedIn = false;
  User? _currentUser; // Para guardar la información del usuario

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
    supabase.auth.onAuthStateChange.listen((data) {
      _checkAuthStatus();
    });
  }

  void _checkAuthStatus() {
    final session = supabase.auth.currentSession;
    final user = session?.user;

    final isLoggedIn = user != null;

    if (_isLoggedIn != isLoggedIn || _currentUser != user) {
      setState(() {
        _isLoggedIn = isLoggedIn;
        _currentUser = user; // Guardar el objeto User
      });
    }
  }

  // No necesitamos el signOut aquí, lo moveremos al Drawer

  @override
  Widget build(BuildContext context) {
    // Definimos el GlobalKey para abrir el Drawer desde el AppBar
    final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

    return WillPopScope(
      onWillPop: () async => true,
      child: Scaffold(
        key: _scaffoldKey, // Asignamos la clave al Scaffold

        // --- 1. BARRA SUPERIOR (HEADER) ---
        appBar: AppBar(
          automaticallyImplyLeading: false, // Desactiva el icono por defecto
          title: Text("QR Shield", style: Styles.homeTitle.copyWith(fontSize: 22, color: Colors.white)),
          backgroundColor: const Color(0xFF3D5AFE),

          leading: IconButton(
            icon: const Icon(Icons.menu, color: Colors.white, size: 30),
            onPressed: () {
              // Abrir el Drawer personalizado
              _scaffoldKey.currentState?.openDrawer();
            },
          ),

          actions: [
            // --- 2. FOTO DE PERFIL (Placeholder) ---
            Padding(
              padding: const EdgeInsets.only(right: 15),
              child: InkWell(
                onTap: () {
                  // TODO: Ir a la pantalla de Perfil
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Ir a Perfil (Pendiente)')),
                  );
                },
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(
                    _isLoggedIn ? Icons.person : Icons.lock_open,
                    color: const Color(0xFF3D5AFE),
                  ),
                ),
              ),
            ),
          ],
        ),

        // --- 3. MENÚ DESPLEGABLE LATERAL ---
        // Usaremos el Drawer por defecto y le daremos estilos.
        drawer: CustomDrawer(
          isLoggedIn: _isLoggedIn,
          currentUser: _currentUser,
          // La navegación a Login/Register se maneja dentro del Drawer
        ),

        // --- 4. CUERPO DE LA PANTALLA ---
        body: Container(
          // Eliminamos el botón de escanear y el de autenticación del centro
          // y solo dejamos el fondo de degradado para el cuerpo.
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF3D5AFE), Color(0xFF6C63FF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: const Center(
            // Dejamos solo el logo central (o el contenido que quieras)
            child: Icon(
              Icons.shield_outlined,
              size: 180,
              color: Colors.white54,
            ),
          ),
        ),
      ),
    );
  }

// Eliminamos los métodos _buildAuthenticatedButtons y _buildUnauthenticatedButton
// ya que la lógica se mueve al Drawer.
}