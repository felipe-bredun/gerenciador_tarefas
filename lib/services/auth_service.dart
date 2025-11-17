//O serviço é uma classe pura que lida diretamente com o Firebase. Note que ele não sabe nada sobre a View. Ele apenas executa as tarefas de autenticação e banco de dados.

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart'; // Ferramenta para falar com a API do Google
import 'package:cloud_firestore/cloud_firestore.dart'; // Ferramenta para falar com o Banco de Dados
import '../models/user_model.dart';                   // O "molde" de um usuário no *banco de dados*

// A "Caixa de Ferramentas" da Autenticação.
// É a única classe do app que tem permissão para falar com
// o FirebaseAuth e o GoogleSignIn. Ela executa as ordens
// do AuthController.
class AuthService {
  // A ferramenta principal do Firebase para "Autenticação"
  final FirebaseAuth _auth = FirebaseAuth.instance;
  // A ferramenta principal do Firebase para "Banco de Dados"
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  // A ferramenta específica para o fluxo de login com Google
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // ----- STREAMS -----
  // O "coração" da reatividade do app.
  // É um "portal" (Stream) que o Firebase nos dá. Ele "grita"
  // automaticamente para quem estiver ouvindo (o AuthWrapper)
  // sempre que o status de login muda.
  // (Quando vira `User` -> Logou. Quando vira `null` -> Deslogou)
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ----- MÉTODOS DE AUTENTICAÇÃO -----

  // Login com E-mail e Senha
  Future<User?> signInWithEmail(String email, String password) async {
    try {
      // Pede ao FirebaseAuth para tentar logar o usuário.
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user; // Retorna o usuário logado
    } catch (e) {
      // Se der erro (ex: senha errada, usuário não existe),
      // o `rethrow` "joga" o erro para cima, para o AuthController
      // poder pegá-lo e mostrar na tela (View).
      rethrow;
    }
  }

  // Registro com E-mail, Senha e Nome
  Future<User?> registerWithEmail(String email, String password, String nome) async {
    try {
      // 1. CRIA O USUÁRIO NA "ABA DE AUTENTICAÇÃO"
      // Pede ao FirebaseAuth para *criar* um novo usuário.
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = result.user;

      if (user != null) {
        // 2. ATUALIZA O PERFIL DO "AUTH"
        // Salva o nome "dentro" do objeto de autenticação do Firebase.
        await user.updateDisplayName(nome);

        // 3. CRIA O DOCUMENTO NO "FIRESTORE" (Banco de Dados)
        // Isso é o mais importante! O Auth (passo 1) e o Firestore
        // são serviços *separados*. Aqui nós criamos um "perfil"
        // para o usuário no banco, "linkando" pelo `user.uid`.
        // É aqui que vamos salvar as tarefas dele.
        // 
        UserModel newUser = UserModel(uid: user.uid, email: email, nome: nome);
        await _firestore.collection('users').doc(user.uid).set(newUser.toMap());
      }
      return user;
    } catch (e) {
      rethrow; // Joga o erro (ex: email já existe) para o Controller
    }
  }

  // Login com Google
  Future<User?> signInWithGoogle() async {
    try {
      // 1. ABRE O POPUP DO GOOGLE
      // Pede ao `_googleSignIn` para iniciar o fluxo de login.
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return null; // Usuário fechou o popup (cancelou)
      }

      // 2. PEGA AS CREDENCIAIS DO GOOGLE
      // Pega o "ticket" (token) que o Google deu ao usuário.
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // 3. LOGA NO FIREBASE USANDO AS CREDENCIAIS DO GOOGLE
      // "Troca" o ticket do Google por um ticket "oficial" do Firebase.
      UserCredential result = await _auth.signInWithCredential(credential);
      User? user = result.user;

      if (user != null) {
        // 4. VERIFICA SE JÁ EXISTE NO FIRESTORE
        // (Igual ao registro por email, mas com uma verificação)
        final doc = _firestore.collection('users').doc(user.uid);
        final snapshot = await doc.get();

        // Se o usuário logou com Google e *não existe* no nosso
        // banco de dados (é a primeira vez dele)...
        if (!snapshot.exists) {
          // ...nós criamos o "perfil" dele no Firestore.
          UserModel newUser = UserModel(
            uid: user.uid,
            email: user.email!,
            nome: user.displayName!,
          );
          await doc.set(newUser.toMap());
        }
      }
      return user;
    } catch (e) {
      rethrow; // Joga o erro para o Controller
    }
  }

  // Logout
  Future<void> signOut() async {
    // É importante deslogar dos dois serviços!
    await _googleSignIn.signOut(); // Desloga do Google
    await _auth.signOut();         // Desloga do Firebase
    // Ao chamar o `_auth.signOut()`, o `authStateChanges`
    // vai disparar `null` e o AuthWrapper vai reagir.
  }

  // ----- VERIFICAÇÃO OFFLINE -----
  // Esta função é o que permite o app funcionar "offline".
  // Ela lê o *documento do usuário* do Firestore.
  Future<UserModel?> getUserFromFirestore(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      
      // A MÁGICA:
      // Se o app estiver online, o `.get()` busca na nuvem.
      // Se o app estiver *offline*, graças ao `enablePersistence`
      // que ativamos no `main.dart`, o `.get()` vai
      // automaticamente buscar no *cache local* (no disco)!
      // Isso substitui a necessidade de um SQLite.
      if (doc.exists) {
        return UserModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      // Se der erro (ex: offline e sem *nada* no cache), retorna nulo.
      print("Erro ao buscar usuário no Firestore (pode estar offline): $e");
      return null;
    }
  }
}