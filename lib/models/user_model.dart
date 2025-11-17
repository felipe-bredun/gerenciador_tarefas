//Define a "forma" dos nossos dados de usuário. É uma classe simples que representa o usuário que vamos salvar no Firestore (além da autenticação)

// Este é o "molde" (Modelo) para o *documento* do usuário no *Firestore*.
// Ele define quais *dados* sobre o usuário nós queremos salvar
// no banco de dados.
class UserModel {
  // 1. AS PROPRIEDADES (O que *nós* decidimos salvar)
  final String uid; // A "chave de ligação" (Primary Key) com o Firebase Auth
  final String email;
  final String nome;

  // 2. O CONSTRUTOR (Como criar um objeto UserModel no código Dart)
  UserModel({
    required this.uid,
    required this.email,
    required this.nome,
  });

  // 3. O "TRADUTOR" (App -> Banco) - O "Empacotador"
  // Pega o objeto UserModel e o transforma em um `Map` (um "JSON")
  // que o `AuthService` usa para salvar (com `.set()`) no Firestore.
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'nome': nome,
    };
  }

  // 4. O "TRADUTOR" (Banco -> App) - O "Desempacotador"
  // `factory` é um tipo de construtor que "cria" um objeto.
  // Pega o `Map` (JSON) vindo do Firestore e o transforma
  // em um objeto `UserModel` limpo que o app pode usar.
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      // O `?? ''` é uma proteção (null safety):
      // "Tente pegar o `uid`, mas se ele vier nulo, use uma string vazia."
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      nome: map['nome'] ?? '',
    );
  }
}