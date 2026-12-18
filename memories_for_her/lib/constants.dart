import 'package:flutter/material.dart';

// COLORES
class AppColors {
  static const Color cream =
      Color(0xFFF5F5F7); // Fondo gris claro estilo iOS
  static const Color surface = Colors.white; // Tarjetas
  static const Color darkText = Color(0xFF1D1D1F); // Texto principal
  static const Color secondaryText = Color(0xFF6E6E73); // Texto secundario
  static const Color separator = Color(0x1F3C3C43); // Líneas finas (hairline)
  static const Color accentBlue =
      Color(0xFF2F64B5); // Azul principal (acentos)
  static const Color lightBlue = Color(0xFF7BA5D6); // Azul medio (decoraciones)
  static const Color deepBlue = Color(0xFF1B3A5F); // Azul profundo
  static const Color skyBlue = Color(0xFFADD8E6);
  // Solo azul (su color favorito) + neutros iOS.
  static const Color softBlue = Color(0xFF8DB8F2); // Azul suave (fondos, artwork)
  static const Color brightBlue = Color(0xFF4A90E2); // Azul vivo (corazones, acentos)
  static const Color iceBlue = Color(0xFFE6F0FB); // Azul hielo (fondos muy claros)
}

// TEXTOS PERSONALIZABLES
class AppTexts {
  // App
  static const String appTitle = "Para Danna";

  // Home — portada para ella
  static const String homeEyebrow = "Para ti, Danna";
  static const String welcomeTitle = "Danna";
  static const String welcomeSubtitle = "bailarina del sur";
  static const String homeHeroImage = "assets/images/danna_portada.jpeg";
  static const String homeQuote = "Sopla viento y avívame";
  static const String welcomeMessage =
      "Este espacio es tuyo. Aquí guardé tus momentos, tu música y unas palabras "
      "que quería que tuvieras siempre cerca. Que cada vez que lo abras recuerdes "
      "lo mucho que brillas cuando bailas, y lo mucho que vales cuando no.";
  static const String homeSectionsTitle = "Para recorrer";
  static const String homeMomentsSubtitle = "Tu arte, tu otra tú y el baúl";
  static const String homeMusicSubtitle = "Canciones para ti";
  static const String homeLetterSubtitle = "Unas palabras";
  static const String homeWomenDaySubtitle = "Tu día";

  // Galería - un muro solo para ella
  static const String galleryTitle = "Tu galería";
  static const String gallerySubtitle = "Un muro solo para ti";
  static const String artTitle = "Tu arte";
  static const String artSubtitle = "Lo lindo que bailas";
  static const String otherSelfTitle = "Tu otra tú";
  static const String otherSelfSubtitle = "La de todos los días, igual de bonita";
  static const String vaultTitle = "El baúl";
  static const String vaultSubtitle = "Por si quieres recordarme";
  static const String vaultHint = "Toca para abrir";
  static const String vaultClose = "Cerrar el baúl";

  static const List<GalleryPhoto> artPhotos = [
    GalleryPhoto(
      image: "assets/images/arte_carnaval.jpg",
      caption: "Tu carnaval: vivirlo, bailarlo y cantarlo una vez más.",
    ),
    GalleryPhoto(
      image: "assets/images/arte_audicion.jpg",
      caption: "Así se ve la felicidad en una audición.",
    ),
    GalleryPhoto(
      image: "assets/images/arte_un_anito.jpg",
      caption: "Un añito más bailando con el corazón.",
    ),
    GalleryPhoto(
      image: "assets/images/arte_sur_magico.jpg",
      caption: "Tú, el sur y tanta magia.",
    ),
    GalleryPhoto(
      image: "assets/images/arte_bambuco.jpg",
      caption: "Brillando en el Reinado Nacional del Bambuco.",
    ),
  ];

  static const List<GalleryPhoto> otherSelfPhotos = [
    GalleryPhoto(
      image: "assets/images/otra_sonrisa.jpg",
      caption: "Tu sonrisa de todos los días.",
    ),
    GalleryPhoto(
      image: "assets/images/otra_tranquila.jpg",
      caption: "Tú, tranquila, siendo tú.",
    ),
    GalleryPhoto(
      image: "assets/images/otra_calle.jpg",
      caption: "Tus calles, tus pausas, tu estilo.",
    ),
  ];

  // El baúl - momentos clave (más dos que se guardan para siempre)
  static const String vaultIntroTitle = "Lo que nos define";
  static const String vaultIntro =
      "Construí este baúl línea por línea, con mis propias manos, para guardar "
      "lo que nunca quiero que se pierda. Estas fotos no son solo recuerdos: "
      "son la forma en que aprendimos a querernos. Cada una es la prueba de "
      "que lo nuestro fue real.";

  static const List<TimelineItem> vaultItems = [
    TimelineItem(
      date: "Enero 2025",
      title: "El comienzo",
      description:
          "Tú con el colibrí en alto y yo con la zampoña, vestidos para la misma senda. Ahí empezó todo: bailar a tu lado fue la primera forma que encontré de quererte.",
      imageUrl: "assets/images/enero2025.jpeg",
    ),
    TimelineItem(
      date: "Febrero 2025",
      title: "Nuestra primera foto de calidad",
      description:
          "Otra vez el mismo vestuario, la misma pintura en la cara y tu sonrisa encendiéndolo todo. Ya no era casualidad: era nuestro.",
      imageUrl: "assets/images/febrero2025.jpeg",
    ),
    TimelineItem(
      date: "Julio 2025",
      title: "El grado",
      description:
          "Tú de azul, brillando más que cualquier globo, y yo a tu lado sin poder creerlo. Que no sea el último baile ni el último logro en el que esté presente para ti.",
      imageUrl: "assets/images/julio2025.jpeg",
    ),
    TimelineItem(
      date: "Agosto de 2025",
      title: "Nuestra primera salida juntos",
      description:
          "Bailando pegaditos bajo esa luz morada. Ese día me quitaron la moto, jaja, y aun así fue el día en que me sentí más feliz: contigo lo demás deja de importar.",
      imageUrl: "assets/images/agosto2025.jpeg",
    ),
    TimelineItem(
      date: "Septiembre 2025",
      title: "En tu cumpleaños",
      description:
          "Tus brazos al cielo, el agua, el sol y tu risa. Siempre recordaré tu fecha y el día en que me hiciste parte de tu familia; no hay regalo que se le compare.",
      imageUrl: "assets/images/septiembre2025.jpeg",
    ),
    TimelineItem(
      date: "Octubre 2025",
      title: "Tu audición",
      description:
          "Entre tanta gente yo solo te veía a ti, con tu zampoña al cuello y los nervios escondidos en una sonrisa. Acompañarte donde más feliz eres es mi forma favorita de quererte.",
      imageUrl: "assets/images/octubre2025.jpeg",
    ),
    TimelineItem(
      date: "Noviembre 2025",
      title: "Como te incluía en mis locuras",
      description:
          "Mis amigos, mis noches, mis locuras… y tú en medio, como si siempre hubieras estado ahí. Querernos también fue abrirnos nuestros mundos.",
      imageUrl: "assets/images/nov2025.jpeg",
    ),
    TimelineItem(
      date: "Diciembre 2025",
      title: "Fotaza con beso incluido",
      description:
          "Todo ese cielo azul, tu color, y nosotros en una esquina besándonos como si el mundo fuera solo eso. No es la primera foto, pero es la que más me llena el corazón.",
      imageUrl: "assets/images/dic2025.jpeg",
    ),
    TimelineItem(
      date: "Enero 2026",
      title: "La última foto",
      description:
          "Tú en el desfile, pintada y radiante; yo del otro lado de la valla, orgulloso de ti. Volver a verte bailar fue recordar exactamente de qué me enamoré: de verte brillar.",
      imageUrl: "assets/images/ene2026.jpeg",
    ),
    TimelineItem(
      date: "Guardado para siempre",
      title: "Tu cabeza en mi hombro",
      description:
          "Una calle cualquiera, tizas de colores en el piso y tu cabeza recostada en mí. Así se ve quererse sin posar: simple, cerca, verdadero.",
      imageUrl: "assets/images/baul_juntos.jpg",
    ),
    TimelineItem(
      date: "Guardado para siempre",
      title: "Un beso que guardo",
      description:
          "De noche, entre la gente, tu mano en mi cara y un beso en la mejilla sin aviso. De esos que no se olvidan; de esos que me recuerdan por qué todo esto valió la pena.",
      imageUrl: "assets/images/baul_beso.jpg",
    ),
  ];

  // Playlists
  // Tus canciones (Música). Una sección sin canciones no se muestra.
  static const String songsTitle = "Tus canciones";
  static const String songsSubtitle =
      "Mi refugio, para recordarte y bailar contigo";
  static const String memorySongsTitle = "Recuerdos de ti";
  static const String memorySongsSubtitle = "Canciones que me recuerdan a ti";
  static const String danceSongsTitle = "Para bailar";
  static const String danceSongsSubtitle =
      "Las que me hubiera gustado bailar contigo";

  /// Sección 1: canciones que me recuerdan a ti.
  static const List<SongLink> memorySongs = [
    SongLink("Te encontré",
        "https://open.spotify.com/track/2kP6fOqdSQ5CYqVH5z5844"),
    SongLink("Solo Tú",
        "https://open.spotify.com/track/0TlYqxRfNGgW0PPNim4551"),
    SongLink("Todo me gusta de ti",
        "https://open.spotify.com/track/4rh6NUKzdzOenErCBd9AJO"),
    SongLink("Te juro que te amo",
        "https://open.spotify.com/track/2nlxIdcKUF7SMswq2On86n"),
    SongLink("Cariño",
        "https://open.spotify.com/track/4HSZVS72M5MXs9yFQX9irX"),
    SongLink("La Quiero a Morir / Si Algún Día la Ves",
        "https://open.spotify.com/track/3Xho514CPihd2eGApZrRbM"),
    SongLink("Centavito",
        "https://open.spotify.com/track/68py7hjoxoGSE8HEoQIIwi"),
    SongLink("You",
        "https://open.spotify.com/track/1sQrCwV8vvtYLqa0KQlwE9"),
    SongLink("Quiero una respuesta",
        "https://open.spotify.com/track/2hZ9MYROG3O6NX1MFBWzkA"),
    SongLink("Angel",
        "https://open.spotify.com/track/6elBJYzQzUePvoM0AkDIhd"),
    SongLink("Enséñame a Olvidar",
        "https://open.spotify.com/track/79MlVxKj43tDISSISiVHJM"),
    SongLink("Ladrón de Amor",
        "https://open.spotify.com/track/5L3Asy1AKjjXH5ohwGmNf2"),
    SongLink("Te Quiero Te Espero",
        "https://open.spotify.com/track/5NjpgqGbyO4Y9k5s0tP7ql"),
    SongLink("Borrachito Borrachón",
        "https://open.spotify.com/track/33TDrBgqj4dPN6paINGVID"),
    SongLink("Después de Ti",
        "https://open.spotify.com/track/0GqJGNy4DJi0RVJOwLqunp"),
    SongLink("El Malo",
        "https://open.spotify.com/track/217bRMES4HVbPdUe8l8ECN"),
    SongLink("Nostalgia",
        "https://open.spotify.com/track/05Hw4qd0AadSb5P6wi4rF0"),
    SongLink("Amor de Caporal",
        "https://open.spotify.com/track/6YFIO32LT0H3mbcOZLtFgA"),
    SongLink("El Perdedor",
        "https://open.spotify.com/track/27ze5t5tIDPlVits0KRbxT"),
    SongLink("Angelito",
        "https://open.spotify.com/track/4s8r4lbbUXF3xFdEXWgTrs"),
    SongLink("Fui a Jamaica",
        "https://open.spotify.com/track/1bTGBPtXr3SrQRTlrYcx3w"),
    SongLink("El Camaleón",
        "https://open.spotify.com/track/4leWJzGl0i2ZHLoqTSKj10"),
    SongLink("Pobre Corazón",
        "https://open.spotify.com/track/1AX4aybSRyXHWrjg27wTFE"),
  ];


  /// Sección 2: las que me hubiera gustado bailar contigo .
  static const List<SongLink> danceSongs = [
    SongLink("Londres",
        "https://open.spotify.com/track/7dE7xjWNrQ3A5nls46zaaU"),
    SongLink("Prefiero Estar Lejos",
        "https://open.spotify.com/track/0UzlohF4mviKdBKOhw1xko"),
    SongLink("Serpiente",
        "https://open.spotify.com/track/2OXYYCVlDZfiVtktj00ul5"),
    SongLink("Imposible Olvidarte",
        "https://open.spotify.com/track/28OYshVQTfw9ytKlXHjaqg"),
    SongLink("Palomita Errante",
        "https://open.spotify.com/track/767y8uKYBr2UjQeW96CiIE"),
    SongLink("Entre Copa y Copa",
        "https://open.spotify.com/track/2BEja2mJRrS3OCW1Rp9Tka"),
    SongLink("Piel Chaqueña",
        "https://open.spotify.com/track/2VMapaMx878olZLaLGXIX1"),
    SongLink("Whiskisito",
        "https://open.spotify.com/track/1KPNl3kmbmuxf2IIUQIXh5"),
    SongLink("Huayayay",
        "https://open.spotify.com/track/4x9hsKj0zujZl5fiDlD1py"),
    SongLink("No Me Arrepiento de Este Amor",
        "https://open.spotify.com/track/7GuBriHu6rqrrT7YgVIf0W"),
    SongLink("Bachata en Fukuoka",
        "https://open.spotify.com/track/6IfMD01z39P15HKezjdaMP"),
    SongLink("Todavía Me Amas",
        "https://open.spotify.com/track/6eB5YDhEiJ2vsNajJP3732"),
    SongLink("Agua de Veneno",
        "https://open.spotify.com/track/1unPJgeNVXyX4jSwjJxVAT"),
    SongLink("Agonía de Amor",
        "https://open.spotify.com/track/4aG0T7ZLlWtyYifgT7fX12"),
    SongLink("Tú Eres Ajena",
        "https://open.spotify.com/track/1jD48pmiHMSVHHPzKLi4P3"),
    SongLink("Me Voy, Me Voy",
        "https://open.spotify.com/track/5qEJmbTeSALwKUG0cRUAs6"),
    SongLink("Sobredosis",
        "https://open.spotify.com/track/1WbXIpiGBJkCiv3hn40iPB"),
    SongLink("Remember (Summerlove)",
        "https://open.spotify.com/track/3ACgsBiyVD6FY4wvsxvK0B"),
    SongLink("Cuando Florezca el Amor",
        "https://open.spotify.com/track/4eAmRG2h8QPbsfq7zSJwTA"),
    SongLink("Amigos Traigan Cerveza",
        "https://open.spotify.com/track/2DzlQtmnbIvf1QjDmSQjPK"),
    SongLink("Mi Negrito",
        "https://open.spotify.com/track/0BbipFaxJdRwU5SbpmNCks"),
    SongLink("Paloma Ajena",
        "https://open.spotify.com/track/6fmNR7TBXYGCXC27TkH3Ae"),
    SongLink("Amor Prestado",
        "https://open.spotify.com/track/5WZvvVPYSElBxnthKTFxP1"),
    SongLink("Culpables",
        "https://open.spotify.com/track/2qP57GBFvveLpOLNWXHHm0"),
    SongLink("Sabor a Miel",
        "https://open.spotify.com/track/3zJvW4f8WBZjNbuQCYmWhI"),
    SongLink("Anoche Hablamos del Amor",
        "https://open.spotify.com/track/7poVeOAL68RQqVyaZ6S9ow"),
    SongLink("Un Poquito Más de Ti",
        "https://open.spotify.com/track/5iSJ5uUo5DomcgjQsGnvtg"),
    SongLink("Lágrimas de Hombre",
        "https://open.spotify.com/track/61ZXztzlKx595372t3YWoK"),
    SongLink("Era Mentira",
        "https://open.spotify.com/track/5HsglGvMFQvP0wEupHBRV3"),
    SongLink("Vuelve a Mi Lado",
        "https://open.spotify.com/track/1M6mgY16857UtGzKuFrkie"),
    SongLink("Muchachita",
        "https://open.spotify.com/track/2s6BSvIB1zrL70Kqpo02uD"),
    SongLink("Pégame Tu Vicio",
        "https://open.spotify.com/track/0FcgB8l69nXBOmvhvEXm8o"),
    SongLink("Lejos de Ti",
        "https://open.spotify.com/track/0p1Tg14xmC1MgxncLFkt6d"),
    SongLink("Paloma del Alma Mía",
        "https://open.spotify.com/track/0GdMKdgA1CO8A0fvwkd2wY"),
    SongLink("Amor Prohibido",
        "https://open.spotify.com/track/7Gd5pDNf4R4JTtUsdyeGXY"),
    SongLink("Isla para Dos",
        "https://open.spotify.com/track/1VkjtWvtUWe5GCcGuPBzUQ"),
    SongLink("Vida",
        "https://open.spotify.com/track/4QOwCxFvmrzS716gApRQNM"),
    SongLink("Desesperado",
        "https://open.spotify.com/track/746zQ02iGWmRthUxmIWSir"),
    SongLink("Pasito Tun Tun",
        "https://open.spotify.com/track/2YfgPq41bE6mJt4UbuxuqK"),
  ];
  static const String songsCountSuffix = "canciones";
  static const String songsTapToOpen = "Toca para abrir";
  static const String songsTapToClose = "Toca para guardar";
  static const String songsClose = "Guardar la lista";

  // La Carta
  static const String letterTitle = "Una carta para ti";
  static const String letterContent = """

Te soy sincero, yo también soy difícil para expresar mis sentimientos, pero contigo me causó un cambio inmenso en mi vida, del cual no me arrepiento de nada. A veces me quedo corto, a veces digo mucho u otras veces no hago nada; sin embargo, lo que siento a veces no se puede explicar con palabras, pero el solo estar ahí… Al escribir esto, créeme que no encuentro las palabras correctas para decir lo que siento, pero aquí estoy tratando de dar lo mejor de mí.

No sé si existe una forma perfecta de decir adiós, pero sé que existe una forma perfecta de recordar. Y quiero que recuerdes esto: fuiste, eres y serás una de las mejores cosas que me ha pasado.

Esta aplicación es una manera de expresar lo que siento y mi forma de agradecerte por llegar a mi vida. No es solo para que sea un simple recuerdo, sino para que sepas lo mucho que fuiste para mí y lo que serás en un futuro.

Gracias por cada momento. Gracias por enseñarme a amar de verdad. Gracias por ser exactamente quien eres. Que jamás se nos pase por la mente que fue una pérdida de tiempo, sino un gracias por aprender el uno del otro.

Donde sea que la vida te lleve, espero que seas inmensamente feliz. Te lo mereces todo y más.

Y recuerda: lo bueno nunca se olvida.

Con todo mi cariño,
Alex

P. D.: Cada vez que escuches alguna de estas canciones, sonríe. Porque así es como quiero que me recuerdes: con una sonrisa.
""";

  static const String letterSignature = "Con cariño, Alex";

  // Candado de la carta (sentimental, no es seguridad real: la clave va en
  // el código publicado). Se compara sin espacios ni mayúsculas.
  static const String letterPassword = "urqu_2025";
  static const String letterLockHint =
      "Pista: tu nombre de artista y el año en que empezó todo";
  static const String letterLockPlaceholder = "Contraseña";
  static const String letterLockButton = "Abrir";
  static const String letterLockError = "Esa no es… inténtalo otra vez 💙";

  // Tus cartas: la carta 2 va cifrada (lib/letters/letter_two.dart); su
  // clave no se guarda en ningún archivo.
  static const String lettersTitle = "Tus cartas";
  static const String lettersSubtitle = "Cada una tiene su propia llave";
  static const String letterTwoTitle = "Perdón y gracias";
  static const String letterTwoHint =
      "Pista: tu nombre de artista y cómo te digo de cariño";
  static const String lettersBack = "Tus cartas";

  // Navegación
  static const String navHome = "Inicio";
  static const String navTimeline = "Galería";
  static const String navPlaylists = "Música";
  static const String navLetter = "Carta";
  static const String navWomenDay = "8 de marzo";

  // Día de la Mujer
  static const String womenDayTitle = "Día de la Mujer";
  static const String womenDaySubtitle = "A la mujer que ilumina mi mundo";
  static const String womenDayMessage = """
Hoy celebro a la mujer que fuiste, la que eres y la que estás destinada a ser.

Celebro tu fuerza silenciosa en los días difíciles, tu risa que convierte cualquier momento en un recuerdo hermoso, tu capacidad infinita de cuidar, de soñar y de seguir adelante incluso cuando el mundo pesa demasiado.

Gracias por tu sensibilidad y tu valentía, por tu ternura y tu carácter, por cada pequeño gesto que deja huella sin que te des cuenta. Eres historia, eres presente y eres futuro.

Que nunca olvides lo valiosa que eres, lo mucho que inspiras y lo inmensamente orgulloso que estoy de haber compartido parte del camino contigo.

Feliz Día de la Mujer. Hoy y siempre, mereces todo lo bueno.
""";
}

// MODELOS DE DATOS
class GalleryPhoto {
  final String image;
  final String caption;

  const GalleryPhoto({required this.image, required this.caption});
}

class TimelineItem {
  final String date;
  final String title;
  final String description;
  final String imageUrl;

  const TimelineItem({
    required this.date,
    required this.title,
    required this.description,
    required this.imageUrl,
  });
}

/// A song in Música: its title and Spotify track link.
class SongLink {
  final String title;
  final String spotifyUrl;

  const SongLink(this.title, this.spotifyUrl);
}
