import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'app_scope.dart';
import 'core/theme/app_colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.cartao,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  // Recupera a sessão salva (tokens JWT e usuário) antes de abrir o app.
  final dependencias = await AppDependencias.iniciar();
  runApp(ViceFlixApp(dependencias: dependencias));
}
