import 'package:flutter/material.dart';

import 'app_scope.dart';
import 'core/theme/app_theme.dart';
import 'screens/cadastro_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/rotas.dart';
import 'screens/splash_screen.dart';

class ViceFlixApp extends StatefulWidget {
  const ViceFlixApp({
    super.key,
    required this.dependencias,
    this.tema,
    this.rotaInicial = Rotas.splash,
  });

  final AppDependencias dependencias;

  /// Permite aos testes usar um tema sem fontes baixadas da internet.
  final ThemeData? tema;
  final String rotaInicial;

  @override
  State<ViceFlixApp> createState() => _ViceFlixAppState();
}

class _ViceFlixAppState extends State<ViceFlixApp> {
  final _navegador = GlobalKey<NavigatorState>();
  final _mensageiro = GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    // Token expirado e sem renovação: volta para o login com um aviso.
    widget.dependencias.api.aoExpirarSessao = () {
      widget.dependencias.favoritos.limpar();
      _navegador.currentState
          ?.pushNamedAndRemoveUntil(Rotas.login, (_) => false);
      _mensageiro.currentState?.showSnackBar(const SnackBar(
        content: Text('Sua sessão expirou. Faça login novamente.'),
      ));
    };
  }

  Route<dynamic> _gerarRota(RouteSettings configuracao) {
    final Widget tela = switch (configuracao.name) {
      Rotas.login => const LoginScreen(),
      Rotas.cadastro => const CadastroScreen(),
      Rotas.inicio => const HomeScreen(),
      _ => const SplashScreen(),
    };
    return MaterialPageRoute(builder: (_) => tela, settings: configuracao);
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      dependencias: widget.dependencias,
      child: MaterialApp(
        title: 'ViceFlix',
        debugShowCheckedModeBanner: false,
        theme: widget.tema ?? AppTheme.criar(),
        navigatorKey: _navegador,
        scaffoldMessengerKey: _mensageiro,
        initialRoute: widget.rotaInicial,
        // Abre só a rota inicial (sem empilhar a splash por baixo dela).
        onGenerateInitialRoutes: (rota) =>
            [_gerarRota(RouteSettings(name: rota))],
        onGenerateRoute: _gerarRota,
      ),
    );
  }
}
