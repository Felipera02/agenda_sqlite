import 'package:agenda_sqlite/models/tarefa.dart';
import 'package:agenda_sqlite/models/tipo_tarefa.dart';
import 'package:agenda_sqlite/repository/tipo_tarefa_repository.dart';
import 'package:flutter/material.dart';

class PaginaFormularioTarefa extends StatefulWidget {
  final Tarefa? tarefa;

  const PaginaFormularioTarefa({super.key, this.tarefa});

  @override
  State<PaginaFormularioTarefa> createState() => _PaginaFormularioTarefaState();
}

class _PaginaFormularioTarefaState extends State<PaginaFormularioTarefa> {
  final TipoTarefaRepository _tipoTarefaRepository = TipoTarefaRepository();
  final TextEditingController _ctrlDescricao = TextEditingController();
  final TextEditingController _ctrlObservacao = TextEditingController();
  final TextEditingController _ctrlDataInicio = TextEditingController();
  final TextEditingController _ctrlDataFinal = TextEditingController();

  List<TipoTarefa> _tiposTarefa = [];
  TipoTarefa? _tipoSelecionado;

  @override
  void initState() {
    super.initState();
    _carregarTiposTarefa();

    final tarefa = widget.tarefa;
    if (tarefa != null) {
      _ctrlDescricao.text = tarefa.descricao;
      _ctrlObservacao.text = tarefa.observacao;
      _ctrlDataInicio.text = _formatarDataHoraCampo(tarefa.dataInicio);
      _ctrlDataFinal.text = _formatarDataHoraCampo(tarefa.dataFinal);
    }
  }

  @override
  void dispose() {
    _ctrlDescricao.dispose();
    _ctrlObservacao.dispose();
    _ctrlDataInicio.dispose();
    _ctrlDataFinal.dispose();
    super.dispose();
  }

  Future<void> _carregarTiposTarefa() async {
    final tipos = await _tipoTarefaRepository.obterTiposTarefa();
    if (!mounted) {
      return;
    }

    setState(() {
      _tiposTarefa = tipos;
      final tipoId = widget.tarefa?.tipoId;
      _tipoSelecionado = tipos.isEmpty
          ? null
          : tipos.firstWhere(
              (tipo) => tipo.id == tipoId,
              orElse: () => tipos.first,
            );
    });
  }

  String _formatarDataHoraCampo(DateTime dataHora) {
    final ano = dataHora.year.toString().padLeft(4, '0');
    final mes = dataHora.month.toString().padLeft(2, '0');
    final dia = dataHora.day.toString().padLeft(2, '0');
    final hora = dataHora.hour.toString().padLeft(2, '0');
    final minuto = dataHora.minute.toString().padLeft(2, '0');
    return '$ano-$mes-$dia $hora:$minuto';
  }

  DateTime? _parseDataHoraCampo(String valor) {
    final normalizado = valor.trim().replaceFirst(' ', 'T');
    return DateTime.tryParse(normalizado);
  }

  Future<void> _selecionarDataHora(TextEditingController controller) async {
    final dataHoraAtual = _parseDataHoraCampo(controller.text) ?? DateTime.now();
    final dataSelecionada = await showDatePicker(
      context: context,
      initialDate: dataHoraAtual,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (!mounted || dataSelecionada == null) {
      return;
    }

    final horaSelecionada = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: dataHoraAtual.hour,
        minute: dataHoraAtual.minute,
      ),
    );

    if (!mounted || horaSelecionada == null) {
      return;
    }

    final dataHoraSelecionada = DateTime(
      dataSelecionada.year,
      dataSelecionada.month,
      dataSelecionada.day,
      horaSelecionada.hour,
      horaSelecionada.minute,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      controller.text = _formatarDataHoraCampo(dataHoraSelecionada);
    });
  }

  void _salvar() {
    final tipoSelecionado = _tipoSelecionado;
    if (tipoSelecionado == null) {
      return;
    }

    final dataInicio = _parseDataHoraCampo(_ctrlDataInicio.text);
    final dataFinal = _parseDataHoraCampo(_ctrlDataFinal.text);
    if (dataInicio == null || dataFinal == null) {
      return;
    }

    final tarefa = Tarefa(
      id: widget.tarefa?.id ?? 0,
      descricao: _ctrlDescricao.text.trim(),
      observacao: _ctrlObservacao.text.trim(),
      dataInicio: dataInicio,
      dataFinal: dataFinal,
      tipoId: tipoSelecionado.id,
    );

    Navigator.pop(context, tarefa);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.tarefa == null ? 'Nova tarefa' : 'Editar tarefa'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _ctrlDescricao,
              decoration: const InputDecoration(
                labelText: 'Descrição',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _ctrlObservacao,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Observação',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _ctrlDataInicio,
              readOnly: true,
              onTap: () => _selecionarDataHora(_ctrlDataInicio),
              decoration: const InputDecoration(
                labelText: 'Data e hora de início',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _ctrlDataFinal,
              readOnly: true,
              onTap: () => _selecionarDataHora(_ctrlDataFinal),
              decoration: const InputDecoration(
                labelText: 'Data e hora final',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<TipoTarefa>(
              decoration: const InputDecoration(
                labelText: 'Tipo de tarefa',
                border: OutlineInputBorder(),
              ),
              items: _tiposTarefa
                  .map(
                    (tipo) => DropdownMenuItem(
                      value: tipo,
                      child: Text(tipo.nome),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _tipoSelecionado = value;
                });
              },
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _tiposTarefa.isEmpty ? null : _salvar,
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }
}