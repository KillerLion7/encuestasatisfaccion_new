import 'dart:io';
import 'dart:typed_data';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static const Color fondoClaro = Color(0xFFF4F6F5);
  static const Color verdeAppBar = Color(0xFF1F3A2E);
  static const Color textoOscuro = Color(0xFF1E1E1E);
  static const Color rojoError = Color(0xFFD32F2F);
  static const Color verdeExito = Color(0xFF388E3C);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: fondoClaro,
        appBarTheme: const AppBarTheme(
          backgroundColor: verdeAppBar,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: verdeAppBar.withOpacity(0.3)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: verdeAppBar, width: 2),
          ),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

// ================= SPLASH =================
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 2));
    _anim = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _controller.forward();

    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MenuPrincipal()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyApp.fondoClaro,
      body: Center(
        child: FadeTransition(
          opacity: _anim,
          child: ScaleTransition(
            scale: _anim,
            child: Image.asset(
              'assets/logo.png',
              width: 180,
            ),
          ),
        ),
      ),
    );
  }
}

// ================= MENÚ PRINCIPAL =================
class MenuPrincipal extends StatelessWidget {
  const MenuPrincipal({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Menú Principal'),
        actions: [
          // Botón para gestión de personas (solo para administrador)
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            itemBuilder: (context) => [
              const PopupMenuItem<String>(
                value: 'config',
                child: Row(
                  children: [
                    Icon(Icons.settings, color: Colors.blueGrey),
                    SizedBox(width: 10),
                    Text('Configuración (Admin)'),
                  ],
                ),
              ),
            ],
            onSelected: (value) {
              if (value == 'config') {
                // Mostrar contraseña o verificación antes de entrar, creo que no funciona bien
                _mostrarAccesoAdmin(context);
              }
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/logo.png',
              height: 150,
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: 280,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const EncuestaScreen()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: MyApp.verdeAppBar,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.assignment_turned_in, size: 28),
                    SizedBox(width: 15),
                    Text(
                      'INICIAR ENCUESTA',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'Bienvenido al sistema de encuestas de satisfacción',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: MyApp.textoOscuro,
                ),
              ),
            ),
            const SizedBox(height: 30),
            const Text(
              'Versión 1.0',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _mostrarAccesoAdmin(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Acceso de Administrador'),
        content: const Text('Esta función es solo para personal autorizado.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const GestionPersonasScreen()),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: MyApp.verdeAppBar,
            ),
            child: const Text('Acceder'),
          ),
        ],
      ),
    );
  }
}

// ================= GESTIÓN DE PERSONAS =================
class GestionPersonasScreen extends StatefulWidget {
  const GestionPersonasScreen({super.key});

  @override
  State<GestionPersonasScreen> createState() => _GestionPersonasScreenState();
}

class _GestionPersonasScreenState extends State<GestionPersonasScreen> {
  late List<String> personas = [];
  final TextEditingController _nombreController = TextEditingController();
  int? _indiceEditando;

  @override
  void initState() {
    super.initState();
    _cargarPersonas();
  }

  Future<void> _cargarPersonas() async {
    final prefs = await SharedPreferences.getInstance();
    final personasGuardadas = prefs.getStringList('personas_evaluar');

    setState(() {
      if (personasGuardadas != null && personasGuardadas.isNotEmpty) {
        personas = personasGuardadas;
      } else {
        // Datos iniciales por defecto
        personas = [
          'Doctor principal',
          'Doctor secundario',
          'Psicologo',
          'Enfermera 1',
          'Enfermera 2',
        ];
        _guardarPersonas();
      }
    });
  }

  Future<void> _guardarPersonas() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('personas_evaluar', personas);
  }

  void _agregarPersona() {
    if (_nombreController.text.trim().isEmpty) {
      _mostrarMensaje('Por favor ingresa un nombre', MyApp.rojoError);
      return;
    }

    final nombre = _nombreController.text.trim();

    if (personas.contains(nombre)) {
      _mostrarMensaje('Esta persona ya existe', MyApp.rojoError);
      return;
    }

    setState(() {
      if (_indiceEditando != null) {
        // Editar persona existente
        personas[_indiceEditando!] = nombre;
        _indiceEditando = null;
        _mostrarMensaje('Persona actualizada', MyApp.verdeExito);
      } else {
        // Agregar nueva persona
        personas.add(nombre);
        _mostrarMensaje('Persona agregada', MyApp.verdeExito);
      }
      _guardarPersonas();
      _nombreController.clear();
    });
  }

  void _editarPersona(int index) {
    setState(() {
      _indiceEditando = index;
      _nombreController.text = personas[index];
    });
  }

  void _eliminarPersona(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text('¿Estás seguro de eliminar a "${personas[index]}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                final nombreEliminado = personas[index];
                personas.removeAt(index);
                _guardarPersonas();
                Navigator.pop(context);
                _mostrarMensaje('$nombreEliminado eliminado', MyApp.rojoError);
                if (_indiceEditando == index) {
                  _indiceEditando = null;
                  _nombreController.clear();
                }
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: MyApp.rojoError,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _mostrarMensaje(String mensaje, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _restablecerValoresPorDefecto() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restablecer valores'),
        content: const Text('¿Restablecer a los valores por defecto? Se perderán las personas actuales.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                personas = [
                  'Doctor principal',
                  'Doctor secundario',
                  'Enfermera 1',
                  'Enfermera 2',
                  'Enfermera 3',
                ];
                _guardarPersonas();
                _indiceEditando = null;
                _nombreController.clear();
                Navigator.pop(context);
                _mostrarMensaje('Valores restablecidos', MyApp.verdeExito);
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: MyApp.verdeAppBar,
            ),
            child: const Text('Restablecer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_indiceEditando != null ? 'Editar Persona' : 'Configurar Personas'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const MenuPrincipal()),
          ),
        ),
        actions: [
          IconButton(
            onPressed: _restablecerValoresPorDefecto,
            icon: const Icon(Icons.restore),
            tooltip: 'Restablecer valores por defecto',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      _indiceEditando != null ? 'Editando Persona' : 'Agregar Nueva Persona',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: MyApp.textoOscuro,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _nombreController,
                      decoration: const InputDecoration(
                        labelText: 'Nombre de la persona',
                        hintText: 'Ej: Dr. Juan Pérez',
                        prefixIcon: Icon(Icons.person),
                      ),
                      onSubmitted: (_) => _agregarPersona(),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _agregarPersona,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _indiceEditando != null
                                  ? Colors.orange
                                  : MyApp.verdeAppBar,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(_indiceEditando != null
                                    ? Icons.edit
                                    : Icons.add),
                                const SizedBox(width: 8),
                                Text(_indiceEditando != null
                                    ? 'Actualizar'
                                    : 'Agregar'),
                              ],
                            ),
                          ),
                        ),
                        if (_indiceEditando != null) ...[
                          const SizedBox(width: 10),
                          ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _indiceEditando = null;
                                _nombreController.clear();
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.cancel),
                                SizedBox(width: 8),
                                Text('Cancelar'),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: personas.isEmpty
                  ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.people_outline, size: 60, color: Colors.grey),
                    SizedBox(height: 16),
                    Text(
                      'No hay personas registradas',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              )
                  : ListView.builder(
                itemCount: personas.length,
                itemBuilder: (context, index) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: MyApp.verdeAppBar.withOpacity(0.2),
                        child: Icon(
                          Icons.person,
                          color: MyApp.verdeAppBar,
                        ),
                      ),
                      title: Text(
                        personas[index],
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      subtitle: Text('Persona #${index + 1}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () => _editarPersona(index),
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            tooltip: 'Editar',
                          ),
                          IconButton(
                            onPressed: () => _eliminarPersona(index),
                            icon: const Icon(Icons.delete, color: MyApp.rojoError),
                            tooltip: 'Eliminar',
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: MyApp.verdeAppBar.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total de personas:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: MyApp.textoOscuro,
                    ),
                  ),
                  Text(
                    '${personas.length}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: MyApp.verdeAppBar,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ================= ENCUESTA =================
class EncuestaScreen extends StatefulWidget {
  const EncuestaScreen({super.key});

  @override
  State<EncuestaScreen> createState() => _EncuestaScreenState();
}

class _EncuestaScreenState extends State<EncuestaScreen> {
  int currentQuestion = 0;
  List<String> personas = [];
  String personaSeleccionada = '';

  final List<String> questions = [
    "¿Por quién fue atendido?",
    "¿Cómo califica la recepción por parte del personal?",
    "¿Cómo califica el trato del personal durante la consulta?",
    "¿Cómo califica la atención y escucha del médico?",
    "¿Cómo califica la claridad de la información?",
    "¿Cómo califica su confianza en el diagnóstico?",
    "¿Cómo califica la rapidez de la atención?",
    "¿Cómo califica la comodidad del consultorio?",
    "¿Cómo califica su satisfacción general?"
  ];

  final List<Icon> caritas = const [
    Icon(Icons.sentiment_very_dissatisfied, size: 50, color: Colors.red),
    Icon(Icons.sentiment_dissatisfied, size: 50, color: Colors.orange),
    Icon(Icons.sentiment_neutral, size: 50, color: Colors.amber),
    Icon(Icons.sentiment_satisfied, size: 50, color: Colors.lightGreen),
    Icon(Icons.sentiment_very_satisfied, size: 50, color: Colors.green),
  ];

  final List<int> respuestas = List.filled(8, 0);

  @override
  void initState() {
    super.initState();
    _cargarPersonas();
  }

  Future<void> _cargarPersonas() async {
    final prefs = await SharedPreferences.getInstance();
    final personasGuardadas = prefs.getStringList('personas_evaluar');

    setState(() {
      if (personasGuardadas != null && personasGuardadas.isNotEmpty) {
        personas = personasGuardadas;
      } else {
        // Si no hay personas configuradas, usar valores por defecto
        personas = [
          'Doctor principal',
          'Doctor secundario',
          'Enfermera 1',
          'Enfermera 2',
          'Enfermera 3',
        ];
      }
    });
  }

  String clasificacionTexto(int valor) {
    switch (valor) {
      case 1:
        return 'Muy insatisfecho';
      case 2:
        return 'Insatisfecho';
      case 3:
        return 'Neutral';
      case 4:
        return 'Satisfecho';
      case 5:
        return 'Muy satisfecho';
      default:
        return 'No respondido';
    }
  }

  Future<void> _guardarEncuesta() async {
    final prefs = await SharedPreferences.getInstance();
    String? carpeta = prefs.getString('carpeta_excel');
    carpeta ??= await FilePicker.platform.getDirectoryPath();
    if (carpeta == null) return;
    await prefs.setString('carpeta_excel', carpeta);

    final filePath = '$carpeta/encuestas_satisfaccion.xlsx';
    Excel excel;

    if (File(filePath).existsSync()) {
      excel = Excel.decodeBytes(File(filePath).readAsBytesSync());
    } else {
      excel = Excel.createExcel();
      excel['Encuesta'].appendRow([
        TextCellValue('Atendido por'),
        TextCellValue('Recepción'),
        TextCellValue('Trato'),
        TextCellValue('Atención'),
        TextCellValue('Claridad'),
        TextCellValue('Confianza'),
        TextCellValue('Rapidez'),
        TextCellValue('Comodidad'),
        TextCellValue('Satisfacción'),
        TextCellValue('Fecha'),
      ]);
    }

    excel['Encuesta'].appendRow([
      TextCellValue(personaSeleccionada),
      ...respuestas.map((e) => TextCellValue(clasificacionTexto(e))),
      TextCellValue(DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now())),
    ]);

    File(filePath)
      ..createSync(recursive: true)
      ..writeAsBytesSync(Uint8List.fromList(excel.encode()!));
  }

  void _siguientePreguntaValor(int value) async {
    respuestas[currentQuestion - 1] = value;

    if (currentQuestion < questions.length - 1) {
      setState(() => currentQuestion++);
    } else {
      await _guardarEncuesta();

      if (!mounted) return;

      // Mostrar mensaje de agradecimiento y volver automáticamente
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          title: const Text('¡Gracias!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle, size: 60, color: MyApp.verdeExito),
              const SizedBox(height: 16),
              const Text(
                'Su encuesta ha sido guardada exitosamente.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text(
                'Evaluado: $personaSeleccionada',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: MyApp.verdeAppBar,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Preparando nueva encuesta...',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      );

      // Esperar 2 segundos y reiniciar la encuesta automáticamente
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        Navigator.pop(context); // Cerrar el diálogo
        setState(() {
          currentQuestion = 0;
          personaSeleccionada = '';
          respuestas.fillRange(0, respuestas.length, 0);
        });
      }
    }
  }

  Widget _buildProgressIndicator() {
    return Column(
      children: [
        LinearProgressIndicator(
          value: (currentQuestion + (currentQuestion == 0 ? 0 : 1)) / questions.length,
          backgroundColor: Colors.grey[300],
          valueColor: const AlwaysStoppedAnimation<Color>(MyApp.verdeAppBar),
        ),
        const SizedBox(height: 8),
        Text(
          'Pregunta ${(currentQuestion + (currentQuestion == 0 ? 0 : 1))} de ${questions.length}',
          style: const TextStyle(
            color: MyApp.textoOscuro,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Encuesta de Satisfacción'),
        leading: IconButton(
          icon: const Icon(Icons.home),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const MenuPrincipal()),
            );
          },
          tooltip: 'Volver al Menú Principal',
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Image.asset(
              'assets/logo.png',
              height: 36,
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            _buildProgressIndicator(),
            const SizedBox(height: 30),
            Image.asset(
              'assets/logo.png',
              height: 80,
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: Text(
                questions[currentQuestion],
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: MyApp.textoOscuro,
                ),
              ),
            ),
            const SizedBox(height: 40),
            if (currentQuestion == 0)
              Expanded(
                child: personas.isEmpty
                    ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.warning, size: 60, color: Colors.amber),
                      SizedBox(height: 16),
                      Text(
                        'No hay personas configuradas',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Contacte al administrador',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                )
                    : SingleChildScrollView(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 12,
                    runSpacing: 12,
                    children: personas
                        .map(
                          (p) => SizedBox(
                        width: 200,
                        child: ElevatedButton(
                          onPressed: () {
                            personaSeleccionada = p;
                            setState(() => currentQuestion++);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: MyApp.verdeAppBar,
                            padding: const EdgeInsets.symmetric(
                                vertical: 18, horizontal: 20),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            p,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    )
                        .toList(),
                  ),
                ),
              ),
            if (currentQuestion > 0)
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(
                        color: MyApp.verdeAppBar.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Evaluando a:',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            personaSeleccionada,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: MyApp.verdeAppBar,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(
                        caritas.length,
                            (i) => Column(
                          children: [
                            IconButton(
                              icon: caritas[i],
                              iconSize: 70,
                              onPressed: () => _siguientePreguntaValor(i + 1),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              clasificacionTexto(i + 1),
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[700],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                    if (currentQuestion > 0)
                      ElevatedButton(
                        onPressed: () {
                          if (currentQuestion > 1) {
                            setState(() => currentQuestion--);
                          } else {
                            // Si está en la primera pregunta después de seleccionar persona
                            // Volver a la selección de persona
                            setState(() {
                              currentQuestion = 0;
                              respuestas[currentQuestion] = 0;
                            });
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 30, vertical: 12),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.arrow_back),
                            SizedBox(width: 8),
                            Text('Volver'),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}