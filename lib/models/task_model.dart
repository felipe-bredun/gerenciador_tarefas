import 'package:cloud_firestore/cloud_firestore.dart'; // Importamos para usar o `Timestamp`

// Esta é a classe "molde" (o Modelo).
// Ela define a *estrutura* de dados de uma Tarefa.
// É um "Plain Old Dart Object" (PODO) - um objeto Dart simples.
// Ele não *faz* nada, ele apenas *é* (representa) alguma coisa.
class TaskModel {
  // 1. AS PROPRIEDADES (Os "campos" do molde)
  final String id;
  final String titulo;
  final String descricao;
  final bool status; // feito (true) ou não feito (false)
  final DateTime dataCriacao; // A data que o app entende (Dart)
  final String userId; // O "link" para saber quem é o dono

  // 2. O CONSTRUTOR (Como criar um "molde" no código Dart)
  TaskModel({
    required this.id,
    required this.titulo,
    required this.descricao,
    required this.status,
    required this.dataCriacao,
    required this.userId,
  });

  // 3. O "TRADUTOR" (Banco -> App)
  // O `TaskService` (com o `fromFirestore`) usa isso.
  // Ele pega os dados "crus" do Firestore (que vêm como um `Map`)
  // e os transforma em um objeto `TaskModel` limpo e organizado.
  factory TaskModel.fromMap(Map<String, dynamic> data) {
    return TaskModel(
      id: data['id'] ?? '',
      titulo: data['titulo'] ?? '',
      descricao: data['descricao'] ?? '',
      status: data['status'] ?? false,
      
      // PONTO IMPORTANTE: Conversão de tipo!
      // O Firestore guarda datas como `Timestamp`.
      // O Dart (nosso app) usa `DateTime`.
      // Este "molde" faz a tradução.
      dataCriacao: (data['dataCriacao'] as Timestamp).toDate(),
      
      userId: data['userId'] ?? '',
    );
  }

  // 4. O "TRADUTOR" (App -> Banco)
  // O `TaskService` (com o `toFirestore`) usa isso.
  // Ele pega o objeto `TaskModel` que o app está usando
  // e o transforma em um `Map` (um "JSON") que o
  // Firestore entende e sabe como salvar.
  // 
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'descricao': descricao,
      'status': status,
      
      // PONTO IMPORTANTE: A conversão *inversa*.
      // Transforma o `DateTime` do Dart em `Timestamp` do Firestore.
      'dataCriacao': Timestamp.fromDate(dataCriacao), 
      
      'userId': userId,
    };
  }

  // 5. MÉTODO DE AJUDA (copyWith)
  // É uma boa prática (embora não tenhamos usado muito).
  // Ele cria uma *cópia* da tarefa, permitindo
  // trocar *apenas* alguns campos.
  // Ex: `task.copyWith(status: true)` cria uma nova
  // tarefa idêntica, mas com o status trocado.
  TaskModel copyWith({
    String? id,
    String? titulo,
    String? descricao,
    bool? status,
    DateTime? dataCriacao,
    String? userId,
  }) {
    return TaskModel(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      descricao: descricao ?? this.descricao,
      status: status ?? this.status,
      dataCriacao: dataCriacao ?? this.dataCriacao,
      userId: userId ?? this.userId,
    );
  }
}