//Este é o "cérebro" que a View vai usar. Ele usa o AuthService para fazer o trabalho, mas ele gerencia o estado da UI (como "está carregando?" ou "deu erro?"). Estamos usando ChangeNotifier (do pacote Provider) para que a View possa "ouvir" as mudanças dele.

import 'package:flutter/material.dart'; // Precisamos do `ChangeNotifier`
import '../services/auth_service.dart'; // Importa a "caixa de ferramentas"

// `ChangeNotifier` é a classe do Provider que dá ao nosso Controller
// um "megafone" (o método `notifyListeners()`).
// A View (com `Consumer`) fica "ouvindo" esse megafone.
class AuthController extends ChangeNotifier {
  // O "Gerente" (Controller) guarda uma referência
  // para sua "caixa de ferramentas" (Service).
  final AuthService _authService;

  // Construtor: Isso é "Injeção de Dependência".
  // Quem cria o Controller (no `main.dart`) *deve*
  // "injetar" (entregar) o AuthService para ele.
  AuthController(this._authService);

  // Estados que a View vai ouvir
  bool _isLoading = false; // A View precisa saber se estamos "carregando"
  String? _errorMessage; // A View precisa saber se "deu erro"

  // "Getters" públicos:
  // A View (com `Consumer`) usa eles para *ler* os estados.
  // Ex: `if (controller.isLoading) { ... }`
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Função "wrapper" (embrulho) que a View irá chamar
  // Esta é uma função privada *genial* para "Não Repetir Código" (DRY).
  // Ela "embrulha" o trabalho pesado (login, registro) e
  // cuida de *todo* o gerenciamento de estado (loading e erro).
  Future<bool> _runAuthMethod(Future<void> Function() method) async {
    bool success = false;
    _setLoading(true); // 1. Avisa a View: "Estou carregando!" (Mostra Spinner)
    _clearError();     // 2. Limpa erros antigos

    try {
      // 3. Tenta executar o método *real* que foi passado
      //    (ex: `_authService.signInWithEmail(...)`)
      await method();
      success = true; // 4. Se chegou aqui, deu certo!
    } catch (e) {
      // 5. Se deu erro... pega o erro e avisa a View
      _setError(e.toString());
    } finally {
      // 6. "Finalmente" (não importa se deu certo ou errado)...
      _setLoading(false); // ...Avisa a View: "Parei de carregar!"
    }
    
    return success; // Retorna se a operação foi um sucesso
  }

  // ----- MÉTODOS PÚBLICOS PARA A VIEW -----
  // A View (ex: `LoginView`) vai chamar *estes* métodos.

  Future<bool> signInWithEmail(String email, String password) async {
    // Veja como é limpo: só chamamos o "embrulho" e passamos
    // a *função* que ele deve tentar executar.
    return _runAuthMethod(() async {
      await _authService.signInWithEmail(email, password);
    });
  }

  Future<bool> registerWithEmail(String email, String password, String nome) async {
    // O `RegisterView` chama este. Mesma lógica.
    return _runAuthMethod(() async {
      await _authService.registerWithEmail(email, password, nome);
    });
  }

  Future<bool> signInWithGoogle() async {
    // O `LoginView` chama este. Mesma lógica.
    return _runAuthMethod(() async {
      await _authService.signInWithGoogle();
    });
  }

  Future<void> signOut() async {
    // O Logout é mais simples, não precisamos de
    // loading ou gerenciamento de erro.
    await _authService.signOut();
    // Quando o service deslogar, o `authStateChanges` (no Service)
    // vai disparar `null`, e o `AuthWrapper` (na View) vai
    // ouvir isso e trocar a tela sozinho.
  }

  // ----- MÉTODOS PRIVADOS DE ESTADO -----
  // São os métodos que usam o "megafone"

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners(); // <-- O "MEGAPHONE"!
                       // "Avisa" todos os `Consumer` (Views) que
                       // o `isLoading` mudou e que elas precisam
                       // se redesenhar (para mostrar/esconder o spinner).
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners(); // <-- O "MEGAPHONE"!
                       // Avisa as Views que o `errorMessage` mudou
                       // (para mostrar o Snackbar).
  }

  void _clearError() {
    _errorMessage = null;
    // Não precisa notificar aqui, pois `_setLoading(true)`
    // será chamado logo em seguida e já fará a notificação.
  }
}