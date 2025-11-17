import 'package:cloud_firestore/cloud_firestore.dart'; // Importa o Firestore (o banco de dados)
import '../models/task_model.dart';                   // Importa o "molde" (Model) da tarefa

// A "Caixa de Ferramentas" das Tarefas.
// Esta classe é a ÚNICA que sabe como *falar* com o Firestore
// sobre tarefas. Ela não toma decisões, apenas executa ordens
// (do Controller) para fazer o trabalho pesado (CRUD).
class TaskService {
  // A nossa "conexão" direta com o banco de dados Firestore.
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Este é um método "ajudante" (privado) que nos dá a "prateleira"
  // correta de tarefas no banco de dados.
  // Isso é crucial para a segurança e organização: cada usuário
  // SÓ pode ver e mexer nas *suas* próprias tarefas.
  
  CollectionReference<TaskModel> _getTaskCollection(String userId) {
    return _firestore
        .collection('users') // 1. Entra na coleção "mãe" de usuários
        .doc(userId) // 2. Acessa o documento *daquele* usuário específico
        .collection('tasks') // 3. Pega a sub-coleção "tasks" *dentro* dele
        
        // --- A MÁGICA do .withConverter ---
        // Isso "ensina" o Firestore a usar nosso molde TaskModel.
        .withConverter<TaskModel>(
          
          // QUANDO SALVAR (TaskModel -> Map):
          // O Firestore usa esta função para transformar nosso objeto TaskModel
          // em um formato Map (JSON) que ele entende.
          toFirestore: (task, _) => task.toMap(),
          
          // QUANDO LER (Map -> TaskModel):
          // O Firestore usa esta função para transformar o Map (JSON)
          // que ele leu do banco em um objeto TaskModel limpinho.
          fromFirestore: (snapshot, _) => TaskModel.fromMap(snapshot.data()!),
        );
  }

  // 1. CREATE (Criar) - O "C" do CRUD
  // Esta função recebe os dados "crus" (userId, titulo, descricao)
  // e os transforma em uma tarefa salva no banco.
  Future<void> addTask(String userId, String titulo, String descricao) async {
    try {
      // 1. Pede ao Firestore para "reservar um espaço" (criar um ID único)
      final docRef = _getTaskCollection(userId).doc();
      
      // 2. Cria o nosso objeto TaskModel (o "molde")
      final newTask = TaskModel(
        id: docRef.id, // Usa o ID que o Firestore nos deu
        titulo: titulo,
        descricao: descricao,
        status: false, // Toda nova tarefa começa como "não feita" (false)
        dataCriacao: DateTime.now(), // Salva a data de agora
        userId: userId, // Guarda quem é o "dono"
      );

      // 3. Salva (set) o objeto completo no banco, no espaço reservado.
      await docRef.set(newTask);
      
    } catch (e) {
      // Se algo der errado (ex: sem permissão, sem internet),
      // nós "avisamos o gerente" (o Controller) que deu problema.
      print("Erro ao adicionar tarefa: $e");
      rethrow; // "Joga" o erro para cima (para o Controller tratar)
    }
  }

  // 2. READ (Ler) - O "R" do CRUD (em Tempo Real!)
  // Esta é a função mais legal! Ela não retorna os dados *uma vez*.
  // Ela retorna um "portal" (Stream) que fica "vigiando" o banco.
  // A View (TaskView) vai "escutar" esse portal.
  Stream<List<TaskModel>> getTasks(String userId) {
    // 1. Pega a "prateleira" certa de tarefas
    final collection = _getTaskCollection(userId);
    
    // 2. "Escuta" (snapshots) essa prateleira, ordenando
    //    pela data de criação (as mais novas primeiro).
    return collection
        .orderBy('dataCriacao', descending: true)
        .snapshots() // "snapshots" é a palavra-chave para "tempo real"
        .map((querySnapshot) {
          // 3. Quando os dados chegam (como uma lista de "documentos"),
          //    nós os convertemos em uma `List<TaskModel>`.
          //    (O `.data()` aqui usa magicamente o `fromFirestore`
          //     que definimos no `.withConverter`!)
          return querySnapshot.docs.map((doc) => doc.data()).toList();
    });
  }

  // 3. UPDATE (Atualizar) - O "U" do CRUD
  // Usamos isso para marcar a tarefa como "feita" ou "não feita".
  Future<void> updateTaskStatus(String userId, String taskId, bool newStatus) async {
    try {
      // Acessa a prateleira -> Acessa o documento (tarefa) -> Atualiza (update)
      // Usamos `update` (em vez de `set`) porque só queremos
      // mudar *um campo* ('status'), sem mexer no resto.
      await _getTaskCollection(userId).doc(taskId).update({
        'status': newStatus,
      });
    } catch (e) {
      print("Erro ao atualizar tarefa: $e");
      rethrow; // Avisa o Controller que deu erro
    }
  }

  // 4. DELETE (Deletar) - O "D" do CRUD
  Future<void> deleteTask(String userId, String taskId) async {
    try {
      // Acessa a prateleira -> Acessa o documento (tarefa) -> Deleta.
      await _getTaskCollection(userId).doc(taskId).delete();
    } catch (e) {
      print("Erro ao deletar tarefa: $e");
      rethrow; // Avisa o Controller que deu erro
    }
  }
}