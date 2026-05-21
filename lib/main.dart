// lib/main.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'providers/colecao_provider.dart';
import 'screens/dashboard_screen.dart';
import 'utils/tema.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Forçar orientação portrait (opcional — remova se quiser suporte landscape)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  runApp(const ColecaoPessoalApp());
}

class ColecaoPessoalApp extends StatelessWidget {
  const ColecaoPessoalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ColecaoProvider()),
      ],
      child: MaterialApp(
        title: 'Coleção Pessoal',
        debugShowCheckedModeBanner: false,
        theme: AppTema.tema,
        home: const DashboardScreen(),
      ),
    );
  }
}
