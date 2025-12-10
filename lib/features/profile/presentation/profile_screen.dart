import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import '../../../styles/styles.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final supabase = Supabase.instance.client;
  String? _username;
  String? _photoUrl; // Ahora guarda el NOMBRE del archivo, no la URL pública

  File? _newPhotoFile;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  // 1. OBTENER PERFIL (Nombre y NOMBRE del archivo de la foto)
  Future<void> _fetchProfile() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      final response = await supabase
          .from('profiles')
          .select('username, photo_url')
          .eq('uuid', user.id)
          .single();

      if (mounted) {
        setState(() {
          _username = response['username'] as String?;
          _photoUrl = response['photo_url'] as String?; // Guarda el nombre del archivo
        });
      }
    } catch (e) {
      print('Error al obtener perfil: $e');
    }
  }

  // 2. OBTENER URL FIRMADA (Para acceso a bucket privado)
  Future<String?> _getSignedUrl(String? fileName) async {
    if (fileName == null || fileName.isEmpty) return null;
    try {
      // Genera una URL válida por 60 segundos
      final url = await supabase.storage
          .from('avatars')
          .createSignedUrl(fileName, 60);
      return url;
    } on StorageException catch (e) {
      print('ERROR: No se pudo obtener la URL firmada: ${e.message}');
      return null;
    }
  }

  // 3. SELECCIONAR FOTO
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 50);

    if (pickedFile != null) {
      setState(() {
        _newPhotoFile = File(pickedFile.path);
      });
    }
  }

  // 4. SUBIR Y GUARDAR CAMBIOS
  Future<void> _saveChanges() async {
    if (_newPhotoFile == null) return;

    setState(() => _isLoading = true);

    try {
      final user = supabase.auth.currentUser!;
      final userId = user.id;

      // Paso A: Subir la imagen a Supabase Storage
      final fileExtension = _newPhotoFile!.path.split('.').last;
      final fileName = '$userId.$fileExtension';
      final filePath = fileName;

      await supabase.storage
          .from('avatars')
          .upload(
        filePath,
        _newPhotoFile!,
        fileOptions: const FileOptions(upsert: true), // Sobrescribe si ya existe
      );

      // Paso B: Actualizar la tabla 'profiles' con el NOMBRE del archivo
      await supabase.from('profiles').update({
        'photo_url': fileName, // Guardamos el nombre del archivo
      }).eq('uuid', userId);

      if (mounted) {
        setState(() {
          _photoUrl = fileName; // Actualiza el estado
          _newPhotoFile = null;
        });
        _showSnackbar('Foto de perfil actualizada con éxito.', isError: false);
      }

    } on StorageException catch (e) {
      print('ERROR DE STORAGE: ${e.message} (StatusCode: ${e.statusCode})');
      _showSnackbar('Error de Storage: ${e.message}', isError: true);
    } catch (e) {
      print('ERROR GENERAL: Error al guardar cambios: $e');
      _showSnackbar('Error al guardar cambios.', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Función para cerrar sesión
  Future<void> _signOut() async {
    try {
      await supabase.auth.signOut();
      if (mounted) context.goNamed('login');
    } catch (e) {
      _showSnackbar('Error al cerrar sesión.', isError: true);
    }
  }

  void _showSnackbar(String message, {bool isError = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;
    final email = user?.email ?? 'No disponible';
    final isDirty = _newPhotoFile != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Perfil'),
        backgroundColor: Styles.primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(Styles.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Sección de la Foto de Perfil (Usa FutureBuilder para URL Firmada)
            Center(
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  FutureBuilder<String?>(
                    // Solo intentar obtener la URL firmada si no hay una foto local previsualizando
                    future: _newPhotoFile != null ? null : _getSignedUrl(_photoUrl),
                    builder: (context, snapshot) {
                      ImageProvider<Object>? imageProvider;
                      Widget? childIcon;

                      if (_newPhotoFile != null) {
                        // Caso 1: Previsualización de la nueva foto local
                        imageProvider = FileImage(_newPhotoFile!);
                      } else if (snapshot.connectionState == ConnectionState.done && snapshot.data != null) {
                        // Caso 2: Foto de Supabase cargada (URL firmada)
                        imageProvider = NetworkImage(snapshot.data!);
                      } else if (_photoUrl != null && _photoUrl!.isNotEmpty && snapshot.connectionState == ConnectionState.waiting) {
                        // Caso 3: Cargando URL firmada
                        childIcon = const SizedBox(
                            width: 40,
                            height: 40,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3)
                        );
                      } else {
                        // Caso 4: Icono por defecto
                        childIcon = const Icon(Icons.person, size: 70, color: Colors.white);
                      }

                      return CircleAvatar(
                        radius: 60,
                        backgroundColor: Styles.primaryColor.withOpacity(0.5),
                        backgroundImage: imageProvider,
                        child: childIcon,
                      );
                    },
                  ),

                  // Botón para seleccionar la imagen
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Styles.primaryColor,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                        onPressed: _pickImage,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // 2. Campo de Nombre de Usuario
            Card(
              elevation: 2,
              margin: const EdgeInsets.only(bottom: 15),
              child: ListTile(
                leading: const Icon(Icons.badge),
                title: const Text('Nombre de Usuario'),
                subtitle: Text(_username ?? 'Cargando...'),
              ),
            ),

            // 3. Campo de Correo Electrónico
            Card(
              elevation: 2,
              margin: const EdgeInsets.only(bottom: 30),
              child: ListTile(
                leading: const Icon(Icons.email),
                title: const Text('Correo Electrónico'),
                subtitle: Text(email),
              ),
            ),

            // 4. Botón Guardar Cambios (Visible solo si hay una nueva foto)
            if (isDirty)
              Padding(
                padding: const EdgeInsets.only(bottom: 15.0),
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _saveChanges,
                  icon: _isLoading
                      ? const SizedBox(width: 15, height: 15, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.save),
                  label: const Text('Guardar Cambios'),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Styles.primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),

            // 5. Botón de Cerrar Sesión
            ElevatedButton.icon(
              onPressed: _signOut,
              icon: const Icon(Icons.logout),
              label: const Text('Cerrar Sesión'),
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.redAccent,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}