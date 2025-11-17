import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class PriceComparisonScreen extends StatefulWidget {
  final List<Map<String, dynamic>> misIngredientes;

  const PriceComparisonScreen({Key? key, required this.misIngredientes}) : super(key: key);

  @override
  State<PriceComparisonScreen> createState() => _PriceComparisonScreenState();
}

class _PriceComparisonScreenState extends State<PriceComparisonScreen> {
  // Precios de referencia de supermercados chilenos (en CLP)
  final Map<String, double> preciosReferencia = {
    'Arroz': 1631.48,  // 1kg
    'Pollo': 5686.59,  // 1kg (pechuga)
    'Tomate': 1612.62, // 1kg
    'Cebolla': 1424.01, // 1kg
    'Papas': 1357.99,  // 1kg (patatas)
    'Aceite': 2500.0,  // Estimado para 1L
    'Sal': 800.0,      // Estimado para 1kg
    'Azúcar': 1200.0,  // Estimado para 1kg
    'Harina': 1000.0,  // Estimado para 1kg
    'Leche': 1112.80,  // 1 litro
    'Huevos': 283.0,   // por unidad (3394.98/12)
    'Pan': 1442.87,    // 1kg
    'Coca Cola': 1500.0, // Estimado para 1L bebida
    'Agua': 1131.66,   // 1.5L -> aprox 754 por litro
    'Cerveza': 1376.85, // 0.5L -> aprox 2753 por litro
  };

  List<Map<String, dynamic>> get ingredientesConComparacion {
    return widget.misIngredientes.where((ing) {
      final nombre = ing['nombre'] as String;
      return preciosReferencia.containsKey(nombre);
    }).map((ing) {
      final nombre = ing['nombre'] as String;
      final miPrecio = (ing['precio'] as num).toDouble();
      final precioMercado = preciosReferencia[nombre]!;
      final diferencia = miPrecio - precioMercado;
      final porcentaje = ((diferencia / precioMercado) * 100);
      
      return {
        'nombre': nombre,
        'miPrecio': miPrecio,
        'precioMercado': precioMercado,
        'diferencia': diferencia,
        'porcentaje': porcentaje,
        'unidad': ing['unidad'] ?? 'kg',
      };
    }).toList();
  }

  String _formatPesos(double precio) {
    return '\$${precio.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    )}';
  }

  @override
  Widget build(BuildContext context) {
    final comparaciones = ingredientesConComparacion;
    final totalMiPrecio = comparaciones.fold<double>(0, (sum, item) => sum + item['miPrecio']);
    final totalMercado = comparaciones.fold<double>(0, (sum, item) => sum + item['precioMercado']);
    final ahorroTotal = totalMiPrecio - totalMercado;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Comparación de Precios',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFFD32F2F),
        elevation: 2,
      ),
      body: Stack(
        children: [
          comparaciones.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.analytics_outlined, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No hay ingredientes para comparar',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Agrega ingredientes que coincidan con los del mercado',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tarjeta de resumen
                  Card(
                    elevation: 4,
                    color: ahorroTotal <= 0 ? Colors.green.shade50 : Colors.orange.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Column(
                                children: [
                                  const Text(
                                    'Mis Precios',
                                    style: TextStyle(fontSize: 14, color: Colors.grey),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _formatPesos(totalMiPrecio),
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFFD32F2F),
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                children: [
                                  const Text(
                                    'Mercado',
                                    style: TextStyle(fontSize: 14, color: Colors.grey),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _formatPesos(totalMercado),
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blue,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const Divider(height: 32),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                ahorroTotal <= 0 ? Icons.arrow_downward : Icons.arrow_upward,
                                color: ahorroTotal <= 0 ? Colors.green : Colors.orange,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                ahorroTotal <= 0 ? 'Ahorro' : 'Diferencia',
                                style: const TextStyle(fontSize: 16),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _formatPesos(ahorroTotal.abs()),
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: ahorroTotal <= 0 ? Colors.green : Colors.orange,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Gráfico de barras
                  const Text(
                    'Comparación por Ingrediente',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: SizedBox(
                        height: 300,
                        child: BarChart(
                          BarChartData(
                            alignment: BarChartAlignment.spaceAround,
                            maxY: comparaciones.map((e) => e['miPrecio'] > e['precioMercado'] ? e['miPrecio'] : e['precioMercado']).reduce((a, b) => a > b ? a : b) * 1.2,
                            barTouchData: BarTouchData(enabled: true),
                            titlesData: FlTitlesData(
                              show: true,
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (value, meta) {
                                    if (value.toInt() >= 0 && value.toInt() < comparaciones.length) {
                                      final nombre = comparaciones[value.toInt()]['nombre'];
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 8),
                                        child: Text(
                                          nombre.length > 8 ? '${nombre.substring(0, 8)}...' : nombre,
                                          style: const TextStyle(fontSize: 10),
                                        ),
                                      );
                                    }
                                    return const Text('');
                                  },
                                ),
                              ),
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 60,
                                  getTitlesWidget: (value, meta) {
                                    return Text(
                                      '\$${(value / 1000).toStringAsFixed(1)}k',
                                      style: const TextStyle(fontSize: 10),
                                    );
                                  },
                                ),
                              ),
                              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            ),
                            borderData: FlBorderData(show: false),
                            barGroups: comparaciones.asMap().entries.map((entry) {
                              final index = entry.key;
                              final item = entry.value;
                              return BarChartGroupData(
                                x: index,
                                barRods: [
                                  BarChartRodData(
                                    toY: item['miPrecio'],
                                    color: const Color(0xFFD32F2F),
                                    width: 12,
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(6),
                                      topRight: Radius.circular(6),
                                    ),
                                  ),
                                  BarChartRodData(
                                    toY: item['precioMercado'],
                                    color: Colors.blue,
                                    width: 12,
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(6),
                                      topRight: Radius.circular(6),
                                    ),
                                  ),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Leyenda
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 16,
                        height: 16,
                        color: const Color(0xFFD32F2F),
                      ),
                      const SizedBox(width: 8),
                      const Text('Mis Precios'),
                      const SizedBox(width: 24),
                      Container(
                        width: 16,
                        height: 16,
                        color: Colors.blue,
                      ),
                      const SizedBox(width: 8),
                      const Text('Precio Mercado'),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Lista detallada
                  const Text(
                    'Detalle de Comparaciones',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  ...comparaciones.map((item) => Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    elevation: 2,
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: item['diferencia'] <= 0 ? Colors.green : Colors.orange,
                        child: Icon(
                          item['diferencia'] <= 0 ? Icons.trending_down : Icons.trending_up,
                          color: Colors.white,
                        ),
                      ),
                      title: Text(
                        item['nombre'],
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text('Tu precio: ${_formatPesos(item['miPrecio'])}/${item['unidad']}'),
                          Text('Mercado: ${_formatPesos(item['precioMercado'])}/${item['unidad']}'),
                          const SizedBox(height: 4),
                          Text(
                            '${item['diferencia'] <= 0 ? 'Ahorras' : 'Pagas más'}: ${_formatPesos(item['diferencia'].abs())} (${item['porcentaje'].abs().toStringAsFixed(1)}%)',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: item['diferencia'] <= 0 ? Colors.green : Colors.orange,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )).toList(),

                  const SizedBox(height: 16),

                  // Nota informativa
                  Card(
                    color: Colors.blue.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.info_outline, color: Colors.blue.shade700),
                              const SizedBox(width: 8),
                              const Text(
                                'Información de Precios',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Los precios de referencia provienen de preciosmundi.com (Mayo 2025) y representan promedios de supermercados en Chile. Los precios reales pueden variar según la ubicación y el establecimiento.',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          // Número de página
          Positioned(
            top: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Text(
                'Página 7',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFD32F2F),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
