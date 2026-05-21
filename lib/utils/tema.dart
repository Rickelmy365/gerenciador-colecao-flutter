// lib/utils/tema.dart

import 'package:flutter/material.dart';
import '../models/item_colecao.dart';

class AppTema {
  static const Color primaria = Color(0xFF1A1A2E);
  static const Color secundaria = Color(0xFF16213E);
  static const Color acento = Color(0xFFE94560);
  static const Color acentoClaro = Color(0xFFFF6B6B);
  static const Color dourado = Color(0xFFFFD700);
  static const Color cinzaClaro = Color(0xFFF5F5F5);
  static const Color cinzaMedio = Color(0xFF9E9E9E);
  static const Color verde = Color(0xFF4CAF50);
  static const Color laranja = Color(0xFFFF9800);
  static const Color roxo = Color(0xFF9C27B0);
  static const Color azul = Color(0xFF2196F3);

  static ThemeData get tema {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: acento,
        brightness: Brightness.dark,
        primary: acento,
        secondary: dourado,
        surface: secundaria,
        background: primaria,
      ),
      scaffoldBackgroundColor: primaria,
      appBarTheme: const AppBarTheme(
        backgroundColor: secundaria,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          letterSpacing: 0.5,
        ),
      ),
      cardTheme: CardThemeData(
        color: secundaria,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: acento,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: primaria,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white24),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white24),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: acento, width: 2),
        ),
        labelStyle: const TextStyle(color: Colors.white70),
        hintStyle: const TextStyle(color: Colors.white38),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: acento,
        foregroundColor: Colors.white,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: primaria,
        selectedColor: acento.withOpacity(0.3),
        labelStyle: const TextStyle(color: Colors.white70, fontSize: 12),
        side: const BorderSide(color: Colors.white24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }

  // Cores por status
  static Color corStatus(StatusItem status) {
    switch (status) {
      case StatusItem.colecao:
        return verde;
      case StatusItem.listaDesejos:
        return azul;
      case StatusItem.vendido:
        return cinzaMedio;
      case StatusItem.trocado:
        return laranja;
      case StatusItem.emprestado:
        return roxo;
    }
  }

  // Cores por raridade
  static Color corRaridade(RaridadeItem raridade) {
    switch (raridade) {
      case RaridadeItem.comum:
        return cinzaMedio;
      case RaridadeItem.incomum:
        return verde;
      case RaridadeItem.raro:
        return azul;
      case RaridadeItem.muitoRaro:
        return roxo;
      case RaridadeItem.unico:
        return dourado;
    }
  }

  // Ícones por categoria
  static IconData iconeCategoria(String categoria) {
    final mapa = {
      'Livros': Icons.book,
      'Moedas': Icons.monetization_on,
      'Cartas': Icons.style,
      'Action Figures': Icons.emoji_people,
      'Jogos': Icons.sports_esports,
      'Filmes': Icons.movie,
      'Discos': Icons.album,
      'Selos': Icons.local_post_office,
      'Quadrinhos': Icons.auto_stories,
      'Miniaturas': Icons.toys,
      'Tênis': Icons.directions_run,
      'Camisetas': Icons.checkroom,
      'Chaveiros': Icons.vpn_key,
    };
    return mapa[categoria] ?? Icons.category;
  }
}

// Categorias padrão disponíveis
const List<String> categoriasDisponiveis = [
  'Livros',
  'Moedas',
  'Cartas',
  'Action Figures',
  'Jogos',
  'Filmes',
  'Discos',
  'Selos',
  'Quadrinhos',
  'Miniaturas',
  'Tênis',
  'Camisetas',
  'Chaveiros',
  'Outros',
];

