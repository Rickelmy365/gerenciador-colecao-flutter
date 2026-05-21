// lib/screens/form_item_screen.dart

import 'dart:io';
import 'package:colecaopessoalapp/models/item_colecao.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../providers/colecao_provider.dart';
import '../utils/tema.dart';

class FormItemScreen extends StatefulWidget {
  final ItemColecao? itemExistente;

  const FormItemScreen({super.key, this.itemExistente});

  @override
  State<FormItemScreen> createState() => _FormItemScreenState();
}

class _FormItemScreenState extends State<FormItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeCtrl = TextEditingController();
  final _descricaoCtrl = TextEditingController();
  final _valorPagoCtrl = TextEditingController();
  final _valorEstimadoCtrl = TextEditingController();
  final _localizacaoCtrl = TextEditingController();
  final _observacoesCtrl = TextEditingController();
  final _empresadoParaCtrl = TextEditingController();
  final _categoriaCustomCtrl = TextEditingController();

  String _categoria = categoriasDisponiveis.first;
  StatusItem _status = StatusItem.colecao;
  RaridadeItem _raridade = RaridadeItem.comum;
  ConservacaoItem _conservacao = ConservacaoItem.bom;
  bool _repetido = false;
  String? _imagemPath;
  DateTime? _dataAquisicao;
  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    final item = widget.itemExistente;
    if (item != null) {
      _nomeCtrl.text = item.nome;
      _descricaoCtrl.text = item.descricao ?? '';
      _valorPagoCtrl.text = item.valorPago?.toString() ?? '';
      _valorEstimadoCtrl.text = item.valorEstimado?.toString() ?? '';
      _localizacaoCtrl.text = item.localizacao ?? '';
      _observacoesCtrl.text = item.observacoes ?? '';
      _empresadoParaCtrl.text = item.empresadoPara ?? '';
      _categoria = item.categoria;
      _status = item.status;
      _raridade = item.raridade;
      _conservacao = item.conservacao;
      _repetido = item.repetido;
      _imagemPath = item.imagemPath;
      _dataAquisicao = item.dataAquisicao;
    }
  }

  @override
  void dispose() {
    _nomeCtrl.dispose();
    _descricaoCtrl.dispose();
    _valorPagoCtrl.dispose();
    _valorEstimadoCtrl.dispose();
    _localizacaoCtrl.dispose();
    _observacoesCtrl.dispose();
    _empresadoParaCtrl.dispose();
    _categoriaCustomCtrl.dispose();
    super.dispose();
  }

  Future<void> _selecionarImagem() async {
    final picker = ImagePicker();
    final resultado = await showModalBottomSheet<XFile?>(
      context: context,
      backgroundColor: AppTema.secundaria,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.white70),
              title: const Text('Câmera',
                  style: TextStyle(color: Colors.white)),
              onTap: () async {
                final f =
                    await picker.pickImage(source: ImageSource.camera);
                if (context.mounted) Navigator.pop(context, f);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.white70),
              title: const Text('Galeria',
                  style: TextStyle(color: Colors.white)),
              onTap: () async {
                final f =
                    await picker.pickImage(source: ImageSource.gallery);
                if (context.mounted) Navigator.pop(context, f);
              },
            ),
            if (_imagemPath != null)
              ListTile(
                leading: const Icon(Icons.delete, color: AppTema.acento),
                title: const Text('Remover foto',
                    style: TextStyle(color: AppTema.acento)),
                onTap: () => Navigator.pop(context),
              ),
          ],
        ),
      ),
    );

    if (resultado != null) {
      setState(() => _imagemPath = resultado.path);
    } else if (resultado == null && _imagemPath != null) {
      // usuário escolheu remover
      setState(() => _imagemPath = null);
    }
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _salvando = true);

    final item = ItemColecao(
      id: widget.itemExistente?.id ?? const Uuid().v4(),
      nome: _nomeCtrl.text.trim(),
      categoria: _categoria,
      descricao: _descricaoCtrl.text.trim().isEmpty
          ? null
          : _descricaoCtrl.text.trim(),
      status: _status,
      raridade: _raridade,
      conservacao: _conservacao,
      valorPago: double.tryParse(
          _valorPagoCtrl.text.replaceAll(',', '.')),
      valorEstimado: double.tryParse(
          _valorEstimadoCtrl.text.replaceAll(',', '.')),
      localizacao: _localizacaoCtrl.text.trim().isEmpty
          ? null
          : _localizacaoCtrl.text.trim(),
      imagemPath: _imagemPath,
      dataCadastro:
          widget.itemExistente?.dataCadastro ?? DateTime.now(),
      dataAquisicao: _dataAquisicao,
      repetido: _repetido,
      observacoes: _observacoesCtrl.text.trim().isEmpty
          ? null
          : _observacoesCtrl.text.trim(),
      empresadoPara: _status == StatusItem.emprestado &&
              _empresadoParaCtrl.text.trim().isNotEmpty
          ? _empresadoParaCtrl.text.trim()
          : null,
    );

    final provider = context.read<ColecaoProvider>();
    if (widget.itemExistente == null) {
      await provider.adicionarItem(item);
    } else {
      await provider.atualizarItem(item);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.itemExistente != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(editando ? 'Editar Item' : 'Novo Item'),
        actions: [
          if (_salvando)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            TextButton.icon(
              onPressed: _salvar,
              icon: const Icon(Icons.check),
              label: const Text('Salvar'),
              style:
                  TextButton.styleFrom(foregroundColor: AppTema.acento),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Imagem
            Center(
              child: GestureDetector(
                onTap: _selecionarImagem,
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    color: AppTema.primaria,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: _imagemPath != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.file(
                            File(_imagemPath!),
                            fit: BoxFit.cover,
                          ),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_photo_alternate,
                                size: 40, color: Colors.white38),
                            const SizedBox(height: 8),
                            const Text('Adicionar foto',
                                style: TextStyle(
                                    color: Colors.white38, fontSize: 12)),
                          ],
                        ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            _Secao('Informações Básicas'),
            const SizedBox(height: 12),

            // Nome
            TextFormField(
              controller: _nomeCtrl,
              decoration: const InputDecoration(
                labelText: 'Nome do item *',
                prefixIcon: Icon(Icons.label_outline, color: Colors.white54),
              ),
              style: const TextStyle(color: Colors.white),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Informe o nome' : null,
            ),
            const SizedBox(height: 12),

            // Categoria
            _DropdownCategoria(
              valor: _categoria,
              onChange: (v) => setState(() => _categoria = v!),
            ),
            const SizedBox(height: 12),

            // Descrição
            TextFormField(
              controller: _descricaoCtrl,
              decoration: const InputDecoration(
                labelText: 'Descrição',
                prefixIcon:
                    Icon(Icons.description_outlined, color: Colors.white54),
              ),
              style: const TextStyle(color: Colors.white),
              maxLines: 3,
            ),
            const SizedBox(height: 24),

            _Secao('Classificação'),
            const SizedBox(height: 12),

            // Status
            _LabelCampo('Status'),
            const SizedBox(height: 8),
            _ChipsSelecao<StatusItem>(
              opcoes: StatusItem.values,
              selecionado: _status,
              labelFn: ItemColecao.statusLabel,
              corFn: AppTema.corStatus,
              onSelect: (s) => setState(() => _status = s),
            ),
            const SizedBox(height: 16),

            // Raridade
            _LabelCampo('Raridade'),
            const SizedBox(height: 8),
            _ChipsSelecao<RaridadeItem>(
              opcoes: RaridadeItem.values,
              selecionado: _raridade,
              labelFn: ItemColecao.raridadeLabel,
              corFn: AppTema.corRaridade,
              onSelect: (r) => setState(() => _raridade = r),
            ),
            const SizedBox(height: 16),

            // Conservação
            _LabelCampo('Estado de Conservação'),
            const SizedBox(height: 8),
            _ChipsSelecao<ConservacaoItem>(
              opcoes: ConservacaoItem.values,
              selecionado: _conservacao,
              labelFn: ItemColecao.conservacaoLabel,
              corFn: (_) => AppTema.azul,
              onSelect: (c) => setState(() => _conservacao = c),
            ),
            const SizedBox(height: 16),

            // Repetido
            SwitchListTile(
              value: _repetido,
              onChanged: (v) => setState(() => _repetido = v),
              title: const Text('Item repetido',
                  style: TextStyle(color: Colors.white)),
              subtitle: const Text('Marque se possuir mais de um exemplar',
                  style: TextStyle(color: Colors.white60, fontSize: 12)),
              activeColor: AppTema.laranja,
              tileColor: AppTema.secundaria,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            const SizedBox(height: 24),

            _Secao('Valores'),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _valorPagoCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Valor pago (R\$)',
                      prefixIcon:
                          Icon(Icons.payments_outlined, color: Colors.white54),
                    ),
                    style: const TextStyle(color: Colors.white),
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                          RegExp(r'[\d,.]')),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _valorEstimadoCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Valor estimado (R\$)',
                      prefixIcon: Icon(Icons.trending_up_outlined,
                          color: Colors.white54),
                    ),
                    style: const TextStyle(color: Colors.white),
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                          RegExp(r'[\d,.]')),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            _Secao('Localização e Observações'),
            const SizedBox(height: 12),

            TextFormField(
              controller: _localizacaoCtrl,
              decoration: const InputDecoration(
                labelText: 'Onde está guardado',
                prefixIcon:
                    Icon(Icons.place_outlined, color: Colors.white54),
              ),
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 12),

            // Campo "emprestado para" condicional
            if (_status == StatusItem.emprestado) ...[
              TextFormField(
                controller: _empresadoParaCtrl,
                decoration: const InputDecoration(
                  labelText: 'Emprestado para',
                  prefixIcon:
                      Icon(Icons.person_outline, color: Colors.white54),
                ),
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 12),
            ],

            TextFormField(
              controller: _observacoesCtrl,
              decoration: const InputDecoration(
                labelText: 'Observações',
                prefixIcon: Icon(Icons.notes_outlined, color: Colors.white54),
              ),
              style: const TextStyle(color: Colors.white),
              maxLines: 3,
            ),
            const SizedBox(height: 32),

            ElevatedButton.icon(
              onPressed: _salvando ? null : _salvar,
              icon: const Icon(Icons.save),
              label: Text(editando ? 'Salvar alterações' : 'Cadastrar item'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _Secao extends StatelessWidget {
  final String titulo;
  const _Secao(this.titulo);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: AppTema.acento,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          titulo,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ],
    );
  }
}

class _LabelCampo extends StatelessWidget {
  final String texto;
  const _LabelCampo(this.texto);

  @override
  Widget build(BuildContext context) {
    return Text(texto,
        style: const TextStyle(color: Colors.white60, fontSize: 13));
  }
}

class _ChipsSelecao<T> extends StatelessWidget {
  final List<T> opcoes;
  final T selecionado;
  final String Function(T) labelFn;
  final Color Function(T) corFn;
  final void Function(T) onSelect;

  const _ChipsSelecao({
    required this.opcoes,
    required this.selecionado,
    required this.labelFn,
    required this.corFn,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: opcoes.map((op) {
        final sel = op == selecionado;
        final cor = corFn(op);
        return GestureDetector(
          onTap: () => onSelect(op),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: sel ? cor.withOpacity(0.25) : AppTema.primaria,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: sel ? cor : Colors.white24,
                width: sel ? 1.5 : 1,
              ),
            ),
            child: Text(
              labelFn(op),
              style: TextStyle(
                color: sel ? cor : Colors.white60,
                fontSize: 13,
                fontWeight:
                    sel ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _DropdownCategoria extends StatelessWidget {
  final String valor;
  final void Function(String?) onChange;

  const _DropdownCategoria({required this.valor, required this.onChange});

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: categoriasDisponiveis.contains(valor) ? valor : 'Outros',
      decoration: const InputDecoration(
        labelText: 'Categoria *',
        prefixIcon: Icon(Icons.category_outlined, color: Colors.white54),
      ),
      dropdownColor: AppTema.secundaria,
      style: const TextStyle(color: Colors.white),
      items: categoriasDisponiveis
          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
          .toList(),
      onChanged: onChange,
    );
  }
}
