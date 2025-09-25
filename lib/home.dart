import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _moneyVal = TextEditingController();

  // Get this from API later.
  List<String> currencies = [];
  double todayEURVal = 0;

  Map<String, double> ratesToday = {};

  String? cur1;
  String? cur2;

  Future<void> getCurrenciesFromServer() async {
    // var apiUrl = "https://cdn.jsdelivr.net/npm/@fawazahmed0/currency-api@latest/v1/currencies.json";

    var url = Uri.https(
      'cdn.jsdelivr.net',
      'npm/@fawazahmed0/currency-api@latest/v1/currencies.json',
    );
    var response = await http.get(url);
    Map<String, dynamic> mapValue = jsonDecode(response.body);
    currencies.clear();
    mapValue.forEach((key, value) {
      currencies.add(key);
    });

    if (currencies.contains('eur')) {
      currencies.remove('eur');
      currencies.insert(0, 'eur');
    }
    setState(() {});
  }

  Future<void> getTodayValueInEUR() async {
    // var apiUrl = "https://cdn.jsdelivr.net/npm/@fawazahmed0/currency-api@latest/v1/currencies.json";

    var url = Uri.https(
      'cdn.jsdelivr.net',
      'npm/@fawazahmed0/currency-api@latest/v1/currencies/eur.json',
    );
    var response = await http.get(url);

    Map<String, dynamic> mapValue = jsonDecode(response.body);

    ratesToday.clear();

    if (mapValue.containsKey("eur")) {
      final eurMap = Map<String, dynamic>.from(mapValue["eur"]);

      eurMap.forEach((key, value) {
        // rates update
        double r = 0.0;
        if (value is num) {
          r = value.toDouble();
        } else {
          r = double.tryParse(value.toString()) ?? 0.0;
        }
        ratesToday[key] = r;
      });
      ratesToday['eur'] = 1.0;
      todayEURVal = 1.0;
    }

    setState(() {});
  }

  // conversion
  double _convertCurreny({
    required String cur1,
    required String cur2,
    required String amount,
  }) {
    // calls getTodayValueInEUR - base on CUR\

    final double? amountToday = double.tryParse(amount);
    if (amountToday == null) return 0.0;

    final double? cur1Rate = ratesToday[cur1];
    final double? cur2Rate = ratesToday[cur2];

    if (cur1Rate == null || cur2Rate == null || cur1Rate == 0.0) {
      return 0.0;
    }

    return amountToday * (cur2Rate / cur1Rate);
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getCurrenciesFromServer();
    getTodayValueInEUR();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Text("Currency Convertor"),

              // input box
              TextFormField(controller: _moneyVal),

              // dropdown  - cur 1
              DropdownButton(
                hint: Text('Please choose currency - 1'),
                value: cur1,

                onChanged: (newValue) {
                  setState(() {
                    cur1 = newValue.toString();
                  });
                },
                items: currencies.map((currency) {
                  return DropdownMenuItem(
                    value: currency,
                    child: Text(currency),
                  );
                }).toList(),
              ),

              // dropdown - cur 2
              DropdownButton(
                hint: Text('Please choose currency - 2'),
                value: cur2,
                onChanged: (newValue) {
                  setState(() {
                    cur2 = newValue.toString();
                  });
                },
                items: currencies.map((currency) {
                  return DropdownMenuItem(
                    value: currency,
                    child: Text(currency),
                  );
                }).toList(),
              ),

              // btn
              ElevatedButton(
                onPressed: () {
                  final covertedAmount = _convertCurreny(
                    cur1: cur1 ?? "",
                    cur2: cur2 ?? "",
                    amount: _moneyVal.text,
                  );

                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: Text('Converted Amount'),
                      content: Text(
                        covertedAmount == 0.0
                            ? "Conversion failed (missing rate or invalid input)"
                            : "${_moneyVal.text} ${cur1?.toUpperCase()} = ${covertedAmount.toStringAsFixed(4)} ${cur2?.toUpperCase()}",
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text('OK'),
                        ),
                      ],
                    ),
                  );
                },
                child: Text("Convert"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
