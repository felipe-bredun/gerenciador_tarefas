import 'package:flutter/material.dart';
import 'package:provider/provider.dart';      // Importa o Provider para "ouvir" os controllers
import '../controllers/auth_controller.dart'; // Importa o "gerente" de autenticação
import 'register_view.dart';                   // Importa a tela de registro para navegação

// A LoginView é um StatefulWidget.
// Isso significa que ela pode "guardar" coisas que mudam com o tempo.
// No nosso caso, ela guarda o que o usuário digita nos campos de texto.
class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  // 1. ESTADO LOCAL DA UI (Coisas que a *esta* tela precisa saber)

  // Controladores de texto: são como "alças" para os campos de E-mail e Senha.
  // Usamos eles para LER o que o usuário digitou.
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // A "chave" do nosso formulário.
  // Ela é usada para validar todos os campos de uma só vez.
  final _formKey = GlobalKey<FormState>();

  // 2. MÉTODO DE AJUDA
  // Uma pequena função para mostrar uma "barrinha" de erro (SnackBar)
  // Isso evita repetir esse código várias vezes.
  void _showErrorSnackbar(String message) {
    // Se o `context` ainda for válido (a tela ainda existir)...
    if (!mounted) return;
    
    // Pega o "gerente" de SnackBars da tela
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message), // O texto do erro
        backgroundColor: Theme.of(context).colorScheme.error, // Cor vermelha
      ),
    );
  }

  // O `build` é o método que "desenha" a tela.
  @override
  Widget build(BuildContext context) {
    // Scaffold é o "esqueleto" da página (barra de app, corpo, etc.)
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB), // Um fundo cinza-claro
      body: Center( // Centraliza o conteúdo na tela
        child: SingleChildScrollView( // Permite "rolar" a tela se o teclado aparecer
          child: ConstrainedBox( // Define um limite de largura
            constraints: const BoxConstraints(maxWidth: 420), // Máximo de 420 pixels (bom para web)
            child: Card( // O "cartão" flutuante onde o formulário fica
              elevation: 8, // A sombra do cartão
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20), // Bordas arredondadas
              ),
              child: Padding( // Um espaçamento interno (para o conteúdo não colar nas bordas)
                padding: const EdgeInsets.all(28.0),
                child: Form( // O widget de Formulário que "agrupa" os campos
                  key: _formKey, // Conecta o formulário com a nossa "chave"
                  
                  // --- A MÁGICA DO PROVIDER ACONTECE AQUI ---
                  // O `Consumer` "escuta" o AuthController.
                  // Sempre que o controller "mudar" (chamar `notifyListeners`),
                  // essa parte da tela é redesenhada automaticamente.
                  child: Consumer<AuthController>(
                    builder: (context, controller, child) {
                      // `context` é o contexto de build
                      // `controller` é a *instância* do AuthController que o Provider nos deu
                      // `child` é para otimizações (não usamos aqui)

                      // 1. Verificador de Erro
                      // Se o controller tiver uma mensagem de erro...
                      if (controller.errorMessage != null) {
                        // ...nós agendamos para mostrar o Snackbar
                        // `addPostFrameCallback` é um truque para garantir
                        // que a tela termine de "desenhar" ANTES de
                        // tentar mostrar o Snackbar, evitando erros.
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          _showErrorSnackbar(controller.errorMessage!);
                          // Observação: o método `clearError()` não existe em AuthController.
                          // Se quiser evitar múltiplos SnackBars, implemente um método
                          // (por exemplo `clearError()` ou `clearErrorMessage()`) dentro de
                          // AuthController e chame-o aqui.
                        });
                      }

                      // 2. Construir a UI
                      // Uma coluna para empilhar os widgets verticalmente
                      return Column(
                        mainAxisSize: MainAxisSize.min, // A coluna encolhe para o tamanho do conteúdo
                        crossAxisAlignment: CrossAxisAlignment.stretch, // Estica os filhos na largura total
                        children: [
                          // Título
                          Text(
                            'Bem-vindo',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 8), // Espaço vertical
                          // Subtítulo
                          Text(
                            'Faça login para continuar',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                          const SizedBox(height: 32),

                          // Campo de E-mail
                          TextFormField(
                            controller: _emailController, // Conecta com o controlador
                            decoration: InputDecoration(
                              labelText: 'E-mail',
                              filled: true,
                              fillColor: Colors.grey.shade100, // Cor de fundo
                              prefixIcon: const Icon(Icons.email_outlined),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none, // Sem borda
                              ),
                            ),
                            keyboardType: TextInputType.emailAddress, // Teclado de e-mail
                            validator: (value) => value == null || !value.contains('@')
                                ? 'E-mail inválido' // Mensagem de erro se a validação falhar
                                : null, // `null` significa que está válido
                          ),
                          const SizedBox(height: 16),

                          // Campo de Senha
                          TextFormField(
                            controller: _passwordController, // Conecta com o controlador
                            obscureText: true, // Esconde o texto (para senhas)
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
                                ? 'Senha muito curta' // Validação de senha
                                : null,
                          ),
                          const SizedBox(height: 28),

                          // --- BOTÃO DE LOGIN (Reativo) ---
                          // Aqui a tela reage ao estado do controller:
                          // SE o controller estiver "carregando"...
                          controller.isLoading
                              ? const Center(child: CircularProgressIndicator()) // Mostra um spinner
                              // SENÃO (se não estiver carregando)...
                              : ElevatedButton( // Mostra o botão de "Entrar"
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  onPressed: () {
                                    // 1. Valida o formulário usando a "chave"
                                    if (_formKey.currentState?.validate() ?? false) {
                                      // 2. Se for válido, chama o CONTROLLER
                                      // A View NÃO SABE *COMO* o login é feito,
                                      // ela só avisa o "gerente" (controller)
                                      // e passa os dados (email e senha).
                                      controller.signInWithEmail(
                                        _emailController.text,
                                        _passwordController.text,
                                      );
                                    }
                                  },
                                  child: const Text('Entrar'),
                                ),

                          const SizedBox(height: 16),

                          // Botão de "Entrar com Google"
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              side: BorderSide(color: Colors.grey.shade400), // Borda cinza
                            ),
                            icon: const Icon(Icons.login), // Ícone
                            label: const Text('Entrar com Google'),
                            onPressed: controller.isLoading
                                ? null // Desabilita o botão se estiver carregando
                                : () => controller.signInWithGoogle(), // Chama o controller
                          ),

                          const SizedBox(height: 20),
                          
                          // Botão de texto para navegar para a tela de Registro
                          TextButton(
                            onPressed: () {
                              // Navegação simples para a RegisterView
                              Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => const RegisterView()),
                              );
                            },
                            child: const Text('Não tem uma conta? Registre-se'),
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