import 'package:firebase_auth/firebase_auth.dart'; // Para saber o que é um `User`
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';            // Para "assistir" (watch) o estado do usuário

import 'login_view.dart'; // A tela para onde vai se estiver deslogado
import 'task_view.dart';  // A tela para onde vai se estiver logado

// O AuthWrapper é um StatelessWidget.
// Ele não guarda estado nenhum, ele apenas *reage* a um estado externo
// (o estado do login, vindo do StreamProvider).
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // --- O PONTO CHAVE ---
    // `context.watch<User?>()` é o que conecta este widget ao
    // `StreamProvider<User?>` que definimos no `main.dart`.
    //
    // O "watch" (assistir) significa que o `build` deste widget
    // será *automaticamente* re-executado sempre que o valor
    // do `User?` mudar (de `null` para um usuário, ou de um usuário para `null`).
    final user = context.watch<User?>();

    // A lógica de decisão ("Porteiro"):
    if (user == null) {
      // 1. Se `user` é `null`, o usuário não está logado.
      // Mostramos a tela de Login.
      return const LoginView();
    } else {
      // 2. Se `user` *não* é `null`, o usuário está logado.
      // Mostramos a tela principal de Tarefas.
      return const TaskView();
    }
  }
}