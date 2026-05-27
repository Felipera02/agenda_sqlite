import 'package:agenda_sqlite/models/tipo_tarefa.dart';
import 'package:flutter/material.dart';

class PaginaFormularioTipo extends StatefulWidget {
  final TipoTarefa? tipoTarefa;

  const PaginaFormularioTipo({super.key, this.tipoTarefa});

  @override
  State<PaginaFormularioTipo> createState() => _PaginaFormularioTipoState();
}

class _PaginaFormularioTipoState extends State<PaginaFormularioTipo> {
  final TextEditingController _ctrlNome = TextEditingController();

  @override
  void initState() {
    super.initState();
    _ctrlNome.text = widget.tipoTarefa?.nome ?? '';
  }

  @override
  void dispose() {
    _ctrlNome.dispose();
    super.dispose();
  }

  void _salvar() {
    final nome = _ctrlNome.text.trim();
    if (nome.isEmpty) {
      return;
    }

    final tipoTarefa = TipoTarefa(
      id: widget.tipoTarefa?.id ?? 0,
      nome: nome,
    );

    Navigator.pop(context, tipoTarefa);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.tipoTarefa == null ? 'Novo tipo de tarefa' : 'Editar tipo de tarefa'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _ctrlNome,
              decoration: const InputDecoration(
                labelText: 'Nome',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _salvar,
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }
}