// lib/models/item_colecao.dart

enum StatusItem {
  colecao,
  listaDesejos,
  vendido,
  trocado,
  emprestado,
}

enum RaridadeItem {
  comum,
  incomum,
  raro,
  muitoRaro,
  unico,
}

enum ConservacaoItem {
  perfeito,
  otimo,
  bom,
  regular,
  ruim,
}

class ItemColecao {
  final String id;
  String nome;
  String categoria;
  String? descricao;
  StatusItem status;
  RaridadeItem raridade;
  ConservacaoItem conservacao;
  double? valorPago;
  double? valorEstimado;
  String? localizacao;
  String? imagemPath;
  DateTime dataCadastro;
  DateTime? dataAquisicao;
  bool repetido;
  String? observacoes;
  String? empresadoPara;

  ItemColecao({
    required this.id,
    required this.nome,
    required this.categoria,
    this.descricao,
    this.status = StatusItem.colecao,
    this.raridade = RaridadeItem.comum,
    this.conservacao = ConservacaoItem.bom,
    this.valorPago,
    this.valorEstimado,
    this.localizacao,
    this.imagemPath,
    required this.dataCadastro,
    this.dataAquisicao,
    this.repetido = false,
    this.observacoes,
    this.empresadoPara,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'categoria': categoria,
      'descricao': descricao,
      'status': status.index,
      'raridade': raridade.index,
      'conservacao': conservacao.index,
      'valorPago': valorPago,
      'valorEstimado': valorEstimado,
      'localizacao': localizacao,
      'imagemPath': imagemPath,
      'dataCadastro': dataCadastro.toIso8601String(),
      'dataAquisicao': dataAquisicao?.toIso8601String(),
      'repetido': repetido ? 1 : 0,
      'observacoes': observacoes,
      'empresadoPara': empresadoPara,
    };
  }

  factory ItemColecao.fromMap(Map<String, dynamic> map) {
    return ItemColecao(
      id: map['id'],
      nome: map['nome'],
      categoria: map['categoria'],
      descricao: map['descricao'],
      status: StatusItem.values[map['status']],
      raridade: RaridadeItem.values[map['raridade']],
      conservacao: ConservacaoItem.values[map['conservacao']],
      valorPago: map['valorPago'],
      valorEstimado: map['valorEstimado'],
      localizacao: map['localizacao'],
      imagemPath: map['imagemPath'],
      dataCadastro: DateTime.parse(map['dataCadastro']),
      dataAquisicao: map['dataAquisicao'] != null
          ? DateTime.parse(map['dataAquisicao'])
          : null,
      repetido: map['repetido'] == 1,
      observacoes: map['observacoes'],
      empresadoPara: map['empresadoPara'],
    );
  }

  ItemColecao copyWith({
    String? nome,
    String? categoria,
    String? descricao,
    StatusItem? status,
    RaridadeItem? raridade,
    ConservacaoItem? conservacao,
    double? valorPago,
    double? valorEstimado,
    String? localizacao,
    String? imagemPath,
    DateTime? dataAquisicao,
    bool? repetido,
    String? observacoes,
    String? empresadoPara,
  }) {
    return ItemColecao(
      id: id,
      nome: nome ?? this.nome,
      categoria: categoria ?? this.categoria,
      descricao: descricao ?? this.descricao,
      status: status ?? this.status,
      raridade: raridade ?? this.raridade,
      conservacao: conservacao ?? this.conservacao,
      valorPago: valorPago ?? this.valorPago,
      valorEstimado: valorEstimado ?? this.valorEstimado,
      localizacao: localizacao ?? this.localizacao,
      imagemPath: imagemPath ?? this.imagemPath,
      dataCadastro: dataCadastro,
      dataAquisicao: dataAquisicao ?? this.dataAquisicao,
      repetido: repetido ?? this.repetido,
      observacoes: observacoes ?? this.observacoes,
      empresadoPara: empresadoPara ?? this.empresadoPara,
    );
  }

  // Helpers de exibição
  static String statusLabel(StatusItem s) {
    const labels = {
      StatusItem.colecao: 'Na Coleção',
      StatusItem.listaDesejos: 'Lista de Desejos',
      StatusItem.vendido: 'Vendido',
      StatusItem.trocado: 'Trocado',
      StatusItem.emprestado: 'Emprestado',
    };
    return labels[s] ?? '';
  }

  static String raridadeLabel(RaridadeItem r) {
    const labels = {
      RaridadeItem.comum: 'Comum',
      RaridadeItem.incomum: 'Incomum',
      RaridadeItem.raro: 'Raro',
      RaridadeItem.muitoRaro: 'Muito Raro',
      RaridadeItem.unico: 'Único',
    };
    return labels[r] ?? '';
  }

  static String conservacaoLabel(ConservacaoItem c) {
    const labels = {
      ConservacaoItem.perfeito: 'Perfeito',
      ConservacaoItem.otimo: 'Ótimo',
      ConservacaoItem.bom: 'Bom',
      ConservacaoItem.regular: 'Regular',
      ConservacaoItem.ruim: 'Ruim',
    };
    return labels[c] ?? '';
  }
}
