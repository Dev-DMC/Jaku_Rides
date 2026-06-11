// ignore: file_names
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:app_prueba/src/presentation/pages/auth/code/code_page.dart';
// database removed: saving form to text file instead

// ─────────────────────────────────────────────
//  PALETA
// ─────────────────────────────────────────────
const Color kPrimary = Color(0xFF1DB89A);
const Color kFieldBg = Color(0xFFEEEEEE);
const Color kTextDark = Color(0xFF1A1A2E);
const Color kTextHint = Color(0xFF9E9E9E);
const Color kIconBg = Color(0xFFD6D6D6);

// ─────────────────────────────────────────────
//  MODELO DE PAÍS
// ─────────────────────────────────────────────
class _Country {
  final String name;
  final String flag; // emoji
  final String code; // e.g. "+591"

  const _Country({required this.name, required this.flag, required this.code});
}

// Lista de países disponibles en el selector
const List<_Country> _kCountries = [
  _Country(name: 'Bolivia', flag: '🇧🇴', code: '+591'),
  _Country(name: 'Argentina', flag: '🇦🇷', code: '+54'),
  _Country(name: 'Brasil', flag: '🇧🇷', code: '+55'),
  _Country(name: 'Chile', flag: '🇨🇱', code: '+56'),
  _Country(name: 'Colombia', flag: '🇨🇴', code: '+57'),
  _Country(name: 'Ecuador', flag: '🇪🇨', code: '+593'),
  _Country(name: 'México', flag: '🇲🇽', code: '+52'),
  _Country(name: 'Paraguay', flag: '🇵🇾', code: '+595'),
  _Country(name: 'Perú', flag: '🇵🇪', code: '+51'),
  _Country(name: 'Uruguay', flag: '🇺🇾', code: '+598'),
  _Country(name: 'Venezuela', flag: '🇻🇪', code: '+58'),
  _Country(name: 'España', flag: '🇪🇸', code: '+34'),
  _Country(name: 'EE.UU.', flag: '🇺🇸', code: '+1'),
];

// ─────────────────────────────────────────────
//  WIDGET PRINCIPAL  (StatefulWidget para el
//  país seleccionado y búsqueda en BottomSheet)
// ─────────────────────────────────────────────
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // País seleccionado por defecto: Bolivia
  _Country _selected = _kCountries.first;
  File? _avatarFile;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    // No cargar avatar guardado, siempre usar el avatar por defecto
    // Los campos de texto comienzan vacíos por defecto
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<Directory> _getAvatarDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final dir = Directory(path.join(appDir.path, 'assets', 'avatar'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<void> _pickAvatar() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image, allowMultiple: false);
    if (result == null || result.files.isEmpty || result.files.single.path == null) {
      return;
    }

    final pickedFile = File(result.files.single.path!);
    final dir = await _getAvatarDirectory();
    final fileName = 'avatar${path.extension(pickedFile.path)}';
    final savedFile = File(path.join(dir.path, fileName));

    await pickedFile.copy(savedFile.path);
    setState(() => _avatarFile = savedFile);
  }

  // Abre el BottomSheet con buscador de países
  void _openCountryPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CountryPickerSheet(
        current: _selected,
        onSelect: (country) {
          setState(() => _selected = country);
          Navigator.pop(context);
        },
      ),
    );
  }

  Future<void> _onSend() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Por favor ingresa tu nombre')));
      return;
    }
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Por favor ingresa tu correo')));
      return;
    }
    if (!email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Correo inválido')));
      return;
    }
    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Por favor ingresa tu celular')));
      return;
    }

    final row = {'name': name, 'email': email, 'phone': phone, 'avatar': _avatarFile?.path};

    setState(() => _saving = true);
    try {
      // Guardar en archivo de texto dentro del directorio de documentos de la app
      final saveDir = Directory(path.join(Directory.current.path, 'lib', 'db', 'prueba'));
      if (!await saveDir.exists()) await saveDir.create(recursive: true);
      // Use phone as unique identifier (digits only)
      final sanitizedPhone = phone.replaceAll(RegExp(r'\D'), '');
      final id = sanitizedPhone.isNotEmpty ? sanitizedPhone : DateTime.now().millisecondsSinceEpoch.toString();

      final txtFile = File(path.join(saveDir.path, '$id.txt'));

      // If file exists, ask for confirmation before overwriting and create a backup
      if (await txtFile.exists()) {
        if (!mounted) return;

        final prefFile = File(path.join(saveDir.path, 'prefs.txt'));
        bool alwaysOverwrite = false;
        if (await prefFile.exists()) {
          final prefContent = await prefFile.readAsString();
          alwaysOverwrite = prefContent.trim() == 'always_overwrite=true';
        }

        bool proceed = true;
        bool rememberChoice = false;

        if (!alwaysOverwrite) {
          final res = await showDialog<bool>(
            context: context,
            builder: (ctx) {
              return StatefulBuilder(
                builder: (c, setStateDialog) {
                  return AlertDialog(
                    title: const Text('Sobrescribir datos'),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Ya existe un registro para $phone. ¿Deseas sobrescribirlo?'),
                        const SizedBox(height: 8),
                        CheckboxListTile(
                          value: rememberChoice,
                          onChanged: (v) => setStateDialog(() => rememberChoice = v ?? false),
                          title: const Text('No preguntar de nuevo'),
                          controlAffinity: ListTileControlAffinity.leading,
                        ),
                      ],
                    ),
                    actions: [
                      TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancelar')),
                      TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Sobrescribir')),
                    ],
                  );
                },
              );
            },
          );
          proceed = res ?? false;
          if (!proceed) {
            setState(() => _saving = false);
            return;
          }
        }

        if (rememberChoice) {
          await prefFile.writeAsString('always_overwrite=true');
        }

        // create backup copy
        final backupName = '${id}_backup_${DateTime.now().millisecondsSinceEpoch}.txt';
        final backupFile = File(path.join(saveDir.path, backupName));
        await txtFile.copy(backupFile.path);
      }

      // If avatar selected, copy/overwrite with a name based on phone id, backing up existing
      String savedAvatarPath = '';
      if (_avatarFile != null && await _avatarFile!.exists()) {
        final ext = path.extension(_avatarFile!.path);
        final avatarName = '${id}_avatar$ext';
        final avatarDest = File(path.join(saveDir.path, avatarName));
        if (await avatarDest.exists()) {
          final avatarBackup = File(
            path.join(saveDir.path, '${id}_avatar_backup_${DateTime.now().millisecondsSinceEpoch}$ext'),
          );
          await avatarDest.copy(avatarBackup.path);
          await avatarDest.delete();
        }
        await _avatarFile!.copy(avatarDest.path);
        savedAvatarPath = avatarDest.path;
      }

      final contents = 'name:${row['name']}\nemail:${row['email']}\nphone:${row['phone']}\navatar:${savedAvatarPath}\n';
      await txtFile.writeAsString(contents);

      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Datos guardados')));

      // Navigate to CodePage and clear form when returning
      await Navigator.push(context, MaterialPageRoute(builder: (_) => CodePage(phone: phone)));

      // Clear form fields and avatar after returning from CodePage
      if (mounted) {
        setState(() {
          _nameController.clear();
          _emailController.clear();
          _phoneController.clear();
          _avatarFile = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error al guardar los datos')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 12),

              // ── Back button ──
              _BackButton(),
              const SizedBox(height: 8),

              // ── Título ──
              const Text(
                'Confirmar tu información',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: kTextDark, letterSpacing: -0.2),
              ),
              const SizedBox(height: 28),

              // ── Avatar ──
              _AvatarPicker(avatarFile: _avatarFile, onPlusTap: _pickAvatar),
              const SizedBox(height: 48),

              // ── Campo Nombre ──
              _InputField(hint: 'Nombre', controller: _nameController),
              const SizedBox(height: 16),

              // ── Campo Correo ──
              _InputField(hint: 'Correo electrónico', controller: _emailController),
              const SizedBox(height: 16),

              // ── Fila: selector país + campo teléfono ──
              _PhoneRow(selected: _selected, onTap: _openCountryPicker, controller: _phoneController),
              const SizedBox(height: 48),

              // ── Botón Enviar código (salva datos y navega) ──
              _SendButton(onPressed: _onSend, isLoading: _saving),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  BACK BUTTON → Navigator.pop
// ─────────────────────────────────────────────
class _BackButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Image.asset('assets/img/back_icon.png', width: 28, height: 28, color: kTextDark),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  AVATAR CON BOTÓN "+"
// ─────────────────────────────────────────────
class _AvatarPicker extends StatelessWidget {
  final File? avatarFile;
  final VoidCallback onPlusTap;

  const _AvatarPicker({required this.avatarFile, required this.onPlusTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140,
      height: 140,
      child: Stack(
        children: [
          Container(
            width: 140,
            height: 140,
            decoration: const BoxDecoration(color: kIconBg, shape: BoxShape.circle),
            child: ClipOval(
              child: avatarFile?.existsSync() == true
                  ? Image.file(avatarFile!, width: 140, height: 140, fit: BoxFit.cover)
                  : const Center(
                      child: Padding(padding: EdgeInsets.all(20), child: ImageAssetIcon()),
                    ),
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: onPlusTap,
              child: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                padding: const EdgeInsets.all(4),
                child: Image.asset('assets/img/plus_icon.png', fit: BoxFit.contain, color: kPrimary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ImageAssetIcon extends StatelessWidget {
  const ImageAssetIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return Image.asset('assets/img/user_01_icon.png', fit: BoxFit.contain, width: 100, height: 100);
  }
}

// ─────────────────────────────────────────────
//  CAMPO DE TEXTO GENÉRICO
// ─────────────────────────────────────────────
class _InputField extends StatelessWidget {
  final String hint;
  final TextEditingController? controller;

  const _InputField({required this.hint, this.controller});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: kTextHint, fontSize: 14),
        filled: true,
        fillColor: kFieldBg,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: kPrimary, width: 1.5),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  FILA TELÉFONO
// ─────────────────────────────────────────────
class _PhoneRow extends StatelessWidget {
  final _Country selected;
  final VoidCallback onTap;

  final TextEditingController? controller;

  const _PhoneRow({required this.selected, required this.onTap, this.controller});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // ── Selector interactivo ──
        GestureDetector(
          onTap: onTap,
          child: Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(color: kFieldBg, borderRadius: BorderRadius.circular(14)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Flag emoji (usa bolivia_icon.png si el país es Bolivia,
                // de lo contrario muestra emoji del país seleccionado)
                selected.code == '+591'
                    ? Image.asset('assets/img/bolivia_icon.png', width: 26, height: 18, fit: BoxFit.cover)
                    : Text(selected.flag, style: const TextStyle(fontSize: 20)),
                const SizedBox(width: 4),
                const Icon(Icons.keyboard_arrow_down, size: 18, color: kTextDark),
                const SizedBox(width: 4),
                Text(
                  selected.code,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: kTextDark),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),

        // ── Campo número ──
        Expanded(
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              filled: true,
              fillColor: kFieldBg,
              contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: kPrimary, width: 1.5),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  BOTTOM SHEET — SELECTOR DE PAÍSES
// ─────────────────────────────────────────────
class _CountryPickerSheet extends StatefulWidget {
  final _Country current;
  final ValueChanged<_Country> onSelect;

  const _CountryPickerSheet({required this.current, required this.onSelect});

  @override
  State<_CountryPickerSheet> createState() => _CountryPickerSheetState();
}

class _CountryPickerSheetState extends State<_CountryPickerSheet> {
  String _query = '';

  List<_Country> get _filtered =>
      _kCountries.where((c) => c.name.toLowerCase().contains(_query.toLowerCase()) || c.code.contains(_query)).toList();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // ── Handle ──
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(color: kFieldBg, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(height: 16),

          // ── Título ──
          const Text(
            'Seleccionar país',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: kTextDark),
          ),
          const SizedBox(height: 14),

          // ── Buscador ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Buscar país...',
                hintStyle: const TextStyle(color: kTextHint, fontSize: 14),
                prefixIcon: const Icon(Icons.search, color: kTextHint),
                filled: true,
                fillColor: kFieldBg,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // ── Lista de países ──
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _filtered.length,
              itemBuilder: (_, i) {
                final country = _filtered[i];
                final isSelected = country.code == widget.current.code;

                return ListTile(
                  onTap: () => widget.onSelect(country),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  tileColor: isSelected ? kPrimary.withOpacity(0.08) : Colors.transparent,
                  leading: Text(country.flag, style: const TextStyle(fontSize: 26)),
                  title: Text(
                    country.name,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                      color: kTextDark,
                    ),
                  ),
                  trailing: Text(
                    country.code,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? kPrimary : kTextHint,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  BOTÓN ENVIAR CÓDIGO  (solo UI)
// ─────────────────────────────────────────────
class _SendButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isLoading;

  const _SendButton({required this.onPressed, this.isLoading = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: kPrimary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              )
            : const Text(
                'Enviar código',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, letterSpacing: 0.2),
              ),
      ),
    );
  }
}
