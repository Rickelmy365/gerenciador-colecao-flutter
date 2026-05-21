// lib/screens/dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/colecao_provider.dart';
import '../utils/tema.dart';
import 'lista_itens_screen.dart';
import 'form_item_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _indiceAtual = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ColecaoProvider>().carregarItens();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _indiceAtual,
        children: const [
          _PainelPrincipal(),
          ListaItensScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indiceAtual,
        onDestinationSelected: (i) => setState(() => _indiceAtual = i),
        backgroundColor: AppTema.secundaria,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Painel',
          ),
          NavigationDestination(
            icon: Icon(Icons.collections_outlined),
            selectedIcon: Icon(Icons.collections),
            label: 'Coleção',
          ),
        ],
      ),
      floatingActionButton: _indiceAtual == 1
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FormItemScreen()),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Novo Item'),
            )
          : null,
    );
  }
}

class _PainelPrincipal extends StatelessWidget {
  const _PainelPrincipal();

  @override
  Widget build(BuildContext context) {
    return Consumer<ColecaoProvider>(
      builder: (context, provider, _) {
        final stats = provider.estatisticas;
        final formatMoeda =
            NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

        return CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 120,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                title: const Text(
                  'Minha Coleção',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppTema.acento, AppTema.primaria],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Cards de resumo
                  _TituloSecao('Resumo da Coleção'),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _CardEstatistica(
                          titulo: 'Total',
                          valor: '${stats['total'] ?? 0}',
                          icone: Icons.inventory_2,
                          cor: AppTema.azul,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _CardEstatistica(
                          titulo: 'Na Coleção',
                          valor: '${stats['naColecao'] ?? 0}',
                          icone: Icons.check_circle,
                          cor: AppTema.verde,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _CardEstatistica(
                          titulo: 'Desejados',
                          valor: '${stats['listaDesejos'] ?? 0}',
                          icone: Icons.favorite,
                          cor: AppTema.acento,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _CardEstatistica(
                          titulo: 'Emprestados',
                          valor: '${stats['emprestados'] ?? 0}',
                          icone: Icons.swap_horiz,
                          cor: AppTema.roxo,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Valores financeiros
                  _TituloSecao('Valores'),
                  const SizedBox(height: 12),
                  _CardValor(
                    titulo: 'Total Investido',
                    valor: formatMoeda
                        .format(stats['valorPagoTotal'] ?? 0.0),
                    icone: Icons.payments,
                    cor: AppTema.laranja,
                  ),
                  const SizedBox(height: 12),
                  _CardValor(
                    titulo: 'Valor Estimado',
                    valor: formatMoeda
                        .format(stats['valorEstimadoTotal'] ?? 0.0),
                    icone: Icons.trending_up,
                    cor: AppTema.dourado,
                  ),
                  const SizedBox(height: 24),

                  // Repetidos
                  if ((stats['repetidos'] ?? 0) > 0) ...[
                    _CardAviso(
                      mensagem:
                          'Você tem ${stats['repetidos']} item(s) repetido(s) na coleção.',
                      icone: Icons.warning_amber,
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Por categoria
                  if ((stats['categorias'] as List?)?.isNotEmpty == true) ...[
                    _TituloSecao('Por Categoria'),
                    const SizedBox(height: 12),
                    ...(stats['categorias'] as List).map((c) {
                      return _ItemCategoria(
                        categoria: c['categoria'] as String,
                        quantidade: c['qtd'] as int,
                        total: stats['naColecao'] ?? 1,
                      );
                    }),
                  ],
                  const SizedBox(height: 32),
                ]),
              ),
            ),
          ],
        );
      },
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
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: Colors.white70,
        letterSpacing: 0.5,
      ),
    );
  }
}

class _CardEstatistica extends StatelessWidget {
  final String titulo;
  final String valor;
  final IconData icone;
  final Color cor;

  const _CardEstatistica({
    required this.titulo,
    required this.valor,
    required this.icone,
    required this.cor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icone, color: cor, size: 28),
            const SizedBox(height: 8),
            Text(
              valor,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              titulo,
              style: const TextStyle(color: Colors.white60, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardValor extends StatelessWidget {
  final String titulo;
  final String valor;
  final IconData icone;
  final Color cor;

  const _CardValor({
    required this.titulo,
    required this.valor,
    required this.icone,
    required this.cor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: cor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icone, color: cor, size: 24),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo,
                    style: const TextStyle(
                        color: Colors.white60, fontSize: 13)),
                const SizedBox(height: 4),
                Text(
                  valor,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: cor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CardAviso extends StatelessWidget {
  final String mensagem;
  final IconData icone;

  const _CardAviso({required this.mensagem, required this.icone});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTema.laranja.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTema.laranja.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          Icon(icone, color: AppTema.laranja),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              mensagem,
              style: TextStyle(color: AppTema.laranja, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemCategoria extends StatelessWidget {
  final String categoria;
  final int quantidade;
  final int total;

  const _ItemCategoria({
    required this.categoria,
    required this.quantidade,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final pct = total > 0 ? quantidade / total : 0.0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(AppTema.iconeCategoria(categoria),
                      color: Colors.white60, size: 18),
                  const SizedBox(width: 8),
                  Text(categoria,
                      style: const TextStyle(color: Colors.white)),
                ],
              ),
              Text('$quantidade',
                  style: const TextStyle(
                      color: Colors.white70, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct.clamp(0.0, 1.0),
              backgroundColor: Colors.white12,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppTema.acento),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }
}
