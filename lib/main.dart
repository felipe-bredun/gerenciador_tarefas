// Importações de pacotes externos (de terceiros)
import 'package:cloud_firestore/cloud_firestore.dart'; // Para interagir com o banco de dados Firestore
import 'package:firebase_auth/firebase_auth.dart';     // Para gerenciar a autenticação (login, cadastro)
import 'package:firebase_core/firebase_core.dart';     // O "coração" do Firebase, necessário para inicializar
import 'package:flutter/material.dart';                  // O pacote principal do Flutter, para construir a interface
import 'package:provider/provider.dart';                  // Para gerenciamento de estado (nosso "encanamento")

// Importações dos arquivos do nosso próprio projeto
import 'services/auth_service.dart';      // Nossa "caixa de ferramentas" de autenticação
import 'controllers/auth_controller.dart'; // Nosso "gerente" de autenticação
import 'views/auth_wrapper.dart';         // A tela que decide qual tela mostrar (Login ou Home)

import 'services/task_service.dart';      // Nossa "caixa de ferramentas" de tarefas
import 'controllers/task_controller.dart'; // Nosso "gerente" de tarefas

// 1. DADOS DE CONFIGURAÇÃO DO FIREBASE WEB
// Essas são as "chaves" que dizem ao nosso app qual projeto do Firebase ele deve acessar.
// É como o "endereço" e a "senha" do nosso projeto na nuvem do Google.
const FirebaseOptions firebaseOptions = FirebaseOptions(
  apiKey: "AIzaSyCA3iX7jxkfaOjIyLYz1V5f2s0mkmQgQFk", // Chave de API para identificar o projeto
  authDomain: "gestor-tarefas-e80e5.firebaseapp.com", // Domínio para autenticação
  projectId: "gestor-tarefas-e80e5", // ID único do projeto
  storageBucket: "gestor-tarefas-e80e5.firebasestorage.app", // Local para armazenar arquivos (ex: fotos)
  messagingSenderId: "662126243341", // Para notificações push
  appId: "1:662126243341:web:c6d2db355e8b3547f02f44", // ID específico para a versão web
  measurementId: "G-BB7TQKLKSP", // Para o Google Analytics (medir uso do app)
);

// A função `main` é o ponto de entrada, o "motor de partida" de todo o app.
void main() async {
  // Garante que o Flutter "aqueceu os motores" e está pronto.
  // Isso é crucial porque estamos chamando código nativo antes de `runApp`.
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializa o Firebase, conectando nosso app ao projeto na nuvem.
  // O `await` pausa a execução aqui até que o Firebase confirme a conexão.
  await Firebase.initializeApp(
    options: firebaseOptions, // Usamos as configurações que definimos acima
  );

  // Ativar o modo Offline do Firestore!
  // Isso é incrível: o app salva os dados localmente. Se o usuário ficar
  // sem internet, ele ainda pode ver e até *criar* tarefas.
  // Quando a internet voltar, o app sincroniza tudo sozinho.
  // O `synchronizeTabs` é para web, garantindo que se o usuário abrir
  // duas abas do app, elas fiquem sincronizadas.
  FirebaseFirestore.instance.enablePersistence(
    const PersistenceSettings(synchronizeTabs: true),
  );

  // Finalmente, "liga" o aplicativo, dizendo ao Flutter para desenhar
  // o widget `MyApp` na tela.
  runApp(const MyApp());
}

// `MyApp` é o widget "raiz", o pai de todos os outros widgets do app.
class MyApp extends StatelessWidget {
  // O `const` aqui é uma otimização: diz ao Flutter que este widget
  // nunca muda, o que melhora a performance.
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // O `MultiProvider` é como uma "mochila" mágica que colocamos
    // nas costas do nosso app. Dentro dela, colocamos todas as
    // "ferramentas" (Services) e "gerentes" (Controllers) que
    // as telas (Views) lá na frente vão precisar usar.
    return MultiProvider(
      providers: [
        // ----- NÍVEL DE SERVIÇO -----
        // (As "caixas de ferramentas" que fazem o trabalho pesado)

        // Disponibiliza o AuthService para qualquer widget "filho" que pedir.
        // O `Provider` simples só cria e entrega, ele não "escuta" mudanças.
        // Perfeito para Services, que são só um conjunto de métodos.
        Provider<AuthService>(
          create: (_) => AuthService(),
        ),
        Provider<TaskService>(
          create: (_) => TaskService(),
        ),

        // ----- NÍVEL DE CONTROLLER -----
        // (Os "gerentes" que usam as ferramentas e gerenciam o estado)

        // Disponibiliza o AuthController.
        // O `ChangeNotifierProvider` é especial: ele "escuta" o controller.
        // Se o controller chamar `notifyListeners()`, o provider avisa
        // a interface que ela precisa se redesenhar.
        // Note que ele "pede" (com `context.read`) o AuthService
        // da mochila para entregar ao controller.
        ChangeNotifierProvider<AuthController>(
          create: (context) => AuthController(context.read<AuthService>()),
        ),
        ChangeNotifierProvider<TaskController>(
          create: (context) => TaskController(context.read<TaskService>()),
        ),

        // ----- NÍVEL DE DADOS (Stream) -----
        // (O "vigia" que fica olhando o status do login)

        // O `StreamProvider` é um "vigia" que assiste a um fluxo de dados.
        // Aqui, ele assiste ao `authStateChanges` do AuthService.
        // Qualquer mudança no status de login (usuário logou, usuário saiu)
        // é imediatamente injetada na mochila, e qualquer widget que
        // estiver "escutando" esse `User?` será notificado.
        StreamProvider<User?>(
          create: (context) => context.read<AuthService>().authStateChanges,
          initialData: null, // Começa com `null` (ninguém logado)
        ),
      ],
      
      // O `child` do MultiProvider é o nosso aplicativo de verdade.
      // Agora, o MaterialApp e todas as telas dentro dele
      // podem "pegar" qualquer coisa da "mochila" do provider.
      child: MaterialApp(
        title: 'Gerenciador de Tarefas',
        theme: ThemeData(
          // Define a paleta de cores principal do app
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          // Habilita o visual mais moderno do Material 3
          useMaterial3: true,
          
          // Isso é um bônus: define um estilo padrão para TODOS
          // os campos de texto (TextField) do aplicativo.
          // Assim, não precisamos definir a "borda" em toda tela de login/cadastro.
          inputDecorationTheme: const InputDecorationTheme(
            border: OutlineInputBorder(), // Borda bonitinha ao redor do campo
          ),
        ),
        
        // A propriedade 'home' define qual tela será mostrada primeiro.
        // Usamos o `AuthWrapper` (o "Porteiro"). Ele vai olhar o
        // `StreamProvider<User?>` (o "Vigia") e decidir se mostra
        // a LoginView (se o usuário for `null`) ou a TaskView (se o usuário existir).
        home: const AuthWrapper(),
        
        // Tira aquela faixinha chata de "DEBUG" do canto da tela.
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}