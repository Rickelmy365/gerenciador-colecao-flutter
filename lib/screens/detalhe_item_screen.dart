// lib/screens/detalhe_item_screen.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/colecao_provider.dart';
import '../models/item_colecao.dart';
import '../utils/tema.dart';
import 'form_item_screen.dart';

class DetalheItemScreen extends StatelessWidget {
  final String itemId;
  const DetalheItemScreen({super.key, required this.itemId});

  @override
  Widget build(BuildContext context) {
    return Consumer<ColecaoProvider>(
      builder: (context, provider, _) {
        final item = provider.itens.firstWhere(
          (i) => i.id == itemId,
          orElse: () => ItemColecao(
            id: '',
            nome: 'Item não encontrado',
            categoria: '',
            dataCadastro: DateTime.now(),
          ),
        );

        if (item.id.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detalhe')),
            body:
                const Center(child: Text('Item não encontrado')),
          );
        }

        final corStatus = AppTema.corStatus(item.status);
        final corRaridade = AppTema.corRaridade(item.raridade);
        final formatMoeda =
            NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
        final formatData = DateFormat('dd/MM/yyyy');

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              // Header com imagem
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            FormItemScreen(itemExistente: item),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline,
                        color: AppTema.acento),
                    onPressed: () => _confirmarExclusao(context, item),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      item.imagemPath != null
                          ? Image.file(
                              File(item.imagemPath!),
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  _HeaderPlaceholder(item.categoria),
                            )
                          : _HeaderPlaceholder(item.categoria),
                      // Gradiente
                      Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              AppTema.primaria,
                            ],
                            stops: [0.5, 1.0],
                          ),
                        ),
                      ),
                      // Nome no rodapé do header
                      Positioned(
                        bottom: 16,
                        left: 16,
                        right: 16,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.nome,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(AppTema.iconeCategoria(item.categoria),
                                    size: 14, color: Colors.white60),
                                const SizedBox(width: 4),
                                Text(item.categoria,
                                    style: const TextStyle(
                                        color: Colors.white60)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Conteúdo
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Badges de status e raridade
                    Wrap(
                      spacing: 8,
                      children: [
                        _Badge(
                          texto: ItemColecao.statusLabel(item.status),
                          cor: corStatus,
                        ),
                        _Badge(
                          texto: ItemColecao.raridadeLabel(item.raridade),
                          cor: corRaridade,
                        ),
                        _Badge(
                          texto: ItemColecao.conservacaoLabel(
                              item.conservacao),
                          cor: AppTema.azul,
                        ),
                        if (item.repetido)
                          _Badge(
                            texto: 'Repetido',
                            cor: AppTema.laranja,
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Descrição
                    if (item.descricao != null) ...[
                      _TituloSecao('Descrição'),
                      const SizedBox(height: 8),
                      Text(
                        item.descricao!,
                        style: const TextStyle(
                            color: Colors.white70, height: 1.5),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // Valores
                    if (item.valorPago != null ||
                        item.valorEstimado != null) ...[
                      _TituloSecao('Valores'),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          if (item.valorPago != null)
                            Expanded(
                              child: _CardInfo(
                                titulo: 'Valor pago',
                                valor: formatMoeda
                                    .format(item.valorPago),
                                icone: Icons.payments_outlined,
                                cor: AppTema.laranja,
                              ),
                            ),
                          if (item.valorPago != null &&
                              item.valorEstimado != null)
                            const SizedBox(width: 12),
                          if (item.valorEstimado != null)
                            Expanded(
                              child: _CardInfo(
                                titulo: 'Valor estimado',
                                valor: formatMoeda
                                    .format(item.valorEstimado),
                                icone: Icons.trending_up,
                                cor: AppTema.dourado,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],

                    // Detalhes
                    _TituloSecao('Detalhes'),
                    const SizedBox(height: 8),
                    _ListaDetalhes(itens: [
                      if (item.localizacao != null)
                        _DetalheItem(
                          icone: Icons.place_outlined,
                          titulo: 'Localização',
                          valor: item.localizacao!,
                        ),
                      if (item.empresadoPara != null)
                        _DetalheItem(
                          icone: Icons.person_outline,
                          titulo: 'Emprestado para',
                          valor: item.empresadoPara!,
                          cor: AppTema.roxo,
                        ),
                      _DetalheItem(
                        icone: Icons.calendar_today_outlined,
                        titulo: 'Cadastrado em',
                        valor: formatData
                            .format(item.dataCadastro),
                      ),
                      if (item.dataAquisicao != null)
                        _DetalheItem(
                          icone: Icons.event_available_outlined,
                          titulo: 'Adquirido em',
                          valor: formatData
                              .format(item.dataAquisicao!),
                        ),
                    ]),

                    if (item.observacoes != null) ...[
                      const SizedBox(height: 20),
                      _TituloSecao('Observações'),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTema.secundaria,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          item.observacoes!,
                          style: const TextStyle(
                              color: Colors.white70, height: 1.5),
                        ),
                      ),
                    ],
                    const SizedBox(height: 32),
                  ]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmarExclusao(
      BuildContext context, ItemColecao item) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTema.secundaria,
        title: const Text('Excluir item',
            style: TextStyle(color: Colors.white)),
        content: Text(
          'Deseja excluir "${item.nome}" permanentemente?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style:
                TextButton.styleFrom(foregroundColor: AppTema.acento),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmar == true && context.mounted) {
      await context.read<ColecaoProvider>().excluirItem(item.id);
      if (context.mounted) Navigator.pop(context);
    }
  }
}

class _HeaderPlaceholder extends StatelessWidget {
  final String categoria;
  const _HeaderPlaceholder(this.categoria);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTema.secundaria,
      child: Center(
        child: Icon(
          AppTema.iconeCategoria(categoria),
          size: 80,
          color: Colors.white12,
        ),
      ),
    );
  }
}

class _TituloSecao extends StatelessWidget {
  final String texto;
  const _TituloSecao(this.texto);

  @override
  Widget build(BuildContext context) {
    return Text(
      texto,
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
        fontSize: 16,
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String texto;
  final Color cor;
  const _Badge({required this.texto, required this.cor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: cor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cor.withOpacity(0.5)),
      ),
      child: Text(
        texto,
        style: TextStyle(
            color: cor, fontWeight: FontWeight.w600, fontSize: 12),
      ),
    );
  }
}

class _CardInfo extends StatelessWidget {
  final String titulo;
  final String valor;
  final IconData icone;
  final Color cor;

  const _CardInfo({
    required this.titulo,
    required this.valor,
    required this.icone,
    required this.cor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, color: cor, size: 20),
          const SizedBox(height: 6),
          Text(titulo,
              style:
                  const TextStyle(color: Colors.white60, fontSize: 11)),
          Text(valor,
              style: TextStyle(
                  color: cor,
                  fontWeight: FontWeight.bold,
                  fontSize: 15)),
        ],
      ),
    );
  }
}

class _ListaDetalhes extends StatelessWidget {
  final List<_DetalheItem> itens;
  const _ListaDetalhes({required this.itens});

  @override
  Widget build(BuildContext context) {
    if (itens.isEmpty) return const SizedBox.shrink();
    return Container(
      decoration: BoxDecoration(
        color: AppTema.secundaria,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: itens.asMap().entries.map((e) {
          final isLast = e.key == itens.length - 1;
          final item = e.value;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Icon(item.icone,
                        size: 18,
                        color: item.cor ?? Colors.white54),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.titulo,
                              style: const TextStyle(
                                  color: Colors.white54, fontSize: 11)),
                          Text(item.valor,
                              style: TextStyle(
                                  color: item.cor ?? Colors.white,
                                  fontSize: 14)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (!isLast)
                const Divider(height: 1, color: Colors.white12),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _DetalheItem {
  final IconData icone;
  final String titulo;
  final String valor;
  final Color? cor;

  _DetalheItem({
    required this.icone,
    required this.titulo,
    required this.valor,
    this.cor,
  });
}
