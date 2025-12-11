import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';
import 'package:intl/intl.dart';
import '../api_service.dart';

class TelaDadosHistoricos extends StatefulWidget {
  final Map<String, dynamic> sensor;
  const TelaDadosHistoricos({super.key, required this.sensor});

  @override
  State<TelaDadosHistoricos> createState() => _TelaDadosHistoricosState();
}

class _TelaDadosHistoricosState extends State<TelaDadosHistoricos> {
  DateTime dataInicial = DateTime.now().subtract(const Duration(hours: 10));
  DateTime dataFinal = DateTime.now();
  List<dynamic> dados = [];
  bool carregando = false;

  @override
  void initState() {
    super.initState();
    _buscarDados();
  }

  Future<void> _buscarDados() async {
    setState(() => carregando = true);
    try {
      final formato = DateFormat("yyyy-MM-dd'T'HH:mm:ss");
      final res = await ApiService.obterLeituras(
        widget.sensor['id'],
        formato.format(dataInicial),
        formato.format(dataFinal),
      );
      setState(() => dados = res);
    } catch (e) {
      debugPrint("Erro ao buscar dados históricos: $e");
    }
    setState(() => carregando = false);
  }

  Future<void> _pickDate(bool isInicial) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isInicial ? dataInicial : dataFinal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isInicial) {
          dataInicial = picked;
        } else {
          dataFinal = picked;
        }
      });
      _buscarDados();
    }
  }

  @override
  Widget build(BuildContext context) {
    double ultimaLeitura = dados.isNotEmpty ? dados.last['valor'] : 0.0;

    return Scaffold(
      appBar: AppBar(title: Text("Histórico: ${widget.sensor['localSensor']}")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: OutlinedButton(onPressed: () => _pickDate(true), child: Text("Início: ${DateFormat('dd/MM HH:mm').format(dataInicial)}"))),
                const SizedBox(width: 10),
                Expanded(child: OutlinedButton(onPressed: () => _pickDate(false), child: Text("Fim: ${DateFormat('dd/MM HH:mm').format(dataFinal)}"))),
                IconButton(icon: const Icon(Icons.refresh, color: Colors.deepPurple), onPressed: _buscarDados),
              ],
            ),
            
            const SizedBox(height: 20),
            if (carregando) const CircularProgressIndicator(),

            if (!carregando && dados.isNotEmpty) ...[
              const Text("Leitura Atual", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              SizedBox(
                height: 200,
                child: SfRadialGauge(
                  axes: [
                    RadialAxis(
                      minimum: 0, maximum: 50,
                      ranges: [
                        GaugeRange(startValue: 0, endValue: 20, color: Colors.indigo),
                        GaugeRange(startValue: 20, endValue: 30, color: Colors.teal),
                        GaugeRange(startValue: 30, endValue: 50, color: Colors.deepOrange),
                      ],
                      pointers: [NeedlePointer(value: ultimaLeitura, enableAnimation: true)],
                      annotations: [GaugeAnnotation(widget: Text("${ultimaLeitura.toStringAsFixed(1)} °C", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), angle: 90, positionFactor: 0.5)],
                    )
                  ],
                ),
              ),

              const Divider(),
              const Text("Tendência de Leituras", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 20),
              
              SizedBox(
                height: 300,
                child: LineChart(
                  LineChartData(
                    borderData: FlBorderData(show: true),
                    titlesData: const FlTitlesData(
                      rightTitles: AxisTitles(sideTitles: SideTitles(showTitle: false)),
                      topTitles: AxisTitles(sideTitles: SideTitles(showTitle: false)),
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        spots: dados.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value['valor'])).toList(),
                        isCurved: true,
                        color: Colors.indigo,
                        barWidth: 4,
                        dotData: const FlDotData(show: false),
                        belowBarData: BarAreaData(show: true, color: Colors.indigo.withOpacity(0.3)),
                      )
                    ],
                  ),
                ),
              ),
            ] else if (!carregando)
              const Center(child: Text("Nenhum dado disponível no período selecionado.")),
          ],
        ),
      ),
    );
  }
}