import 'package:agenda_sqlite/models/tipo_tarefa.dart';
import 'package:agenda_sqlite/pagina_formulario_tipo.dart';
import 'package:agenda_sqlite/repository/tipo_tarefa_repository.dart';
import 'package:flutter/material.dart';

class PaginaTipos extends StatefulWidget {
  const PaginaTipos({super.key});

  @override
  State<PaginaTipos> createState() => _PaginaTiposState();
}

class _PaginaTiposState extends State<PaginaTipos> {
  final TipoTarefaRepository _tipoTarefaRepository = TipoTarefaRepository();
  List<TipoTarefa> _tiposTarefa = [];

  @override
  void initState() {
    super.initState();
    _carregarTipos();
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

  Future<void> _abrirFormulario({TipoTarefa? tipoTarefa}) async {
    final tipoRetornado = await Navigator.push<TipoTarefa>(
      context,
      MaterialPageRoute(
        builder: (context) => PaginaFormularioTipo(tipoTarefa: tipoTarefa),
      ),
    );

    if (tipoRetornado != null) {
      if (tipoTarefa == null) {
        await _tipoTarefaRepository.criarTipoTarefa(tipoRetornado);
      } else {
        await _tipoTarefaRepository.editarTipoTarefa(tipoRetornado);
      }

      await _carregarTipos();
    }
  }

  Future<void> _excluirTipo(TipoTarefa tipoTarefa) async {
    await _tipoTarefaRepository.deletarTipoTarefa(tipoTarefa);
    await _carregarTipos();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tipos de tarefa'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _tiposTarefa.isEmpty
          ? const Center(
              child: Text('Nenhum tipo de tarefa cadastrado.'),
            )
          : ListView.builder(
              itemCount: _tiposTarefa.length,
              padding: const EdgeInsets.all(16),
              itemBuilder: (context, index) {
                final tipo = _tiposTarefa[index];
                return Card(
                  child: ListTile(
                    title: Text(tipo.nome),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'editar') {
                          _abrirFormulario(tipoTarefa: tipo);
                        } else if (value == 'excluir') {
                          _excluirTipo(tipo);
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