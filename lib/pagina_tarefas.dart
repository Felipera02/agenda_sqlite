import 'package:agenda_sqlite/models/tarefa.dart';
import 'package:agenda_sqlite/models/tipo_tarefa.dart';
import 'package:agenda_sqlite/pagina_formulario_tarefa.dart';
import 'package:agenda_sqlite/repository/tarefa_repository.dart';
import 'package:agenda_sqlite/repository/tipo_tarefa_repository.dart';
import 'package:flutter/material.dart';

class PaginaTarefas extends StatefulWidget {
  const PaginaTarefas({super.key});

  @override
  State<PaginaTarefas> createState() => _PaginaTarefasState();
}

class _PaginaTarefasState extends State<PaginaTarefas> {
  final TarefaRepository _tarefaRepository = TarefaRepository();
  final TipoTarefaRepository _tipoTarefaRepository = TipoTarefaRepository();
  List<Tarefa> _tarefas = [];
  List<TipoTarefa> _tiposTarefa = [];

  @override
  void initState() {
    super.initState();
    _carregarTarefas();
    _carregarTipos();
  }

  Future<void> _carregarTarefas() async {
    final tarefas = await _tarefaRepository.obterTarefas();
    if (!mounted) {
      return;
    }

    setState(() {
      _tarefas = tarefas;
    });
  }

  Future<void> _carregarTipos() async {
    final tipos = await _tipoTarefaRepository.obterTiposTarefa();
    if (!mounted) {
      return;
    }

    setState(() {
      _tiposTarefa = tipos;
    });
  }

  Future<void> _abrirFormulario({Tarefa? tarefa}) async {
    final tarefaRetornada = await Navigator.push<Tarefa>(
      context,
      MaterialPageRoute(
        builder: (context) => PaginaFormularioTarefa(tarefa: tarefa),
      ),
    );

    if (tarefaRetornada != null) {
      if (tarefa == null) {
        await _tarefaRepository.criarTarefa(tarefaRetornada);
      } else {
        await _tarefaRepository.editarTarefa(tarefaRetornada);
      }

      await _carregarTarefas();
    }
  }

  Future<void> _excluirTarefa(Tarefa tarefa) async {
    await _tarefaRepository.deletarTarefa(tarefa);
    await _carregarTarefas();
  }

  String _formatarData(DateTime data) {
    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');
    final ano = data.year.toString();
    final hora = data.hour.toString().padLeft(2, '0');
    final minuto = data.minute.toString().padLeft(2, '0');
    return '$dia/$mes/$ano $hora:$minuto';
  }

  String _nomeTipoPorId(int tipoId) {
    for (final tipo in _tiposTarefa) {
      if (tipo.id == tipoId) {
        return tipo.nome;
      }
    }

    return 'Tipo não encontrado';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tarefas'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _tarefas.isEmpty
          ? const Center(
              child: Text('Nenhuma tarefa cadastrada.'),
            )
          : ListView.builder(
              itemCount: _tarefas.length,
              padding: const EdgeInsets.all(16),
              itemBuilder: (context, index) {
                final tarefa = _tarefas[index];
                final nomeTipo = _nomeTipoPorId(tarefa.tipoId);
                return Card(
                  child: ListTile(
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(tarefa.descricao),
                        ),
                        const SizedBox(width: 8),
                        Chip(
                          label: Text(nomeTipo),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    subtitle: Text(
                      'Observação: ${tarefa.observacao}\nInício: ${_formatarData(tarefa.dataInicio)}\nFinal: ${_formatarData(tarefa.dataFinal)}',
                    ),
                    isThreeLine: true,
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'editar') {
                          _abrirFormulario(tarefa: tarefa);
                        } else if (value == 'excluir') {
                          _excluirTarefa(tarefa);
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'editar',
                          child: Text('Editar'),
                        ),
                        const PopupMenuItem(
                          value: 'excluir',
                          child: Text('Excluir'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirFormulario(),
        child: const Icon(Icons.add),
      ),
    );
  }
}