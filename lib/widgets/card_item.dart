// lib/widgets/card_item.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/item_colecao.dart';
import '../utils/tema.dart';

class CardItemGrade extends StatelessWidget {
  final ItemColecao item;
  final VoidCallback onTap;

  const CardItemGrade({super.key, required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final corStatus = AppTema.corStatus(item.status);
    final corRaridade = AppTema.corRaridade(item.raridade);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppTema.secundaria,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: corRaridade.withOpacity(0.4), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagem ou ícone
            Expanded(
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(14)),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    item.imagemPath != null
                        ? Image.file(
                            File(item.imagemPath!),
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                _PlaceholderImagem(item.categoria),
                          )
                        : _PlaceholderImagem(item.categoria),
                    // Badge status
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: corStatus.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          ItemColecao.statusLabel(item.status),
                          style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        ),
                      ),
                    ),
                    // Badge repetido
                    if (item.repetido)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppTema.laranja.withOpacity(0.9),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'REPETIDO',
                            style: TextStyle(
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                                color: Colors.white),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            // Informações
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.nome,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: corRaridade,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        item.categoria,
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 11),
                      ),
                    ],
                  ),
                  if (item.valorEstimado != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$')
                          .format(item.valorEstimado),
                      style: const TextStyle(
                        color: AppTema.dourado,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CardItemLista extends StatelessWidget {
  final ItemColecao item;
  final VoidCallback onTap;

  const CardItemLista({super.key, required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final corStatus = AppTema.corStatus(item.status);
    final corRaridade = AppTema.corRaridade(item.raridade);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppTema.secundaria,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border(
                left: BorderSide(color: corRaridade, width: 4),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  // Miniatura
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      width: 56,
                      height: 56,
                      child: item.imagemPath != null
                          ? Image.file(
                              File(item.imagemPath!),
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  _PlaceholderImagem(item.categoria, small: true),
                            )
                          : _PlaceholderImagem(item.categoria, small: true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Detalhes
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.nome,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(AppTema.iconeCategoria(item.categoria),
                                size: 13, color: Colors.white54),
                            const SizedBox(width: 4),
                            Text(item.categoria,
                                style: const TextStyle(
                                    color: Colors.white54, fontSize: 12)),
                            const SizedBox(width: 8),
                            Text('•',
                                style: const TextStyle(color: Colors.white24)),
                            const SizedBox(width: 8),
                            Text(
                              ItemColecao.raridadeLabel(item.raridade),
                              style: TextStyle(
                                  color: corRaridade, fontSize: 12),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: corStatus.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color: corStatus.withOpacity(0.4)),
                              ),
                              child: Text(
                                ItemColecao.statusLabel(item.status),
                                style: TextStyle(
                                    color: corStatus,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                            if (item.repetido) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppTema.laranja.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                      color: AppTema.laranja
                                          .withOpacity(0.4)),
                                ),
                                child: const Text(
                                  'Repetido',
                                  style: TextStyle(
                                      color: AppTema.laranja,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Valor
                  if (item.valorEstimado != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Text(
                        NumberFormat.currency(
                                locale: 'pt_BR', symbol: 'R\$')
                            .format(item.valorEstimado),
                        style: const TextStyle(
                          color: AppTema.dourado,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  const Icon(Icons.chevron_right, color: Colors.white24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlaceholderImagem extends StatelessWidget {
  final String categoria;
  final bool small;

  const _PlaceholderImagem(this.categoria, {this.small = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTema.primaria,
      child: Center(
        child: Icon(
          AppTema.iconeCategoria(categoria),
          size: small ? 24 : 48,
          color: Colors.white24,
        ),
      ),
    );
  }
}
