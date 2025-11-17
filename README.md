# gerenciador_tarefas

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

🚀 Guião da Apresentação: Gerenciador de Tarefas (Flutter + Firebase)
1. Abertura: O Problema e a Solução (O "Quê?")
(Comece aqui, explicando o objetivo)

Qual era o objetivo? O objetivo era construir um gerenciador de tarefas para ajudar as pessoas a organizar o dia e serem mais produtivas.

Qual era o maior desafio? O aplicativo precisava funcionar 100% online, mas também 100% offline, para que o usuário nunca ficasse "na mão" se a internet caísse.

Qual foi a solução? Um aplicativo web em Flutter que usa o Firebase para login e banco de dados. E o mais importante: usamos o modo de persistência offline do próprio Firebase, que salva os dados no navegador e sincroniza tudo com a nuvem automaticamente quando a conexão volta.

2. A Arquitetura: O "Como?" (MVC)
(Aqui você explica como o projeto foi organizado)

Por que essa arquitetura? Para organizar o projeto e não misturar as coisas. Nós separamos o "front-end" (o que o usuário vê) da "lógica de negócios" (o back-end). Assim, o código ficou limpo, profissional e muito mais fácil de dar manutenção.

View (Telas): É a parte visual, as telas que o usuário vê (como login_view.dart e task_view.dart).

Controller (Cérebro): É o "cérebro" (auth_controller.dart). A View chama o Controller quando o usuário clica em um botão (ex: "Fazer Login").

Model (Dados): Define a "forma" dos nossos dados (o que é um user_model.dart, o que é um task_model.dart).

Service (Trabalhador): É a única parte que "suja as mãos" e fala diretamente com o Firebase (auth_service.dart, task_service.dart).

3. As Tecnologias-Chave: O "Com o Quê?"
(Aqui você explica as 3 ferramentas principais que fizeram tudo funcionar)

Firebase (Auth & Firestore): Foi o nosso "quartel-general" na nuvem. Cuidou de todo o Login (com E-mail, Senha e Google) e serviu como nosso Banco de Dados (Firestore) em tempo real.

Persistência Offline do Firestore: Esta foi a nossa "arma secreta" e a solução para o requisito offline. Em vez de usar um banco de dados local (como o SQLite), nós ativamos o cache do próprio Firebase. Com uma linha de código (enablePersistence), o app guarda uma cópia local de tudo. Se a internet cair, o app continua funcionando e sincroniza sozinho quando ela volta.

Provider (O "Encanador"): Foi a nossa biblioteca de Gerenciamento de Estado. Ele "conectou" as Telas (Views) aos Cérebros (Controllers). Foi por causa dele que a tela se atualizava sozinha e instantaneamente quando uma nova tarefa era criada ou marcada como "feita".

4. A Demonstração: O "Roteiro" do Vídeo
(Esta é a hora de mostrar o app. Você pode usar essa narração para o seu vídeo)

Cena 1: Login e Registro "Primeiro, vamos mostrar o fluxo de um novo usuário. Ele chega na tela de Login. Vou clicar em 'Registre-se', criar uma nova conta... e pronto. O app fez o registro e já me redirecionou para a tela principal de tarefas, que está vazia."

Cena 2: O CRUD (Criar, Ler, Atualizar, Deletar) "Agora, vamos mostrar o CRUD. Vou Criar (Create) duas tarefas. Elas aparecem na lista instantaneamente (o Read). Agora, vou Atualizar (Update) a primeira, marcando-a como 'feita'. E, por fim, vou Deletar (Delete) a segunda tarefa."

Cena 3: O Gran Finale (O Teste Offline) "Agora, o teste mais importante. Vou abrir as ferramentas do navegador e desligar a internet." (Mostre o "Offline"). "Com o app offline, vou criar uma 'Tarefa Offline' e marcar a outra tarefa como 'não feita'." "Agora, vou ligar a internet de volta." (Mude para "Online"). "Observem: o app sincroniza sozinho. A 'Tarefa Offline' foi salva na nuvem. O app funcionou perfeitamente sem conexão."

5. Conclusão
Resultado: Temos um app web completo, reativo, com autenticação, CRUD completo e sincronização offline automática, tudo construído em Flutter e Firebase seguindo o padrão MVC.