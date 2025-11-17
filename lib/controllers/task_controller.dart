import 'package:flutter/material.dart'; // Para usar o `ChangeNotifier`
import '../services/task_service.dart'; // Importa a "caixa de ferramentas" de tarefas

// Novamente, usamos o ChangeNotifier (o "megafone")
// para notificar a View (o `AlertDialog` de nova tarefa)
// sobre mudanças de estado (isLoading).
class TaskController extends ChangeNotifier {
  // O "Gerente" de Tarefas guarda sua "caixa de ferramentas"
  final TaskService _taskService;

  // Construtor com Injeção de Dependência
  TaskController(this._taskService);

  // Estados que a View vai ouvir
  bool _isLoading = false;
  String? _errorMessage;

  // Getters públicos (como a View lê os estados)
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // A *mesma* função "wrapper" (embrulho) que usamos no AuthController.
  // Isso é um excelente exemplo de código "DRY" (Don't Repeat Yourself).
  // Ela gerencia o `isLoading` e o `try/catch` de forma genérica.
  Future<bool> _runTaskMethod(Future<void> Function() method) async {
    bool success = false;
    _setLoading(true); // 1. Avisa (via "megafone"): "Estou ocupado!"
    _clearError();

    try {
      // 2. Tenta fazer o trabalho (ex: `_taskService.addTask(...)`)
      await method();
      success = true; // 3. Deu certo
    } catch (e) {
      // 4. Deu erro
      _setError(e.toString());
    } finally {
      // 5. "Não importa o que, avisa que terminei"
      _setLoading(false);
    }
    return success; // Retorna `true` ou `false` (útil para fechar o Dialog)
  }

  // ----- MÉTODOS PÚBLICOS PARA A VIEW -----
  // A `TaskView` vai chamar estes métodos.

  // 1. CREATE
  // Chamado pelo `AlertDialog` de "Nova Tarefa"
  Future<bool> addTask(String userId, String titulo, String descricao) async {
    return _runTaskMethod(() async {
      await _taskService.addTask(userId, titulo, descricao);
    });
  }

  // 2. UPDATE
  // Chamado pelo `Checkbox` no `ListTile` da tarefa
  Future<bool> updateTaskStatus(String userId, String taskId, bool newStatus) async {
    // Para updates rápidos (como marcar um checkbox), nós *poderíamos*
    // pular o `_runTaskMethod` para não mostrar um spinner global.
    // Mas, como a View (o tile) não está "ouvindo" o `isLoading`,
    // não há problema: o `_runTaskMethod` só vai
    // garantir o `try/catch` para nós, sem spinner visível.
    return _runTaskMethod(() async {
      await _taskService.updateTaskStatus(userId, taskId, newStatus);
    });
  }

  // 3. DELETE
  // Chamado pelo `IconButton` de lixeira no `ListTile`
  Future<bool> deleteTask(String userId, String taskId) async {
    // Mesma lógica do update: a View não está ouvindo,
    // então o `_runTaskMethod` só nos dá o `try/catch` de graça.
    return _runTaskMethod(() async {
      await _taskService.deleteTask(userId, taskId);
    });
  }

  // ----- MÉTODOS PRIVADOS DE ESTADO -----

  // O "megafone" para avisar a View
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners(); // "Avisa" o `Consumer` no `AlertDialog`
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners(); // "Avisa" a View que deu erro
  }

  void _clearError() {
    _errorMessage = null;
    // Não precisa de notifyListeners() aqui,
    // pois `_setLoading` sempre é chamado em seguida.
  }
}