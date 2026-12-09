import 'dart:async';

import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../widgets/fundo_por_do_sol.dart';
import '../widgets/viceflix_logo.dart';
import 'rotas.dart';

/// Abertura: mostra o logo e decide entre login ou catálogo, conforme
/// exista uma sessão salva no aparelho.
class SplashScreen extends StatefulWidget {
  const SplashScreen(
      {super.key, this.duracao = const Duration(milliseconds: 1400)});

  final Duration duracao;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animacao = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  Timer? _espera;

  @override
  void initState() {
    super.initState();
    _espera = Timer(widget.duracao, _seguir);
  }

  void _seguir() {
    if (!mounted) return;
    final logado = AppScope.of(context).sessao.estaLogado;
    Navigator.of(context)
        .pushReplacementNamed(logado ? Rotas.inicio : Rotas.login);
  }

  @override
  void dispose() {
    _espera?.cancel();
    _animacao.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curva = CurvedAnimation(parent: _animacao, curve: Curves.easeOutBack);
    return Scaffold(
      body: FundoPorDoSol(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FadeTransition(
                opacity: _animacao,
                child: ScaleTransition(
                  scale: Tween(begin: 0.8, end: 1.0).animate(curva),
                  child: const ViceFlixLogo(altura: 170),
                ),
              ),
              const SizedBox(height: 36),
              const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(strokeWidth: 2.6),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
