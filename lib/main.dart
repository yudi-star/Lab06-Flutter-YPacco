import 'package:flutter/material.dart';
import 'dart:math' as math;

void main() {
  runApp(PinkCalculatorApp());
}

class PinkCalculatorApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pink Calculator 🌸',
      theme: ThemeData(
        primarySwatch: Colors.pink,
        scaffoldBackgroundColor: Colors.pink[50],
        fontFamily: 'Roboto', // Fuente más elegante
      ),
      debugShowCheckedModeBanner: false,
      home: CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  @override
  _CalculatorScreenState createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> 
    with TickerProviderStateMixin {
  String display = "0";
  String operand = "";
  double firstNum = 0;
  double secondNum = 0;
  bool shouldResetDisplay = false;
  
  // Controlador de animación
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 100),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void buttonPressed(String text) {
    // Animación al presionar
    _animationController.forward().then((_) {
      _animationController.reverse();
    });

    setState(() {
      if (text == "C") {
        display = "0";
        firstNum = 0;
        secondNum = 0;
        operand = "";
        shouldResetDisplay = false;
      } else if (text == "⌫") {
        // Función de borrar un dígito
        if (display.length > 1) {
          display = display.substring(0, display.length - 1);
        } else {
          display = "0";
        }
      } else if (text == "%" || text == "√" || text == "x²") {
        // Operaciones unarias
        double num = double.parse(display);
        if (text == "%") {
          display = (num / 100).toString();
        } else if (text == "√") {
          if (num >= 0) {
            display = math.sqrt(num).toString();
          } else {
            display = "💔 Error";
          }
        } else if (text == "x²") {
          display = (num * num).toString();
        }
        shouldResetDisplay = true;
      } else if (text == "+" || text == "-" || text == "×" || text == "÷") {
        if (operand.isNotEmpty && !shouldResetDisplay) {
          // Calcular resultado intermedio
          secondNum = double.parse(display);
          _calculate();
        }
        firstNum = double.parse(display);
        operand = text;
        shouldResetDisplay = true;
      } else if (text == "=") {
        if (operand.isNotEmpty) {
          secondNum = double.parse(display);
          _calculate();
          operand = "";
        }
        shouldResetDisplay = true;
      } else if (text == ".") {
        if (!display.contains(".")) {
          display += ".";
        }
      } else {
        // Números
        if (display == "0" || shouldResetDisplay) {
          display = text;
          shouldResetDisplay = false;
        } else {
          display += text;
        }
      }
      
      // Formatear números largos
      if (display.length > 10 && display != "💔 Error") {
        double num = double.parse(display);
        display = num.toStringAsExponential(3);
      }
    });
  }

  void _calculate() {
    switch (operand) {
      case "+":
        display = (firstNum + secondNum).toString();
        break;
      case "-":
        display = (firstNum - secondNum).toString();
        break;
      case "×":
        display = (firstNum * secondNum).toString();
        break;
      case "÷":
        if (secondNum != 0) {
          display = (firstNum / secondNum).toString();
        } else {
          display = "💔 Error";
        }
        break;
    }
    
    // Formatear resultado
    if (display != "💔 Error") {
      double result = double.parse(display);
      if (result == result.roundToDouble()) {
        display = result.toInt().toString();
      } else {
        display = result.toStringAsFixed(8).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
      }
    }
  }

  Widget buildButton(String text, {
    Color? backgroundColor, 
    Color? textColor, 
    double? fontSize,
    int flex = 1
  }) {
    // Colores por defecto más elegantes
    backgroundColor ??= Colors.pink[100];
    textColor ??= Colors.pink[800];
    fontSize ??= 24;
    
    // Colores especiales para diferentes tipos de botones
    if (text == "AC") {
      backgroundColor = const Color.fromARGB(255, 239, 151, 186);
      textColor = Colors.white;
    } else if (["+", "-", "×", "÷", "="].contains(text)) {
      backgroundColor = Colors.pink[400];
      textColor = Colors.white;
    } else if (["√", "x²", "%", "⌫"].contains(text)) {
      backgroundColor = Colors.pink[300];
      textColor = Colors.white;
    }

    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: AnimatedBuilder(
          animation: _scaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: Container(
                height: 70,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: backgroundColor,
                    foregroundColor: textColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(35), // Más redondeado
                    ),
                    elevation: 6,
                    shadowColor: Colors.black.withOpacity(0.2),
                  ),
                  onPressed: () => buttonPressed(text),
                  child: Text(
                    text,
                    style: TextStyle(
                      fontSize: fontSize,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFFFDF2F8), // Rosa muy pálido
              const Color(0xFFFCE4EC), // Rosa pálido
              const Color(0xFFF8BBD9), // Rosa palo
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: <Widget>[
              // Header con título elegante
              Container(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "🎀",
                      style: TextStyle(fontSize: 28),
                    ),
                    SizedBox(width: 10),
                    Text(
                      "Calculadora",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w400,
                        color: Colors.black87,
                        letterSpacing: 1.2,
                      ),
                    ),
                    SizedBox(width: 10),
                    Text(
                      "🎀",
                      style: TextStyle(fontSize: 28),
                    ),
                  ],
                ),
              ),
              
              // Display mejorado
              Expanded(
                flex: 2,
                child: Container(
                  width: double.infinity,
                  margin: EdgeInsets.all(16),
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 15,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (operand.isNotEmpty)
                        Text(
                          "$firstNum $operand",
                          style: TextStyle(
                            fontSize: 18,
                            color: const Color(0xFFF8BBD9),
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                      SizedBox(height: 10),
                      Text(
                        display,
                        style: TextStyle(
                          fontSize: display.length > 8 ? 36 : 48,
                          fontWeight: FontWeight.w400,
                          color: Colors.black87,
                          letterSpacing: 1,
                        ),
                        textAlign: TextAlign.right,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
              
              // Botones
              Expanded(
                flex: 3,
                child: Container(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Primera fila: funciones especiales
                      Expanded(
                        child: Row(
                          children: [
                            buildButton("C"),
                            buildButton("⌫"),
                            buildButton("%"),
                            buildButton("÷"),
                          ],
                        ),
                      ),
                      // Segunda fila
                      Expanded(
                        child: Row(
                          children: [
                            buildButton("7"),
                            buildButton("8"),
                            buildButton("9"),
                            buildButton("×"),
                          ],
                        ),
                      ),
                      // Tercera fila
                      Expanded(
                        child: Row(
                          children: [
                            buildButton("4"),
                            buildButton("5"),
                            buildButton("6"),
                            buildButton("-"),
                          ],
                        ),
                      ),
                      // Cuarta fila
                      Expanded(
                        child: Row(
                          children: [
                            buildButton("1"),
                            buildButton("2"),
                            buildButton("3"),
                            buildButton("+"),
                          ],
                        ),
                      ),
                      // Quinta fila
                      Expanded(
                        child: Row(
                          children: [
                            buildButton("√"),
                            buildButton("0"),
                            buildButton("."),
                            buildButton("="),
                          ],
                        ),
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
}