import 'package:flutter/material.dart';
import '../api_service.dart';
import 'editar_sensor.dart';
import 'graficos_sensor.dart';

class TelaVisualizarPontos extends StatefulWidget {
  const TelaVisualizarPontos({super.key});

  @override
  State<TelaVisualizarPontos> createState() => _TelaVisualizarPontosState();
}

class _TelaVisualizarPontosState extends State<TelaVisualizarPontos> {
  late Future<List<dynamic>> _listaSensores;

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  void _carregarDados() {
    setState(() {
      _listaSensores = ApiService.buscarPontos();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Pontos de Monitoramento")),
      body: FutureBuilder<List<dynamic>>(
        future: _listaSensores,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Erro: ${snapshot.error}"));
          }
          final lista = snapshot.data ?? [];
          
          if (lista.isEmpty) return const Center(child: Text("Nenhum ponto de monitoramento encontrado."));

          return ListView.builder(
            itemCount: lista.length,
            itemBuilder: (context, index) {
              final s = lista[index];
              final bool ativo = (s['status_operacional'] == 1);

              return Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: ListTile(
                  leading: Icon(Icons.location_on, color: ativo ? Colors.teal : Colors.grey.shade500), 
                  title: Text("Ponto ${s['id']} - ${s['localSensor'] ?? 'Local Desconhecido'}"),
                  subtitle: Text("${s['tipo']} - Status: ${ativo ? 'ATIVO' : 'INATIVO'}"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.timeline, color: Colors.indigo),
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => TelaDadosHistoricos(sensor: s)));
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.amber),
                        onPressed: () async {
                          final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => TelaModificarPonto(sensor: s))); 
                          if (result == true) _carregarDados();
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}