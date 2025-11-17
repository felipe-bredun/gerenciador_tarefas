import 'package:flutter/material.dart';
import 'package:provider/provider.dart';      // Importa o Provider para "ouvir" o controller
import '../controllers/auth_controller.dart'; // Importa o MESMO "gerente" de autenticação

// Assim como a LoginView, é um StatefulWidget.
// Precisa ser "stateful" para guardar o que o usuário digita
// (nome, email, senha) ANTES de enviar para o controller.
class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  // 1. ESTADO LOCAL DA UI
  // A única diferença da tela de Login é este controlador de "nome".
  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>(); // A "chave" para validar o formulário

  // 2. MÉTODO DE AJUDA
  // Exatamente o mesmo método da LoginView.
  // Usado para mostrar uma barrinha de erro.
  void _showErrorSnackbar(String message) {
    if (!mounted) return; // Garante que a tela ainda existe
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // A estrutura da tela (Scaffold, Center, Card) é
    // idêntica à de Login, mantendo a consistência visual.
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      body: Center(
        child: SingleChildScrollView( // Permite rolar quando o teclado sobe
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(28.0),
                child: Form(
                  key: _formKey, // Conecta a chave ao formulário
                  
                  // Novamente, usamos o Consumer para "escutar" o AuthController.
                  // É o mesmo AuthController da tela de Login,
                  // o que é perfeito para gerenciar o estado de `isLoading`.
                  child: Consumer<AuthController>(
                    builder: (context, controller, child) {
                      
                      // 1. Verificador de Erro (igual ao LoginView)
                      if (controller.errorMessage != null) {
                        // `addPostFrameCallback` agenda a função para
                        // rodar *depois* que a tela for desenhada,
                        // evitando conflitos de build.
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          _showErrorSnackbar(controller.errorMessage!);
                          // Seria bom adicionar um `controller.clearError()` aqui
                          // para a mensagem não persistir.
                        });
                      }

                      // 2. Construir a UI
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min, // Encolhe para o conteúdo
                        children: [
                          Text(
                            'Criar Conta',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Preencha as informações para continuar',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                          const SizedBox(height: 32),

                          // --- CAMPO NOME ---
                          // A única adição em relação ao LoginView
                          TextFormField(
                            controller: _nomeController,
                            decoration: InputDecoration(
                              labelText: 'Nome completo',
                              filled: true,
                              fillColor: Colors.grey.shade100,
                              prefixIcon: const Icon(Icons.person_outline),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            validator: (value) =>
                                value == null || value.isEmpty
                                    ? 'Nome obrigatório' // Validação simples
                                    : null,
                          ),
                          const SizedBox(height: 16),

                          // --- CAMPO EMAIL ---
                          TextFormField(
                            controller: _emailController,
                            decoration: InputDecoration(
                              labelText: 'E-mail',
                              filled: true,
                              fillColor: Colors.grey.shade100,
                              prefixIcon: const Icon(Icons.email_outlined),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) =>
                                value == null || !value.contains('@')
                                    ? 'E-mail inválido'
                                    : null,
                          ),
                          const SizedBox(height: 16),

                          // --- CAMPO SENHA ---
                          TextFormField(
                            controller: _passwordController,
                            obscureText: true,
                            decoration: InputDecoration(
                              labelText: 'Senha',
                              filled: true,
                              fillColor: Colors.grey.shade100,
                              prefixIcon: const Icon(Icons.lock_outline),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            validator: (value) => value == null || value.length < 6
                                ? 'A senha deve ter pelo menos 6 caracteres'
                                : null,
                          ),
                          const SizedBox(height: 28),

                          // --- BOTÃO REGISTRAR (Reativo) ---
                          // A UI reage ao estado `isLoading` do controller.
                          controller.isLoading
                              ? const Center(child: CircularProgressIndicator()) // Mostra spinner
                              : SizedBox( // Botão
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(vertical: 14),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                    onPressed: () {
                                      // 1. Valida o formulário
                                      if (_formKey.currentState?.validate() ?? false) {
                                        // 2. Se for válido, chama o CONTROLLER
                                        // A View "avisa" o gerente e entrega
                                        // os dados (nome, email, senha).
                                        // Ela NÃO SABE como o registro é feito.
                                        controller.registerWithEmail(
                                          _emailController.text,
                                          _passwordController.text,
                                          _nomeController.text,
                                        );
                                      }
                                    },
                                    child: const Text('Registrar'),
                                  ),
                                ),

                          const SizedBox(height: 20),

                          // Botão de voltar
                          TextButton(
                            onPressed: () {
                              // O `Navigator.pop()` simplesmente "fecha"
                              // esta tela, revelando a tela anterior (LoginView).
                              Navigator.of(context).pop();
                            },
                            child: const Text('Já tem uma conta? Faça login'),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}