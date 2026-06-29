import 'package:flutter/material.dart';

void main() {
  runApp(const CalculadoraApp());
}

class CalculadoraApp extends StatelessWidget {
  const CalculadoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xff17171c),
      ),
      home: const CalculadoraHome(),
    );
  }
}

class CalculadoraHome extends StatefulWidget {
  const CalculadoraHome({super.key});

  @override
  State<CalculadoraHome> createState() => _CalculadoraHomeState();
}

class _CalculadoraHomeState extends State<CalculadoraHome> {
  String _input = '';
  String _resultado = '0';

  void _presionarBoton(String texto) {
    setState(() {
      if (texto == 'C') {
        _input = '';
        _resultado = '0';
      } else if (texto == '=') {
        if (_input.isEmpty) return;
        try {
          _resultado = _calcularResultado(_input);
        } catch (e) {
          _resultado = 'Error';
        }
      } else {
        // Si tocás un número justo después de un resultado, limpia la pantalla para empezar de cero
        if (_resultado != '0' && _input.isEmpty) {
          _resultado = '0';
        }
        _input += texto;
      }
    });
  }

  // Parser matemático nativo e inteligente para operaciones estándar sin librerías externas
  String _calcularResultado(String expresion) {
    try {
      // 1. Separar números y operadores usando expresiones regulares
      final nRegex = RegExp(r'(\d+\.?\d*)|([+\-*/])');
      final matches = nRegex.allMatches(expresion);

      List<dynamic> tokens = [];
      for (var match in matches) {
        final token = match.group(0)!;
        if (_esOperador(token)) {
          tokens.add(token);
        } else {
          tokens.add(double.parse(token));
        }
      }

      if (tokens.isEmpty) return "0";

      // 2. Primera pasada: Resolver Multiplicaciones y Divisiones (Precedencia de operadores)
      int i = 0;
      while (i < tokens.length) {
        if (tokens[i] == '*' || tokens[i] == '/') {
          double izq = tokens[i - 1];
          double der = tokens[i + 1];
          double res = tokens[i] == '*' ? izq * der : izq / der;

          tokens[i - 1] = res;
          tokens.removeAt(i); // Remueve operador
          tokens.removeAt(i); // Remueve operando derecho
          i--; // Ajusta el índice tras remover elementos
        } else {
          i++;
        }
      }

      // 3. Segunda pasada: Resolver Sumas y Restas
      double resultadoFinal = tokens[0] is double ? tokens[0] : 0.0;
      i = 1;
      while (i < tokens.length) {
        final op = tokens[i];
        final double der = tokens[i + 1];
        if (op == '+') resultadoFinal += der;
        if (op == '-') resultadoFinal -= der;
        i += 2;
      }

      // 4. Formatear la salida (si termina en .0, removerlo para que sea entero)
      if (resultadoFinal % 1 == 0) {
        return resultadoFinal.toInt().toString();
      } else {
        return resultadoFinal.toStringAsFixed(
          2,
        ); // Limita a 2 decimales para que no rompa el diseño compacto
      }
    } catch (e) {
      return "Error";
    }
  }

  @override
  Widget build(BuildContext context) {
    final botones = [
      'C',
      '(',
      ')',
      '/',
      '7',
      '8',
      '9',
      '*',
      '4',
      '5',
      '6',
      '-',
      '1',
      '2',
      '3',
      '+',
      '0',
      '.',
      '',
      '=',
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 2,
              child: Container(
                alignment: Alignment.bottomRight,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 16,
                ),
                child: SingleChildScrollView(
                  reverse: true,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _input.isEmpty ? ' ' : _input,
                        style: const TextStyle(
                          fontSize: 28,
                          color: Colors.grey,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _resultado,
                        style: const TextStyle(
                          fontSize: 44,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Divider(color: Colors.white10, height: 1),
            Expanded(
              flex: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 20,
                ),
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: botones.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 1.1,
                  ),
                  itemBuilder: (context, index) {
                    final boton = botones[index];
                    if (boton.isEmpty) return const SizedBox.shrink();

                    return ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _obtenerColorBoton(boton),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: const CircleBorder(),
                        padding: EdgeInsets.zero,
                      ),
                      onPressed: () => _presionarBoton(boton),
                      child: Text(
                        boton,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w500,
                          color: _esOperador(boton) || boton == 'C'
                              ? Colors.cyanAccent
                              : Colors.white,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _esOperador(String x) {
    return x == '/' || x == '*' || x == '-' || x == '+' || x == '=';
  }

  Color _obtenerColorBoton(String boton) {
    if (boton == '=') {
      return const Color(0xff00adb5);
    }
    if (_esOperador(boton) || boton == 'C' || boton == '(' || boton == ')') {
      return const Color(0xff2d2d34);
    }
    return const Color(0xff212124);
  }
}
