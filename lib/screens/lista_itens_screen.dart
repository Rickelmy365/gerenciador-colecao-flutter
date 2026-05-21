// lib/screens/lista_itens_screen.dart

import 'package:colecaopessoalapp/models/item_colecao.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/colecao_provider.dart';
import '../utils/tema.dart';
import '../widgets/card_item.dart';
import 'detalhe_item_screen.dart';

class ListaItensScreen extends StatefulWidget {
  const ListaItensScreen({super.key});

  @override
  State<ListaItensScreen> createState() => _ListaItensScreenState();
}

class _ListaItensScreenState extends State<ListaItensScreen> {
  final _buscaController = TextEditingController();
  bool _mostrarFiltros = false;
  bool _modoGrade = true;

  @override
  void dispose() {
    _buscaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ColecaoProvider>(
      builder: (context, provider, _) {
        return Column(
          children: [
            // AppBar personalizada
            Container(
              color: AppTema.secundaria,
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Minha Coleção',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          // Modo grade/lista
                          IconButton(
                            icon: Icon(
                              _modoGrade ? Icons.view_list : Icons.grid_view,
                              color: Colors.white70,
                            ),
                            onPressed: () =>
                                setState(() => _modoGrade = !_modoGrade),
                          ),
                          // Filtros
                          Stack(
                            children: [
                              IconButton(
                                icon: Icon(
                                  Icons.filter_list,
                                  color: provider.temFiltrosAtivos
                                      ? AppTema.acento
                                      : Colors.white70,
                                ),
                                onPressed: () => setState(
                                    () => _mostrarFiltros = !_mostrarFiltros),
                              ),
                              if (provider.temFiltrosAtivos)
                                Positioned(
                                  right: 8,
                                  top: 8,
                                  child: Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: AppTema.acento,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Barra de busca
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: TextField(
                        controller: _buscaController,
                        decoration: InputDecoration(
                          hintText: 'Buscar por nome...',
                          prefixIcon: const Icon(Icons.search,
                              color: Colors.white54),
                          suffixIcon: _buscaController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.close,
                                      color: Colors.white54),
                                  onPressed: () {
                                    _buscaController.clear();
                                    provider.setBusca('');
                                  },
                                )
                              : null,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                        ),
                        style: const TextStyle(color: Colors.white),
                        onChanged: provider.setBusca,
                      ),
                    ),
                    // Painel de filtros
                    if (_mostrarFiltros) _PainelFiltros(provider: provider),
                  ],
                ),
              ),
            ),

            // Lista de itens
            Expanded(
              child: provider.carregando
                  ? const Center(child: CircularProgressIndicator())
                  : provider.itens.isEmpty
                      ? _EstadoVazio(
                          temFiltros: provider.temFiltrosAtivos,
                          onLimpar: provider.limparFiltros,
                        )
                      : _modoGrade
                          ? _GradeItens(itens: provider.itens)
                          : _ListaItens(itens: provider.itens),
            ),
          ],
        );
      },
    );
  }
}

class _PainelFiltros extends StatelessWidget {
  final ColecaoProvider provider;

  const _PainelFiltros({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(color: Colors.white12),
          const Text('Filtrar por:',
              style: TextStyle(color: Colors.white60, fontSize: 12)),
          const SizedBox(height: 8),
          // Status
          Wrap(
            spacing: 8,
            children: [
              FilterChip(
                label: const Text('Todos'),
                selected: provider.filtroStatus == null,
                onSelected: (_) => provider.setFiltroStatus(null),
              ),
              ...StatusItem.values.map((s) => FilterChip(
                    label: Text(ItemColecao.statusLabel(s)),
                    selected: provider.filtroStatus == s,
                    onSelected: (_) => provider.setFiltroStatus(
                        provider.filtroStatus == s ? null : s),
                    selectedColor: AppTema.corStatus(s).withOpacity(0.3),
                  )),
            ],
          ),
          const SizedBox(height: 8),
          // Raridade
          Wrap(
            spacing: 8,
            children: [
              ...RaridadeItem.values.map((r) => FilterChip(
                    label: Text(ItemColecao.raridadeLabel(r)),
                    selected: provider.filtroRaridade == r,
                    onSelected: (_) => provider.setFiltroRaridade(
                        provider.filtroRaridade == r ? null : r),
                    selectedColor: AppTema.corRaridade(r).withOpacity(0.3),
                  )),
            ],
          ),
          if (provider.temFiltrosAtivos) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: provider.limparFiltros,
              icon: const Icon(Icons.clear, size: 16),
              label: const Text('Limpar filtros'),
              style: TextButton.styleFrom(foregroundColor: AppTema.acento),
            ),
          ],
        ],
      ),
    );
  }
}

class _GradeItens extends StatelessWidget {
  final List<ItemColecao> itens;
  const _GradeItens({required this.itens});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: itens.length,
      itemBuilder: (context, i) => CardItemGrade(
        item: itens[i],
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetalheItemScreen(itemId: itens[i].id),
          ),
        ),
      ),
    );
  }
}

class _ListaItens extends StatelessWidget {
  final List<ItemColecao> itens;
  const _ListaItens({required this.itens});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: itens.length,
      itemBuilder: (context, i) => CardItemLista(
        item: itens[i],
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetalheItemScreen(itemId: itens[i].id),
          ),
        ),
      ),
    );
  }
}

class _EstadoVazio extends StatelessWidget {
  final bool temFiltros;
  final VoidCallback onLimpar;

  const _EstadoVazio({required this.temFiltros, required this.onLimpar});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            temFiltros ? Icons.search_off : Icons.collections_outlined,
            size: 80,
            color: Colors.white24,
          ),
          const SizedBox(height: 16),
          Text(
            temFiltros
                ? 'Nenhum item encontrado'
                : 'Sua coleção está vazia',
            style: const TextStyle(fontSize: 18, color: Colors.white60),
          ),
          const SizedBox(height: 8),
          Text(
            temFiltros
                ? 'Tente outros filtros'
                : 'Toque em + para adicionar o primeiro item',
            style: const TextStyle(color: Colors.white38, fontSize: 14),
          ),
          if (temFiltros) ...[
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: onLimpar,
              child: const Text('Limpar filtros'),
            ),
          ],
        ],
      ),
    );
  }
}
