import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const CalculadoraApp());
}

class CalculadoraApp extends StatelessWidget {
  const CalculadoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculadora',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
      ),
      home: const CalculadoraScreen(),
    );
  }
}

class CalculadoraScreen extends StatefulWidget {
  const CalculadoraScreen({super.key});

  @override
  State<CalculadoraScreen> createState() => _CalculadoraScreenState();
}

class _CalculadoraScreenState extends State<CalculadoraScreen> {
  String display = '0';
  double? primerNumero;
  String? operador;
  bool debeReemplazarDisplay = false;
  bool operadorPresionado = false;

  void _presionarBoton(String valor) {
    setState(() {
      if (valor == 'AC' || valor == 'C') {
        display = '0';
        primerNumero = null;
        operador = null;
        debeReemplazarDisplay = false;
        operadorPresionado = false;
      } else if (valor == '±') {
        if (display != '0') {
          if (display.startsWith('-')) {
            display = display.substring(1);
          } else {
            display = '-$display';
          }
        }
      } else if (valor == '%') {
        double numero = double.parse(display);
        display = _formatearNumero(numero / 100);
      } else if (valor == '+' || valor == '-' || valor == '×' || valor == '÷') {
        if (operador != null && !operadorPresionado) {
          _calcular();
        }
        primerNumero = double.parse(display);
        operador = valor;
        debeReemplazarDisplay = true;
        operadorPresionado = true;
      } else if (valor == '=') {
        if (operador != null && primerNumero != null) {
          _calcular();
          operador = null;
          primerNumero = null;
          operadorPresionado = false;
        }
      } else if (valor == '.') {
        operadorPresionado = false;
        if (debeReemplazarDisplay) {
          display = '0.';
          debeReemplazarDisplay = false;
        } else if (!display.contains('.')) {
          display += '.';
        }
      } else {
        operadorPresionado = false;
        if (debeReemplazarDisplay || display == '0') {
          display = valor;
          debeReemplazarDisplay = false;
        } else {
          if (display.replaceAll('-', '').replaceAll('.', '').length < 9) {
            display += valor;
          }
        }
      }
    });
  }

  void _calcular() {
    if (primerNumero == null || operador == null) return;

    double segundoNumero = double.parse(display);
    double resultado = 0;

    switch (operador) {
      case '+':
        resultado = primerNumero! + segundoNumero;
        break;
      case '-':
        resultado = primerNumero! - segundoNumero;
        break;
      case '×':
        resultado = primerNumero! * segundoNumero;
        break;
      case '÷':
        if (segundoNumero != 0) {
          resultado = primerNumero! / segundoNumero;
        } else {
          display = 'Error';
          return;
        }
        break;
    }

    display = _formatearNumero(resultado);
    debeReemplazarDisplay = true;
  }

  String _formatearNumero(double numero) {
    if (numero.isInfinite || numero.isNaN) {
      return 'Error';
    }

    if (numero == numero.truncateToDouble()) {
      if (numero.abs() >= 1e9) {
        return numero.toStringAsExponential(2);
      }
      return numero.toInt().toString();
    } else {
      String resultado = numero.toString();
      if (resultado.length > 9) {
        if (numero.abs() >= 1e9 || numero.abs() < 1e-5) {
          return numero.toStringAsExponential(2);
        }
        return numero.toStringAsFixed(9 - resultado.indexOf('.'));
      }
      return resultado;
    }
  }

  Widget _construirBoton({
    required String texto,
    required Color color,
    Color colorTexto = Colors.white,
    bool esDoble = false,
  }) {
    return Expanded(
      flex: esDoble ? 2 : 1,
      child: Padding(
        padding: const EdgeInsets.all(6.0),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double height = constraints.maxHeight;

            return GestureDetector(
              onTap: () => _presionarBoton(texto),
              child: Container(
                decoration: BoxDecoration(
                  color: operador == texto && operadorPresionado
                      ? Colors.white
                      : color,
                  borderRadius: BorderRadius.circular(height / 2),
                ),
                child: Center(
                  child: Text(
                    texto,
                    style: TextStyle(
                      fontSize: height * 0.4,
                      fontWeight: FontWeight.w400,
                      color: operador == texto && operadorPresionado
                          ? color
                          : colorTexto,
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
    String botonClear = (display == '0' && primerNumero == null) ? 'AC' : 'C';
    final size = MediaQuery.of(context).size;
    final isLandscape = size.width > size.height;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: isLandscape ? 1 : 2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                alignment: Alignment.bottomRight,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.bottomRight,
                  child: Text(
                    display,
                    style: TextStyle(
                      fontSize: isLandscape ? 56 : 96,
                      fontWeight: FontWeight.w300,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                  ),
                ),
              ),
            ),
            Expanded(
              flex: isLandscape ? 3 : 3,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          _construirBoton(
                            texto: botonClear,
                            color: const Color(0xFFA5A5A5),
                            colorTexto: Colors.black,
                          ),
                          _construirBoton(
                            texto: '±',
                            color: const Color(0xFFA5A5A5),
                            colorTexto: Colors.black,
                          ),
                          _construirBoton(
                            texto: '%',
                            color: const Color(0xFFA5A5A5),
                            colorTexto: Colors.black,
                          ),
                          _construirBoton(
                            texto: '÷',
                            color: const Color(0xFFFF9F0A),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          _construirBoton(
                            texto: '7',
                            color: const Color(0xFF333333),
                          ),
                          _construirBoton(
                            texto: '8',
                            color: const Color(0xFF333333),
                          ),
                          _construirBoton(
                            texto: '9',
                            color: const Color(0xFF333333),
                          ),
                          _construirBoton(
                            texto: '×',
                            color: const Color(0xFFFF9F0A),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          _construirBoton(
                            texto: '4',
                            color: const Color(0xFF333333),
                          ),
                          _construirBoton(
                            texto: '5',
                            color: const Color(0xFF333333),
                          ),
                          _construirBoton(
                            texto: '6',
                            color: const Color(0xFF333333),
                          ),
                          _construirBoton(
                            texto: '-',
                            color: const Color(0xFFFF9F0A),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          _construirBoton(
                            texto: '1',
                            color: const Color(0xFF333333),
                          ),
                          _construirBoton(
                            texto: '2',
                            color: const Color(0xFF333333),
                          ),
                          _construirBoton(
                            texto: '3',
                            color: const Color(0xFF333333),
                          ),
                          _construirBoton(
                            texto: '+',
                            color: const Color(0xFFFF9F0A),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          _construirBoton(
                            texto: '0',
                            color: const Color(0xFF333333),
                            esDoble: true,
                          ),
                          _construirBoton(
                            texto: '.',
                            color: const Color(0xFF333333),
                          ),
                          _construirBoton(
                            texto: '=',
                            color: const Color(0xFFFF9F0A),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: isLandscape ? 4 : 8),
          ],
        ),
      ),
    );
  }
}
