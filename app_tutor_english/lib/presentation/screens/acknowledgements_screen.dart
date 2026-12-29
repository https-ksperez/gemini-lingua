import 'package:flutter/material.dart';

class AcknowledgementsScreen extends StatefulWidget {
  const AcknowledgementsScreen({super.key});
  static const dedications = [
    (
      'Sebas y Alan',
      'Gracias por ser mis amigos y haberme enseñado muchas cosas en este poco tiempo que nos conocemos.'
    ),
    (
      'Brandon, Betsabet y Andrés',
      'Son increíbles y me han enseñado que con tiempo y organización todo es posible.'
    ),
    (
      'Kevin Morales',
      'Eres una de las más grandes personas que estoy feliz de haber conocido en mi trayectoria, y estoy muy feliz de siempre poder crear comunidad contigo.'
    ),
    (
      'Pedro Díaz',
      'Todo empezó contigo y no hay palabras para expresar mi agradecimiento por haberme dado ese impulso para formar parte de la comunidad y siempre buscar dar lo mejor de mí.'
    ),
    (
      'Jeyson Mueses',
      'Gracias por ser un gran amigo y compañero, por compartir risas conmigo y por ser una persona que siempre ha demostrado compromiso y liderazgo. Espero que llegues muy lejos dentro de la comunidad.'
    ),
    (
      'Martín Ruiz',
      'Eres como mi hermano y me has enseñado tantas cosas que cada momento y experiencia contigo son recuerdos inolvidables que se quedan grabados en el corazón.'
    ),
    (
      'Kevin Tapia',
      'Fuiste mi primer amigo cuando entré a la comunidad y eres mi hermano. Siempre feliz de compartir contigo nuevas historias y de que sigamos creciendo juntos.'
    ),
  ];

  @override
  State<AcknowledgementsScreen> createState() => _AcknowledgementsScreenState();
}

class _AcknowledgementsScreenState extends State<AcknowledgementsScreen> {
  int _index = 0;
  void _advance() {
    if (_index == AcknowledgementsScreen.dedications.length - 1) {
      Navigator.maybePop(context);
    } else {
      setState(() => _index++);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dedication = AcknowledgementsScreen.dedications[_index];
    final last = _index == AcknowledgementsScreen.dedications.length - 1;
    return Scaffold(
      backgroundColor: const Color(0xFF101114),
      appBar: AppBar(
        backgroundColor: const Color(0xFF101114),
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
            tooltip: 'Regresar',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.maybePop(context)),
        title: const Text('Agradecimientos'),
        actions: [
          Padding(
              padding: const EdgeInsets.only(right: 20),
              child: Center(
                  child: Text('${_index + 1} / ${AcknowledgementsScreen.dedications.length}',
                      style: const TextStyle(color: Colors.white60))))
        ],
      ),
      body: SafeArea(
          child: GestureDetector(
        key: const ValueKey('dedication-tap'),
        behavior: HitTestBehavior.opaque,
        onTap: _advance,
        child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
                  child: ConstrainedBox(
                      constraints:
                          BoxConstraints(minHeight: constraints.maxHeight),
                      child: Center(
                        child: Padding(
                            padding: const EdgeInsets.fromLTRB(28, 36, 28, 36),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 560),
                              child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.favorite_rounded,
                                        color: Color(0xFFA8C7FA), size: 38),
                                    const SizedBox(height: 36),
                                    AnimatedSwitcher(
                                        duration:
                                            const Duration(milliseconds: 220),
                                        child: Semantics(
                                          key: ValueKey(_index),
                                          liveRegion: true,
                                          child: Column(children: [
                                            Text(dedication.$1,
                                                textAlign: TextAlign.center,
                                                style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 30,
                                                    fontWeight: FontWeight.w800,
                                                    height: 1.2)),
                                            const SizedBox(height: 24),
                                            Text(dedication.$2,
                                                textAlign: TextAlign.center,
                                                style: const TextStyle(
                                                    color: Color(0xFFDFE2E8),
                                                    fontSize: 20,
                                                    height: 1.65)),
                                          ]),
                                        )),
                                    const SizedBox(height: 36),
                                    const Text('Con cariño, Kevin Pérez',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                            color: Colors.white60,
                                            fontSize: 15)),
                                    const SizedBox(height: 36),
                                    TextButton(
                                        onPressed: _advance,
                                        style: TextButton.styleFrom(
                                            foregroundColor:
                                                const Color(0xFFA8C7FA)),
                                        child: Text(last
                                            ? 'Toca para volver'
                                            : 'Toca para continuar')),
                                  ]),
                            )),
                      )),
                )),
      )),
    );
  }
}
