// ignore: file_names
import 'package:flutter/material.dart';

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
              const _AvatarPicker(),
              const SizedBox(height: 32),

              // ── Campo Nombre ──
              const _InputField(hint: 'Nombre'),
              const SizedBox(height: 12),

              // ── Campo Correo ──
              const _InputField(hint: 'Correo electrónico'),
              const SizedBox(height: 12),

              // ── Fila: selector país + campo teléfono ──
              _PhoneRow(selected: _selected, onTap: _openCountryPicker),
              const SizedBox(height: 40),

              // ── Botón Enviar código (solo UI) ──
              const _SendButton(),
              const SizedBox(height: 24),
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
  const _AvatarPicker();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 100,
      height: 100,
      child: Stack(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: const BoxDecoration(color: kIconBg, shape: BoxShape.circle),
            padding: const EdgeInsets.all(14),
            child: Image.asset('assets/img/user_01_icon.png', fit: BoxFit.contain, color: kPrimary),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 28,
              height: 28,
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              padding: const EdgeInsets.all(2),
              child: Image.asset('assets/img/plus_icon.png', fit: BoxFit.contain, color: kPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  CAMPO DE TEXTO GENÉRICO
// ─────────────────────────────────────────────
class _InputField extends StatelessWidget {
  final String hint;
  const _InputField({required this.hint});

  @override
  Widget build(BuildContext context) {
    return TextField(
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

  const _PhoneRow({required this.selected, required this.onTap});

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
  const _SendButton();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: () {},
        style: ElevatedButton.styleFrom(
          backgroundColor: kPrimary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: const Text(
          'Enviar código',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, letterSpacing: 0.2),
        ),
      ),
    );
  }
}
