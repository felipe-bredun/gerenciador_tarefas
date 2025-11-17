import 'package:firebase_auth/firebase_auth.dart'; // Para pegar o objeto `User`
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';            // Para "assistir" e "ler" os controllers/services

import '../controllers/auth_controller.dart';       // O "gerente" de autenticação (para Sair)
import '../controllers/task_controller.dart';     // O "gerente" de tarefas (para Add/Update/Delete)
import '../models/task_model.dart';               // O "molde" de como é uma Tarefa
import '../services/task_service.dart';           // A "caixa de ferramentas" (para Ler o stream)

// A TaskView é um StatelessWidget.
// Por quê? Porque ela não "guarda" nenhum estado. Ela é "burra".
// O "estado" dela (a lista de tarefas) vem de fora, de um StreamBuilder.
// O "estado" de login vem de fora, do context.watch<User?>.
class TaskView extends StatelessWidget {
  const TaskView({super.key});

  @override
  Widget build(BuildContext context) {
    // --- CONEXÃO COM O PROVIDER (NÍVEL DE AUTH) ---

    // 1. `context.watch<User?>()`
    // Estamos "assistindo" (watch) ao StreamProvider<User?> do main.dart.
    // Se o usuário deslogar, o `user` vira `null` e esta tela
    // será automaticamente "descartada" pelo AuthWrapper.
    final user = context.watch<User?>();

    // 2. `context.read<AuthController>()`
    // Estamos "lendo" (read) o gerente de autenticação.
    // "Read" é para quando você só quer chamar uma função (como `signOut`),
    // não precisa "assistir" a mudanças nele.
    final authController = context.read<AuthController>();

    // Verificação de segurança: Se, por algum motivo, esta tela for
    // construída sem um usuário, mostramos um spinner.
    // (O AuthWrapper deve impedir que isso aconteça, mas é uma boa prática).
    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Se temos um usuário, construímos a tela principal.
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        elevation: 4,
        backgroundColor: Colors.white,
        shadowColor: Colors.black.withOpacity(0.1),
        centerTitle: true,
        title: const Text(
          'Minhas Tarefas',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [
          // Botão de Sair
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sair',
            // A View "avisa" o Controller que o usuário quer sair.
            onPressed: () => authController.signOut(),
          )
        ],
      ),

      // O corpo é a lista de tarefas, que delegamos a outro método
      // para manter o código limpo. Passamos o ID do usuário para ele.
      body: _buildTaskList(context, user.uid),

      // Botão flutuante para adicionar nova tarefa
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add),
        // Chama a função que mostra o "pop-up" (Dialog)
        onPressed: () => _showAddTaskDialog(context, user.uid),
      ),
    );
  }

  // MÉTODO PRIVADO PARA CONSTRUIR A LISTA DE TAREFAS
  // Este é o "coração" reativo da tela.
  Widget _buildTaskList(BuildContext context, String userId) {
    // Usamos um StreamBuilder. Ele "escuta" um fluxo (stream) de dados.
    // Qualquer mudança no banco de dados (tarefa nova, editada, removida)
    // fará com que este widget seja redesenhado *automaticamente*.
    return StreamBuilder<List<TaskModel>>(
      // 1. O FLUXO (Stream):
      // Pedimos à "caixa de ferramentas" (TaskService) o fluxo
      // de tarefas daquele usuário específico.
      // Nota: Pegamos o stream *direto* do Service. É uma abordagem
      // híbrida. Usamos o *Service* para ler e o *Controller* para escrever.
      stream: context.read<TaskService>().getTasks(userId),

      // 2. O CONSTRUTOR (Builder):
      // Esta função é chamada toda vez que o stream emite novos dados.
      builder: (context, snapshot) {
        // `snapshot` contém o estado atual do stream.

        // Estado 1: "Esperando"
        // Mostra um spinner enquanto busca os dados pela primeira vez.
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        // Estado 2: "Erro"
        // Mostra uma mensagem se algo der errado (ex: sem permissão).
        if (snapshot.hasError) {
          return Center(child: Text('Erro: ${snapshot.error}'));
        }

        // Estado 3: "Vazio"
        // Se `snapshot.hasData` for falso, ou se a lista (`.data!`) for vazia.
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Text(
              'Nenhuma tarefa encontrada.\nClique no "+" para adicionar uma.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.black54),
            ),
          );
        }

        // Estado 4: "Sucesso" (Temos dados!)
        // Pegamos a lista de tarefas de dentro do `snapshot`.
        final tasks = snapshot.data!;

        // Usamos um ListView.builder para criar a lista com performance.
        // Ele só constrói os widgets que estão visíveis na tela.
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: tasks.length,
          itemBuilder: (context, index) =>
              // Cada item da lista é um "card" de tarefa
              _buildTaskTile(context, tasks[index]),
        );
      },
    );
  }

  // MÉTODO PRIVADO PARA CONSTRUIR UM "CARD" DE TAREFA
  Widget _buildTaskTile(BuildContext context, TaskModel task) {
    // Pegamos o "gerente" de tarefas. Vamos precisar dele para as *ações*
    // (marcar como feita ou excluir).
    final taskController = context.read<TaskController>();

    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: ListTile(
          // Checkbox (Marcar como feita)
          leading: Checkbox(
            value: task.status, // O valor (true/false) vem do modelo
            onChanged: (v) {
              if (v != null) {
                // A View "avisa" o Controller para mudar o status.
                // O StreamBuilder vai "ver" a mudança no banco e
                // redesenhar o tile (com o texto riscado, etc.).
                taskController.updateTaskStatus(task.userId, task.id, v);
              }
            },
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),

          // Título da Tarefa
          title: Text(
            task.titulo,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              // Lógica de UI: Se `task.status` for true, risca o texto.
              decoration:
                  task.status ? TextDecoration.lineThrough : TextDecoration.none,
              color: task.status ? Colors.grey : Colors.black,
            ),
          ),

          // Descrição da Tarefa
          subtitle: Text(
            task.descricao,
            style: TextStyle(
              color: Colors.grey.shade700,
            ),
          ),

          // Botão de Excluir
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline),
            color: Colors.red.shade400,
            onPressed: () {
              // Mostra um diálogo de confirmação (boa prática!)
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  title: const Text('Confirmar Exclusão'),
                  content:
                      Text('Deseja excluir a tarefa "${task.titulo}"?'),
                  actions: [
                    TextButton(
                      child: const Text('Cancelar'),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                    TextButton(
                      child: const Text('Excluir'),
                      onPressed: () {
                        // A View "avisa" o Controller para excluir.
                        taskController.deleteTask(task.userId, task.id);
                        Navigator.of(ctx).pop(); // Fecha o diálogo
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  // MÉTODO PRIVADO PARA MOSTRAR O DIÁLOGO DE "NOVA TAREFA"
  void _showAddTaskDialog(BuildContext context, String userId) {
    // Controladores de texto *locais*.
    // Eles só existem enquanto o diálogo está aberto.
    // Isso é bom, não precisamos "poluir" o TaskController com eles.
    final tituloController = TextEditingController();
    final descricaoController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        // Usamos um Consumer *dentro* do diálogo.
        // Isso é uma otimização: se o `taskController.isLoading` mudar,
        // apenas o *diálogo* (os botões) será redesenhado,
        // não a tela inteira de tarefas por trás.
        return Consumer<TaskController>(
          builder: (context, taskController, child) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              title: const Text(
                'Nova Tarefa',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              content: Column( // Campos de texto
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: tituloController,
                    decoration: InputDecoration(
                      labelText: 'Título',
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descricaoController,
                    decoration: InputDecoration(
                      labelText: 'Descrição',
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                // Botão "Cancelar"
                TextButton(
                  child: const Text('Cancelar'),
                  onPressed: () => Navigator.of(dialogContext).pop(),
                ),

                // --- Botão Salvar (Reativo) ---
                // Se o controller está "carregando"...
                if (taskController.isLoading)
                  const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: CircularProgressIndicator(), // ...mostra um spinner
                  )
                else // ...senão
                  ElevatedButton( // ...mosta o botão "Salvar"
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () async {
                      // Validação simples
                      if (tituloController.text.isNotEmpty) {
                        // A View "avisa" o Controller para adicionar a tarefa
                        // e passa os dados (userId, titulo, descricao).
                        // O método do controller é `async` e retorna
                        // um `bool` (se deu certo ou não).
                        bool ok = await taskController.addTask(
                          userId,
                          tituloController.text,
                          descricaoController.text,
                        );
                        // Se deu certo (true) E o diálogo ainda existe,
                        // nós o fechamos.
                        if (ok && dialogContext.mounted) {
                          Navigator.of(dialogContext).pop();
                        }
                      }
                    },
                    child: const Text('Salvar'),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}