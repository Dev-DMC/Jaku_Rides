import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const Color kPrimary = Color(0xFF1DB89A);
const Color kFieldBg = Color(0xFFEEEEEE);
const Color kTextDark = Color(0xFF1A1A2E);
const Color kTextHint = Color(0xFF9E9E9E);

class CodePage extends StatefulWidget {
  final String phone;

  const CodePage({super.key, required this.phone});

  @override
  State<CodePage> createState() => _CodePageState();
}

class _CodePageState extends State<CodePage> {
  late List<TextEditingController> _controllers;
  late List<FocusNode> _focusNodes;
  late Timer _timer;
  int _secondsRemaining = 60;
  bool _isTimeUp = false;
  bool _isVerified = false;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(4, (_) => TextEditingController());
    _focusNodes = List.generate(4, (_) => FocusNode());
    _startTimer();
  }

  @override
  void dispose() {
    _timer.cancel();
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_secondsRemaining > 0) {
          _secondsRemaining--;
        } else {
          _isTimeUp = true;
          timer.cancel();
        }
      });
    });
  }

  void _onCodeDigitChanged(int index, String value) {
    if (value.length > 1) {
      _controllers[index].text = value[0];
      return;
    }

    if (value.isNotEmpty && index < 3) {
      FocusScope.of(context).requestFocus(_focusNodes[index + 1]);
    } else if (value.isEmpty && index > 0) {
      FocusScope.of(context).requestFocus(_focusNodes[index - 1]);
    }
  }

  String _getCodeValue() {
    return _controllers.map((c) => c.text).join();
  }

  void _onSendCode() {
    final code = _getCodeValue();
    if (code.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Por favor ingresa los 4 dígitos')));
      return;
    }

    // Detener el timer
    _timer.cancel();

    // Limpiar los campos
    for (var controller in _controllers) {
      controller.clear();
    }

    // Marcar como verificado
    setState(() {
      _isVerified = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final minutes = _secondsRemaining ~/ 60;
    final seconds = _secondsRemaining % 60;
    final timeStr = '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';

    return Scaffold(
      appBar: AppBar(
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.arrow_back, color: Colors.black),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              Text(
                _isVerified ? 'Código Verificado' : 'Ingresa el código',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: _isVerified ? kPrimary : kTextDark),
              ),
              const SizedBox(height: 20),
              Text(
                _isVerified
                    ? '✓ Tu identidad ha sido confirmada'
                    : 'Enviamos el código por Whatsapp al: ${widget.phone}',
                style: const TextStyle(color: kTextHint),
              ),
              const SizedBox(height: 24),
              if (!_isVerified)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    4,
                    (index) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: TextField(
                          controller: _controllers[index],
                          focusNode: _focusNodes[index],
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          maxLength: 1,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          onChanged: (value) => _onCodeDigitChanged(index, value),
                          decoration: InputDecoration(
                            counterText: '',
                            filled: true,
                            fillColor: kFieldBg,
                            contentPadding: EdgeInsets.zero,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: kPrimary, width: 1.5),
                            ),
                          ),
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: kTextDark),
                        ),
                      ),
                    ),
                  ),
                ),
              if (_isVerified)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Icon(Icons.check_circle, color: kPrimary, size: 80),
                ),
              const SizedBox(height: 32),
              if (!_isVerified)
                Text(
                  'Tiempo restante: $timeStr',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _isTimeUp ? Colors.red : kTextHint,
                  ),
                ),
              if (_isVerified) const SizedBox(height: 32),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _isTimeUp ? null : _onSendCode,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    disabledBackgroundColor: Colors.grey,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text(
                    'Ingresar',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, letterSpacing: 0.2),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
