class VocabularyWord {
  final String english;
  final String meaning;
  final String example;
  final String pronunciationTip;
  const VocabularyWord(
      this.english, this.meaning, this.example, this.pronunciationTip);
  Map<String, String> toJson() => {
        'word': english,
        'meaningSpanish': meaning,
        'example': example,
        'pronunciationTipSpanish': pronunciationTip,
      };
}

class VocabularyCategory {
  final String id;
  final String title;
  final String emoji;
  final String description;
  final List<VocabularyWord> words;
  const VocabularyCategory(
      this.id, this.title, this.emoji, this.description, this.words);
  Map<String, dynamic> toJson() => {
        'category': title,
        'words': words.map((w) => w.toJson()).toList(),
      };
}

const vocabularyCategories = [
  VocabularyCategory('fruits', 'Frutas', '🍓', 'Del mercado a tu desayuno.', [
    VocabularyWord('apple', 'Manzana', 'I eat an apple every day.',
        'Escucha la primera vocal y marca la primera sílaba.'),
    VocabularyWord('banana', 'Banana', 'Would you like a banana?',
        'La sílaba central lleva el acento.'),
    VocabularyWord('orange', 'Naranja', 'This orange is sweet.',
        'Escucha el sonido final; no termina como la palabra española.'),
    VocabularyWord('grape', 'Uva', 'I would like some grapes.',
        'Desliza la vocal y cierra con una p breve.'),
    VocabularyWord('lemon', 'Limón', 'Add some lemon to the water.',
        'Acentúa la primera sílaba.'),
    VocabularyWord(
        'strawberry',
        'Fresa',
        'My favorite fruit is the strawberry.',
        'Empieza con str, sin añadir una e delante.'),
  ]),
  VocabularyCategory(
      'objects', 'Objetos', '🎒', 'Las cosas que usas cada día.', [
    VocabularyWord('book', 'Libro', 'This is my favorite book.',
        'Escucha la vocal corta; evita alargarla.'),
    VocabularyWord('phone', 'Teléfono', 'My phone is on the table.',
        'Las letras ph suenan como f.'),
    VocabularyWord(
        'key', 'Llave', 'Where is my key?', 'Alarga la vocal final.'),
    VocabularyWord('chair', 'Silla', 'Please sit on this chair.',
        'Empieza con ch y escucha la vocal del modelo.'),
    VocabularyWord('table', 'Mesa', 'The book is on the table.',
        'Acentúa la primera sílaba.'),
    VocabularyWord('bottle', 'Botella', 'I have a bottle of water.',
        'Marca la primera sílaba y escucha cómo termina.'),
  ]),
  VocabularyCategory(
      'transport', 'Transporte', '🚌', 'Muévete y pregunta cómo llegar.', [
    VocabularyWord('bus', 'Autobús', 'I take the bus to work.',
        'Escucha la vocal central; no la leas como una u española.'),
    VocabularyWord('train', 'Tren', 'The train arrives at nine.',
        'La vocal se desliza: escucha y repite despacio.'),
    VocabularyWord('car', 'Automóvil', 'We travel by car.',
        'Escucha la vocal antes de la r.'),
    VocabularyWord('bicycle', 'Bicicleta', 'I ride my bicycle to school.',
        'Acentúa la primera sílaba.'),
    VocabularyWord('plane', 'Avión', 'The plane leaves tomorrow.',
        'Empieza con pl y termina con n, sin otra vocal.'),
    VocabularyWord('boat', 'Bote', 'There is a boat on the lake.',
        'Desliza la vocal y termina con una t breve.'),
  ]),
  VocabularyCategory('animals', 'Animales', '🐾', 'Mascotas y naturaleza.', [
    VocabularyWord('dog', 'Perro', 'My dog loves to play.',
        'Cierra con g; evita añadir una vocal al final.'),
    VocabularyWord('cat', 'Gato', 'The cat is sleeping.',
        'Escucha la vocal abierta y la t final.'),
    VocabularyWord('bird', 'Pájaro', 'I can hear a bird.',
        'Presta atención a la vocal; no leas cada letra como en español.'),
    VocabularyWord('fish', 'Pez', 'There is a fish in the water.',
        'Al final, deja salir aire para el sonido sh.'),
    VocabularyWord('horse', 'Caballo', 'The horse is running.',
        'La h inicial deja salir aire suavemente.'),
    VocabularyWord('rabbit', 'Conejo', 'The rabbit eats carrots.',
        'Acentúa la primera sílaba.'),
  ]),
  VocabularyCategory('colors', 'Colores', '🎨', 'Describe lo que ves.', [
    VocabularyWord('red', 'Rojo', 'My bag is red.',
        'Escucha la r inicial, distinta de la r española.'),
    VocabularyWord('blue', 'Azul', 'The sky is blue.',
        'Empieza con bl y alarga la vocal.'),
    VocabularyWord('green', 'Verde', 'This apple is green.',
        'Alarga la vocal y termina con n.'),
    VocabularyWord('yellow', 'Amarillo', 'I have a yellow shirt.',
        'Acentúa la primera sílaba.'),
    VocabularyWord('white', 'Blanco', 'The walls are white.',
        'Desliza la vocal y cierra con t.'),
    VocabularyWord('black', 'Negro', 'My shoes are black.',
        'Escucha la vocal abierta entre bl y k.'),
  ]),
  VocabularyCategory('places', 'Lugares', '🏙️', 'Explora tu ciudad.', [
    VocabularyWord('school', 'Escuela', 'My school is near the park.',
        'Empieza con sk, sin una e delante.'),
    VocabularyWord('park', 'Parque', 'We walk in the park.',
        'Termina con k sin añadir otra vocal.'),
    VocabularyWord('hospital', 'Hospital', 'The hospital is on this street.',
        'La h deja salir aire; acentúa la primera sílaba.'),
    VocabularyWord('store', 'Tienda', 'The store opens at eight.',
        'Empieza con st, sin una e delante.'),
    VocabularyWord('airport', 'Aeropuerto', 'How do I get to the airport?',
        'Escucha las dos partes y acentúa la primera.'),
    VocabularyWord('library', 'Biblioteca', 'I study at the library.',
        'Acentúa la primera sílaba; significa biblioteca, no librería.'),
  ]),
];
