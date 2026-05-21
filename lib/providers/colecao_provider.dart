// lib/providers/colecao_provider.dart

import 'package:flutter/foundation.dart';
import '../models/item_colecao.dart';
import '../services/database_service.dart';

class ColecaoProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();

  List<ItemColecao> _itens = [];
  List<ItemColecao> get itens => _itens;

  Map<String, dynamic> _estatisticas = {};
  Map<String, dynamic> get estatisticas => _estatisticas;

  List<String> _categorias = [];
  List<String> get categorias => _categorias;

  bool _carregando = false;
  bool get carregando => _carregando;

  // Filtros ativosdddd
  String _buscaNome = '';
  String? _filtroCategoria;
  StatusItem? _filtroStatus;
  RaridadeItem? _filtroRaridade;

  String get buscaNome => _buscaNome;
  String? get filtroCategoria => _filtroCategoria;
  StatusItem? get filtroStatus => _filtroStatus;
  RaridadeItem? get filtroRaridade => _filtroRaridade;

  Future<void> carregarItens() async {
    _carregando = true;
    notifyListeners();

    _itens = await _db.buscarItens(
      nome: _buscaNome,
      categoria: _filtroCategoria,
      status: _filtroStatus,
      raridade: _filtroRaridade,
    );

    _categorias = await _db.listarCategorias();
    await _atualizarEstatisticas();

    _carregando = false;
    notifyListeners();
  }

  Future<void> _atualizarEstatisticas() async {
    _estatisticas = await _db.obterEstatisticas();
  }

  void setBusca(String valor) {
    _buscaNome = valor;
    carregarItens();
  }

  void setFiltroCategoria(String? categoria) {
    _filtroCategoria = categoria;
    carregarItens();
  }

  void setFiltroStatus(StatusItem? status) {
    _filtroStatus = status;
    carregarItens();
  }

  void setFiltroRaridade(RaridadeItem? raridade) {
    _filtroRaridade = raridade;
    carregarItens();
  }

  void limparFiltros() {
    _buscaNome = '';
    _filtroCategoria = null;
    _filtroStatus = null;
    _filtroRaridade = null;
    carregarItens();
  }

  Future<void> adicionarItem(ItemColecao item) async {
    await _db.inserirItem(item);
    await carregarItens();
  }

  Future<void> atualizarItem(ItemColecao item) async {
    await _db.atualizarItem(item);
    await carregarItens();
  }

  Future<void> excluirItem(String id) async {
    await _db.excluirItem(id);
    await carregarItens();
  }

  bool get temFiltrosAtivos =>
      _buscaNome.isNotEmpty ||
      _filtroCategoria != null ||
      _filtroStatus != null ||
      _filtroRaridade != null;
}
