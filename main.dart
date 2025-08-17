import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  String displayText = ''; // <-- 🆕 Holds the value to display
  ScrollController _scrollController = ScrollController();


  @override
  Widget build(BuildContext context) {
    List<String> circleLabels = [
      'AC', '%', '⌫', '÷',
      '7', '8', '9', 'x',
      '4', '5', '6', '-',
      '1', '2', '3', '+',
      '00', '0', '.', '='
    ];

    return Scaffold(
      body: Stack(children: [
        Container(
          height: double.infinity,
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.brown, Colors.black],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
          ),
        ),
        Column(
          children: [
            // Display container
            Padding(
              padding: const EdgeInsets.only(top: 30, left: 12, right: 12),
              child: Container(
                height: 300,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: Colors.black, width: 2),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Align(
                    alignment: Alignment.bottomRight,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      controller: _scrollController,
                      child: Text(
                        displayText, // <-- 🆕 display updated text here
                        style: const TextStyle(
                          fontSize: 40,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding:
                const EdgeInsets.only(left: 12, right: 12, bottom: 12),
                child: GridView.count(
                  crossAxisCount: 4,
                  crossAxisSpacing: 9,
                  mainAxisSpacing: 10,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.2,
                  children: List.generate(20, (index) {
                    String label = circleLabels[index];

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          if (label == 'AC') {
                            displayText = '';
                          } else if (label == '⌫') {
                            if (displayText.isNotEmpty) {
                              displayText = displayText.substring(0, displayText.length - 1);
                            }
                          } else if (label == '=') {
                            String userInput = displayText;

                            // Replace common symbols with real math operators
                            userInput = userInput.replaceAll('x', '*');
                            userInput = userInput.replaceAll('÷', '/');

                            // Use math_expressions to evaluate the result
                            Parser p = Parser();
                            Expression exp = p.parse(userInput);
                            ContextModel cm = ContextModel();

                            // Evaluate and store result
                            double result = exp.evaluate(EvaluationType.REAL, cm);

                            // Show answer in display
                            if (result % 1 == 0) {
                              displayText = result.toInt().toString(); // Show as integer
                            } else {
                              // Show up to 8 decimal places
                              displayText = result.toStringAsFixed(8);

                              // Optional: Remove trailing zeros (e.g., 5.12000000 → 5.12)
                              displayText = double.parse(displayText).toString();
                            }
                          } else {
                            // Operator filtering logic
                            List<String> operators = ['+', '-', 'x', '÷', '%'];

                            if (operators.contains(label)) {
                              if (displayText.isEmpty){
                                if (label == '-') {
                                  displayText += '-';
                                }
                                return;
                              } // Don't allow operator as first input

                              String lastChar = displayText[displayText.length - 1];

                              if (operators.contains(lastChar)) {
                                return; // Prevent adding operator after another operator
                              }
                            }

                            displayText += label;
                          }
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
                          });

                        });
                      },

                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.brown,
                        ),
                        alignment: Alignment.center,
                        child: index == 2
                            ? const Icon(
                          Icons.subdirectory_arrow_left_sharp,
                          color: Colors.white,
                        )
                            : Text(
                          label,
                          style: const TextStyle(
                            fontSize: 25,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            )
          ],
        )
      ]),
    );
  }
}
