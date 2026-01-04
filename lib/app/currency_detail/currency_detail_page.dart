import 'package:flutter/material.dart';

class CurrencyDetailPage extends StatefulWidget {
  const CurrencyDetailPage({super.key, required this.arguments});

  final Map<String, dynamic> arguments;

  @override
  State<CurrencyDetailPage> createState() => _CurrencyDetailPageState();
}

class _CurrencyDetailPageState extends State<CurrencyDetailPage> {
  @override
  Widget build(BuildContext context) {
    final String currencyId = widget.arguments['currencyId'] ?? '';
    final String currencyName = widget.arguments['currencyName'] ?? '';
    final String currencySymbol = widget.arguments['currencySymbol'] ?? '';
    final double currencyValue = (widget.arguments['currencyValue'] as num?)?.toDouble() ?? 0.0;
    final double currencyPreviousValue = (widget.arguments['currencyPreviousValue'] as num?)?.toDouble() ?? 0.0;
    final int currencyNominal = (widget.arguments['currencyNominal'] as int?) ?? 1;

    final change = currencyValue - currencyPreviousValue;
    final changePercent = currencyPreviousValue != 0
        ? (change / currencyPreviousValue) * 100
        : 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(currencyName),
        surfaceTintColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text(
                        currencySymbol,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        currencyName,
                        style: const TextStyle(
                          fontSize: 18,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '${(currencyValue / currencyNominal).toStringAsFixed(4)} ₽',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'за $currencyNominal ${_getNominalWord(currencyNominal)}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Изменение курса',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Текущий курс:'),
                          Text(
                            '${currencyValue.toStringAsFixed(4)} ₽',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Предыдущий курс:'),
                          Text(
                            '${currencyPreviousValue.toStringAsFixed(4)} ₽',
                            style: const TextStyle(
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Изменение:'),
                          Text(
                            '${change >= 0 ? '+' : ''}${change.toStringAsFixed(4)} ₽',
                            style: TextStyle(
                              color: change > 0
                                  ? Colors.green
                                  : change < 0
                                      ? Colors.red
                                      : Colors.grey,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Изменение в %:'),
                          Text(
                            '${changePercent >= 0 ? '+' : ''}${changePercent.toStringAsFixed(2)}%',
                            style: TextStyle(
                              color: changePercent > 0
                                  ? Colors.green
                                  : changePercent < 0
                                      ? Colors.red
                                      : Colors.grey,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Информация',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Код валюты:'),
                          Text(
                            currencyId,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Символ:'),
                          Text(
                            currencySymbol,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Номинал:'),
                          Text(
                            '$currencyNominal ${_getNominalWord(currencyNominal)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getNominalWord(int nominal) {
    if (nominal % 10 == 1 && nominal % 100 != 11) {
      return 'единица';
    } else if (nominal % 10 >= 2 &&
        nominal % 10 <= 4 &&
        (nominal % 100 < 10 || nominal % 100 >= 20)) {
      return 'единицы';
    } else {
      return 'единиц';
    }
  }
}