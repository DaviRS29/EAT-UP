import 'package:flutter/material.dart';
import '../../../../data/websocket/websocket_service.dart';
import '../viewmodels/garcom_viewmodel.dart';
import 'home_screen.dart';


/// Tela inicial onde o garçom informa o IP do servidor e seu nome.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _ipCtrl   = TextEditingController(text: '10.0.2.2'); // IP padrão para localhost no emulador Android
  final _nomeCtrl = TextEditingController();
  final _formKey  = GlobalKey<FormState>();
  bool _conectando = false;

  static const _orange     = Color(0xFFF97316);
  static const _orangeDark = Color(0xFFEA580C);

  @override
  void dispose() {
    _ipCtrl.dispose();
    _nomeCtrl.dispose();
    super.dispose();
  }

  Future<void> _conectar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _conectando = true);

    final ws = WebSocketService(
      host:        _ipCtrl.text.trim(),
      port:        8765,
      nomeGarcom:  _nomeCtrl.text.trim(),
    );
    final vm = GarcomViewModel(ws);
    await ws.conectar();

    if (!mounted) return;
    setState(() => _conectando = false);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => HomeScreen(viewModel: vm)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAF9),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Logo
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: _orange,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'EU',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 24,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'EatUP Garçom',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Conecte-se ao sistema do restaurante',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Campo: IP do servidor
                  TextFormField(
                    controller: _ipCtrl,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(
                      labelText: 'IP do servidor (PC do caixa)',
                      hintText: '10.0.2.2',
                      prefixIcon: Icon(Icons.router_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Informe o IP' : null,
                  ),
                  const SizedBox(height: 16),

                  // Campo: nome do garçom
                  TextFormField(
                    controller: _nomeCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Seu nome',
                      hintText: 'Ex: Ana Paula',
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Informe seu nome' : null,
                  ),
                  const SizedBox(height: 28),

                  // Botão conectar
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: _orange,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _conectando ? null : _conectar,
                      child: _conectando
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Entrar',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Certifique-se de estar na mesma rede Wi-Fi\nque o computador do caixa.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
