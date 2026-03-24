// ignore_for_file: camel_case_types

//import 'dart:ui';

import 'package:flutter/material.dart';
//import 'dart:async';
import 'package:carousel_slider/carousel_slider.dart';
//import 'package:carousel_slider/carousel_slider.dart';
//import 'package:staggered_grid_view_flutter/staggered_grid_view_flutter.dart';
//import 'package:flutter_rating_stars/flutter_rating_stars.dart';
//import 'package:curved_navigation_bar/curved_navigation_bar.dart';
//import 'package:folding_cell/folding_cell.dart';
//import 'package:flip_card/flip_card.dart';

@immutable
class SongMeta {
  const SongMeta({required this.number, required this.title});

  final int number;
  final String title;
}

String _normalizeForSearch(String input) {
  final lower = input.trim().toLowerCase();
  if (lower.isEmpty) return '';

  // Minimal diacritics folding (French + common Latin).
  return lower
      .replaceAll('œ', 'oe')
      .replaceAll('æ', 'ae')
      .replaceAll(RegExp(r'[àáâãäå]'), 'a')
      .replaceAll(RegExp(r'[ç]'), 'c')
      .replaceAll(RegExp(r'[èéêë]'), 'e')
      .replaceAll(RegExp(r'[ìíîï]'), 'i')
      .replaceAll(RegExp(r'[ñ]'), 'n')
      .replaceAll(RegExp(r'[òóôõö]'), 'o')
      .replaceAll(RegExp(r'[ùúûü]'), 'u')
      .replaceAll(RegExp(r'[ýÿ]'), 'y');
}

@immutable
class VerseEntry {
  const VerseEntry({required this.label, required this.text});

  final String label;
  final String text;
}

class VerseTile extends StatelessWidget {
  const VerseTile({
    super.key,
    required this.label,
    required this.text,
    required this.textStyle,
    required this.circleColor,
  });

  final String label;
  final String text;
  final TextStyle textStyle;
  final Color circleColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 0),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Size relative to available width (no fixed width/height blocks).
          final circleSize =
              (constraints.maxWidth * 0.12).clamp(28.0, 44.0);

          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: circleSize,
                height: circleSize,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: circleColor,
                  ),
                  child: Center(
                    child: Text(
                      label.trim(),
                      style: const TextStyle(
                        fontSize: 20,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  text,
                  softWrap: true,
                  overflow: TextOverflow.visible,
                  style: textStyle,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class ChantPage extends StatelessWidget {
  const ChantPage({
    super.key,
    required this.pageIndex,
    required this.verses,
    this.footerText = 'Mungu Akuashanire!',
  });

  final int pageIndex;
  final List<VerseEntry> verses;
  final String footerText;

  Color _foregroundFor(Color color) {
    // If background is light -> use dark text. Else use white.
    final lum = color.computeLuminance();
    return lum > 0.55 ? Colors.black : Colors.white;
  }

  ({Color appBarColor, Color bodyColor, Color foreground}) _colorsForIndex(int i) {
    final hue = (i * 37) % 360;

    // AppBar: slightly darker and more saturated.
    final appBarColor = HSLColor.fromAHSL(1, hue.toDouble(), 0.65, 0.34).toColor();

    // Body: light background with the same hue but higher lightness.
    final bodyColor = HSLColor.fromAHSL(1, hue.toDouble(), 0.40, 0.94).toColor();

    final foreground = _foregroundFor(appBarColor);
    return (appBarColor: appBarColor, bodyColor: bodyColor, foreground: foreground);
  }

  @override
  Widget build(BuildContext context) {
    final colors = _colorsForIndex(pageIndex);
    final songTitle = kAllSongs[pageIndex - 1].title;
    final appBarTitle = '$pageIndex. $songTitle';

    final bodyForeground = _foregroundFor(colors.bodyColor);
    final verseTextStyle = TextStyle(
      color: bodyForeground,
      fontSize: 20,
      wordSpacing: 6,
      fontWeight: FontWeight.w300,
      fontStyle: FontStyle.normal,
      height: 1.25,
    );

    Color circleColorFor(VerseEntry v) {
      // Refrain tile in source uses "blue" while verses use "red".
      return v.label.trim().toUpperCase() == 'R' ? Colors.blue : Colors.red;
    }

    TextStyle verseStyleFor(VerseEntry v) {
      final isRefrain = v.label.trim().toUpperCase() == 'R';
      return verseTextStyle.copyWith(
        fontStyle: isRefrain ? FontStyle.italic : FontStyle.normal,
        fontWeight: isRefrain ? FontWeight.normal : FontWeight.w300,
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.appBarColor,
        foregroundColor: colors.foreground,
        title: Text(
          appBarTitle,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: colors.foreground,
          ),
        ),
        actions: <Widget>[
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.share),
          ),
        ],
      ),
      backgroundColor: colors.bodyColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final v in verses)
                VerseTile(
                  label: v.label,
                  text: v.text,
                  circleColor: circleColorFor(v),
                  textStyle: verseStyleFor(v),
                ),
              const SizedBox(height: 12),
              Text(
                footerText,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: bodyForeground,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 18),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _songPageForNumber(int number) {
  switch (number) {
    case 1:
      return const affichage();
    case 2:
      return const affichage1();
    case 3:
      return const affichage2();
    case 4:
      return const affichage3();
    case 5:
      return const affichage4();
    case 6:
      return const affichage5();
    case 7:
      return const affichage6();
    case 8:
      return const affichage7();
    case 9:
      return const affichage8();
    case 10:
      return const affichage9();
    case 11:
      return const affichage10();
    case 12:
      return const affichage11();
    case 13:
      return const affichage12();
    case 14:
      return const affichage13();
    case 15:
      return const affichage14();
    case 16:
      return const affichage15();
    case 17:
      return const affichage16();
    case 18:
      return const affichage17();
    case 19:
      return const affichage18();
    case 20:
      return const affichage19();
    case 21:
      return const affichage20();
    case 22:
      return const affichage21();
    case 23:
      return const affichage22();
    case 24:
      return const affichage23();
    case 25:
      return const affichage24();
    case 26:
      return const affichage25();
    case 27:
      return const affichage26();
    case 28:
      return const affichage27();
    case 29:
      return const affichage28();
    case 30:
      return const affichage29();
    case 31:
      return const affichage30();
    case 32:
      return const affichage31();
    case 33:
      return const affichage32();
    case 34:
      return const affichage33();
    case 35:
      return const affichage34();
    case 36:
      return const affichage35();
    case 37:
      return const affichage36();
    case 38:
      return const affichage37();
    case 39:
      return const affichage38();
    case 40:
      return const affichage39();
    case 41:
      return const affichage40();
    case 42:
      return const affichage41();
    case 43:
      return const affichage42();
    case 44:
      return const affichage43();
    case 45:
      return const affichage44();
    case 46:
      return const affichage45();
    case 47:
      return const affichage46();
    case 48:
      return const affichage47();
    case 49:
      return const affichage48();
    case 50:
      return const affichage49();
    case 51:
      return const affichage50();
    case 52:
      return const affichage51();
    case 53:
      return const affichage52();
    case 54:
      return const affichage53();
    case 55:
      return const affichage54();
    case 56:
      return const affichage55();
    case 57:
      return const affichage56();
    case 58:
      return const affichage57();
    case 59:
      return const affichage58();
    case 60:
      return const affichage59();
    case 61:
      return const affichage60();
    case 62:
      return const affichage61();
    case 63:
      return const affichage62();
    case 64:
      return const affichage63();
    case 65:
      return const affichage64();
    case 66:
      return const affichage65();
    case 67:
      return const affichage66();
    case 68:
      return const affichage67();
    case 69:
      return const affichage68();
    case 70:
      return const affichage69();
    case 71:
      return const affichage70();
    case 72:
      return const affichage71();
    case 73:
      return const affichage72();
    case 74:
      return const affichage73();
    case 75:
      return const affichage74();
    case 76:
      return const affichage75();
    case 77:
      return const affichage76();
    case 78:
      return const affichage77();
    case 79:
      return const affichage78();
    case 80:
      return const affichage79();
    case 81:
      return const affichage80();
    case 82:
      return const affichage81();
    case 83:
      return const affichage82();
    case 84:
      return const affichage83();
    case 85:
      return const affichage84();
    case 86:
      return const affichage85();
    case 87:
      return const affichage86();
    case 88:
      return const affichage87();
    case 89:
      return const affichage88();
    case 90:
      return const affichage89();
    case 91:
      return const affichage90();
    case 92:
      return const affichage91();
    case 93:
      return const affichage92();
    case 94:
      return const affichage93();
    case 95:
      return const affichage94();
    case 96:
      return const affichage95();
    case 97:
      return const affichage96();
    case 98:
      return const affichage97();
    case 99:
      return const affichage98();
    case 100:
      return const affichage99();
    case 101:
      return const affichage100();
    case 102:
      return const affichage101();
    case 103:
      return const affichage102();
    case 104:
      return const affichage103();
    case 105:
      return const affichage104();
    case 106:
      return const affichage105();
    case 107:
      return const affichage106();
    case 108:
      return const affichage107();
    case 109:
      return const affichage108();
    case 110:
      return const affichage109();
    case 111:
      return const affichage110();
    case 112:
      return const affichage111();
    case 113:
      return const affichage112();
    case 114:
      return const affichage113();
    case 115:
      return const affichage114();
    case 116:
      return const affichage115();
    case 117:
      return const affichage116();
    case 118:
      return const affichage117();
    case 119:
      return const affichage118();
    case 120:
      return const affichage119();
  }

  return Scaffold(
    appBar: AppBar(title: const Text('Chant introuvable')),
    body: const Center(child: Text('Aucun chant trouvé')),
  );
}

class SongSearchDelegate extends SearchDelegate<void> {
  SongSearchDelegate({required List<SongMeta> allSongs})
      : _allSongs = allSongs,
        super(searchFieldLabel: 'Rechercher (numéro ou titre)');

  final List<SongMeta> _allSongs;

  @override
  List<Widget>? buildActions(BuildContext context) => [
        if (query.isNotEmpty)
          IconButton(
            onPressed: () => query = '',
            icon: const Icon(Icons.clear),
            tooltip: 'Effacer',
          ),
      ];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(
        onPressed: () => close(context, null),
        icon: const Icon(Icons.arrow_back),
        tooltip: 'Retour',
      );

  List<SongMeta> _filter(String rawQuery) {
    final q = rawQuery.trim();
    if (q.isEmpty) return _allSongs;

    final number = int.tryParse(q);
    if (number != null && RegExp(r'^\d+$').hasMatch(q)) {
      return _allSongs.where((s) => s.number == number).toList(growable: false);
    }

    final nq = _normalizeForSearch(q);
    if (nq.isEmpty) return _allSongs;

    return _allSongs
        .where((s) => _normalizeForSearch(s.title).contains(nq))
        .toList(growable: false);
  }

  Widget _buildList(BuildContext context, List<SongMeta> items) {
    if (items.isEmpty) {
      return const Center(child: Text('Aucun chant trouvé'));
    }

    return ListView.separated(
      itemCount: items.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final s = items[index];
        return ListTile(
          leading: CircleAvatar(child: Text('${s.number}')),
          title: Text(s.title),
          onTap: () {
            close(context, null);
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => _songPageForNumber(s.number)),
            );
          },
        );
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) => _buildList(context, _filter(query));

  @override
  Widget buildSuggestions(BuildContext context) => _buildList(context, _filter(query));
}

const List<SongMeta> kAllSongs = [
  SongMeta(number: 1, title: 'Ulyoshonde hika yolulu'),
  SongMeta(number: 2, title: 'Anisimire Kitabu kya Mungu'),
  SongMeta(number: 3, title: 'Lola Yesu'),
  SongMeta(number: 4, title: 'Muhulikye'),
  SongMeta(number: 5, title: 'Inde atunegenaga Yesu anatutsiyire?'),
  SongMeta(number: 6, title: 'Tubabuanana Yesu na bakristu'),
  SongMeta(number: 7, title: 'Ninakuwetu wotushondelere'),
  SongMeta(number: 8, title: 'Nbe kiki kyangamilamya?'),
  SongMeta(number: 9, title: 'Tutechi undi mwira munene'),
  SongMeta(number: 10, title: 'Ingye nyinchi mundu muuma Wetuwasa'),
  SongMeta(number: 11, title: 'Bwana Yesu abawicha'),
  SongMeta(number: 12, title: 'Nahikire kwa Yesu Mulamya'),
  SongMeta(number: 13, title: 'Munganga alengitse boshe Chuba ali hano'),
  SongMeta(number: 14, title: 'Twanikire amutsi wa Mungu'),
  SongMeta(number: 15, title: 'Ind\'atokaga mu mbingu?'),
  SongMeta(number: 16, title: 'Kinsi wangashonda'),
  SongMeta(number: 17, title: 'Nitsiyire Yesu'),
  SongMeta(number: 18, title: 'Yesu yewene ananitsiyire'),
  SongMeta(number: 19, title: 'Mbeni Mwametama na bya bibi?'),
  SongMeta(number: 20, title: 'Mumumfire Bwana Yesu'),
  SongMeta(number: 21, title: 'Muhike imwe yamuhulikye'),
  SongMeta(number: 22, title: 'Nalamibwa na Mulamya'),
  SongMeta(number: 23, title: 'Twegende wikala yoluulu'),
  SongMeta(number: 24, title: 'Mwete wani asimire'),
  SongMeta(number: 25, title: 'Mwatsi wa Mungu muhulikyeo'),
  SongMeta(number: 26, title: 'Yatupfule ula mwatsi Yesu'),
  SongMeta(number: 27, title: 'Wiche kwa Mulamya'),
  SongMeta(number: 28, title: 'Niumfire Nunakwetu Anegena'),
  SongMeta(number: 29, title: 'Mwiche kwa Yesu, nimutitinde'),
  SongMeta(number: 30, title: 'Yesu anibirangira, Mulenge akwirire'),
  SongMeta(number: 31, title: 'Lwa lutsi lwa mu mbingu'),
  SongMeta(number: 32, title: 'Tuumfire mwatsi uyu'),
  SongMeta(number: 33, title: 'Bwana naumfa mwatsi'),
  SongMeta(number: 34, title: 'Katika mwe bera'),
  SongMeta(number: 35, title: 'Yesu anashonda mbu tukoletse'),
  SongMeta(number: 36, title: 'Yesu unishungye kandie'),
  SongMeta(number: 37, title: 'Niri mundu wawe'),
  SongMeta(number: 38, title: 'Mwira wetu ni munene'),
  SongMeta(number: 39, title: 'Yesu, Mulamya'),
  SongMeta(number: 40, title: 'Imoga lingi mo kiromo'),
  SongMeta(number: 41, title: 'Nge twawimbe lwimbo'),
  SongMeta(number: 42, title: 'Bwana Yesu ungwatirire'),
  SongMeta(number: 43, title: 'Hofi na musalaba'),
  SongMeta(number: 44, title: 'Niutikiubahe kinwa kandi'),
  SongMeta(number: 45, title: 'Naumfire kula Yesu'),
  SongMeta(number: 46, title: 'Niwete Mulamya mbuya'),
  SongMeta(number: 47, title: 'Aniwimba lwimbo'),
  SongMeta(number: 48, title: 'We lukanga lwa kwa mira'),
  SongMeta(number: 49, title: 'Nangashonda Yesu'),
  SongMeta(number: 50, title: 'Ngye nabaga naherire'),
  SongMeta(number: 51, title: 'Ndangiganya mo bihuo'),
  SongMeta(number: 52, title: 'Amuliki ametoka'),
  SongMeta(number: 53, title: 'Mbende wawicha iwimirira'),
  SongMeta(number: 54, title: 'Mbeni uli na burayi'),
  SongMeta(number: 55, title: 'Yesu ni mwami wani munene'),
  SongMeta(number: 56, title: 'Emwatsi wa Mungu ahika'),
  SongMeta(number: 57, title: 'He Yesu Kristu ni mwami wani'),
  SongMeta(number: 58, title: 'Arelama likwirire'),
  SongMeta(number: 59, title: 'Kondi ko nandi niwichire'),
  SongMeta(number: 60, title: 'Mbe binwa kibi bye shalima'),
  SongMeta(number: 61, title: 'Twimbe amwatsi wa Yesu'),
  SongMeta(number: 62, title: 'Nabere nahika'),
  SongMeta(number: 63, title: 'Yesuho remoa rani'),
  SongMeta(number: 64, title: 'We Mutima Mutakatifu'),
  SongMeta(number: 65, title: 'Anshonde kwimitsa'),
  SongMeta(number: 66, title: 'Ninechi njira nguma'),
  SongMeta(number: 67, title: 'Ngye mugendi na mugeni'),
  SongMeta(number: 68, title: 'Ulo nemirira Mungu'),
  SongMeta(number: 69, title: 'Ndi mwa njira ya mu mbingu'),
  SongMeta(number: 70, title: 'Tsene relama ramebuulwa'),
  SongMeta(number: 71, title: 'Tunechi lwichi lubuya'),
  SongMeta(number: 72, title: 'Ngye ndi mugeni hano'),
  SongMeta(number: 73, title: 'Ngye nakushesherage njama'),
  SongMeta(number: 74, title: 'Tupfule mwatsi uyu'),
  SongMeta(number: 75, title: 'Yesuwe wanipfirage \'ngye'),
  SongMeta(number: 76, title: 'Kyendehika kiro kiwe'),
  SongMeta(number: 77, title: 'Yesu atupfirage \'twe'),
  SongMeta(number: 78, title: 'Tuwimbe mwatsi wa Yesu'),
  SongMeta(number: 79, title: 'Tuwimanire Yesu'),
  SongMeta(number: 80, title: 'Mungu ali hano tsene'),
  SongMeta(number: 81, title: 'Yesu Mulamya'),
  SongMeta(number: 82, title: 'Ebinwa bya Mungu Tata'),
  SongMeta(number: 83, title: 'Mwa kitabu kya Munguho'),
  SongMeta(number: 84, title: 'Kolera Mungu kushe'),
  SongMeta(number: 85, title: 'Mungu endetsiha ngoma'),
  SongMeta(number: 86, title: 'Tutole yo bushondotsi'),
  SongMeta(number: 87, title: 'Bwamekya, butakiri kiro'),
  SongMeta(number: 88, title: 'Asa ngunga sa Masiya'),
  SongMeta(number: 89, title: 'Nitwagenda chuba, tukolere Mungu'),
  SongMeta(number: 90, title: 'Emirimo yetu yoshe'),
  SongMeta(number: 91, title: 'Niutikishondere Yesu Mwa katika bapfu'),
  SongMeta(number: 92, title: 'Mbe mwa kiro regesha'),
  SongMeta(number: 93, title: 'He kubaba ne \'moga koluulu'),
  SongMeta(number: 94, title: 'Ate neki kwa babula'),
  SongMeta(number: 95, title: 'Kuli kihuo, twichi ku kibuya'),
  SongMeta(number: 96, title: 'Yoluulu kwawa Mungu'),
  SongMeta(number: 97, title: 'Muli \'moga linene mu mbingu'),
  SongMeta(number: 98, title: 'Kunaba nyumba nguma'),
  SongMeta(number: 99, title: 'Kiro kya remoa'),
  SongMeta(number: 100, title: 'Makyerakyera makwirire'),
  SongMeta(number: 101, title: 'Kiro Mwami wetu Yesu'),
  SongMeta(number: 102, title: 'Namebonekya kalamo'),
  SongMeta(number: 103, title: 'Yesu ananiwatirira'),
  SongMeta(number: 104, title: 'Mungu ho yonatushalimya'),
  SongMeta(number: 105, title: 'Mungu ho ye butsibu bwetu'),
  SongMeta(number: 106, title: 'Retsina ra Yesu nitsiyirero'),
  SongMeta(number: 107, title: 'Yesu anegenire mbu ndi mulumuna'),
  SongMeta(number: 108, title: 'Ngye ndi mukristu ko biro byoshe'),
  SongMeta(number: 109, title: 'Mulamya atuhere\'moa Linene'),
  SongMeta(number: 110, title: 'Mu njira nyingi mo natsukaga'),
  SongMeta(number: 111, title: 'Niwete kalamo ka kashngi kale'),
  SongMeta(number: 112, title: 'We mwirani, siga buba'),
  SongMeta(number: 113, title: 'Ndaane sa Tata Mungu'),
  SongMeta(number: 114, title: 'Arebaho ra kwa kihuo'),
  SongMeta(number: 115, title: 'Reshwa ra Mungu ramewera'),
  SongMeta(number: 116, title: 'Yesu atokaga mu mbingu'),
  SongMeta(number: 117, title: 'Ninakwetu Yesu atubutsa'),
  SongMeta(number: 118, title: 'Malenda makendehwa tsene tsene'),
  SongMeta(number: 119, title: 'Anshondeya mu mbingu'),
  SongMeta(number: 120, title: 'Twendeshungana ne Yesu Mulamya'),
];
void main() {
  runApp(const MyApp());
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});
  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
       //title: 'Flutter Demo',
      /* theme: ThemeData(
        primarySwatch: Colors.blue,
      ),*/
      home:  MyHomePage(title: 'Accueil',),
    );
  }
}
class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;
  @override
  // Fruit? _fruit= Fruit.apple;
  State<MyHomePage> createState() => _MyHomePageState();
}
//enum reponse { OUI, NON, RIEN }
class _MyHomePageState extends State<MyHomePage> {
Widget imagecarousel = Container(
  //height: 400,
  child:
  CarouselSlider(
    options: CarouselOptions(
      autoPlay: true,
      autoPlayInterval: const Duration(seconds: 4),
      autoPlayAnimationDuration: const Duration(milliseconds: 500),
      viewportFraction: 1.0,
    ),
    items: const [
      'images/slide1.jpeg',
      'images/slide2.jpeg',
      'images/slide3.jpeg',
      'images/slide4.jpeg',
      'images/slide5.jpeg',
      'images/slide6.jpeg',
      'images/slide7.jpg',
      'images/slide8.jpeg',
    ].map((path) {
      return Image.asset(path, fit: BoxFit.cover, width: double.infinity);
    }).toList(growable: false),
  ),
);
  @override
  Widget build(BuildContext context) {
    //Appelation de la fonction
   // options:
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
          appBar: AppBar(
            titleTextStyle: const TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold),
            //leading: IconButton(onPressed: (){}, icon: const Icon(Icons.menu, color: Colors.white,)),
            actions: <Widget>[
              IconButton(onPressed: (){}, icon: const Icon(Icons.share, color: Colors.white,))

          ],
          centerTitle: false,
          backgroundColor: Colors.blue,
            title: const Text('Accueil'),
          ),
      drawer: Drawer(
      elevation: 5,
      semanticLabel: 'Good',
      shadowColor: Colors.cyan,
      //shape: ShapeDecoration.,
      surfaceTintColor: Colors.yellow,
      child: ListView(
        padding: EdgeInsets.zero,
        children:  [
          DrawerHeader(decoration: const BoxDecoration(color: Colors.blueGrey) ,child:
          Column(
            children: [
              SizedBox(
                child: SizedBox(
                  height: 100,
                  width: 250,
                  child:
                      const Text('"Nitakushukuru katika kusanyiko kubwa; Nitaku sifu kati ya watu wengi"', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),),
                ),
              ),
              const SizedBox(width: 50,),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Text('Zaburi 35:18', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w300),),
                ],
              ),
            ],
          )
          ),
          ListTile(
            textColor: Colors.blueGrey,
            iconColor: Colors.blueGrey,
            leading: const Icon(Icons.home),
            title: const Text('Accueil'),
            selectedColor: Colors.blue,
            onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const MyHomePage(title: 'Accueil')) ),
          ),
          const Divider(height: 2, color: Colors.black87,),
          ListTile(
            textColor: Colors.blueGrey,
            iconColor: Colors.blueGrey,
            leading: const Icon(Icons.list_alt_sharp),
            title: const Text('Chansons'),
           onTap:()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const liste()) ),
            selectedColor: Colors.blue,
          ),
          const Divider(height: 2, color: Colors.black87,),
          ListTile(
            textColor: Colors.blueGrey,
            iconColor: Colors.blueGrey,
            leading: const Icon(Icons.info),
            title: const Text('A propos'),
            selectedColor: Colors.blue,
            selectedTileColor:Colors.blue,
            onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const about()) ),
          ),
        ],
      ),
      ),
          //Coding NavigationBar
          body:  ListView(
            children: [
              SizedBox(
                height: 400,
                width: 400,
                child: imagecarousel,
              ),
              const SizedBox(height: 10,),
              Container(
                alignment: Alignment.center,
                child:  const Text('"Kureba Ongo Nina amaala', style: TextStyle(color: Colors.black, fontSize: 23, fontWeight: FontWeight.bold, fontStyle: FontStyle.italic, letterSpacing: 4, wordSpacing: 3,),),
              ),
              Container(
                alignment: Alignment.center,
                child:  const Text('moshe  amenikolera binwa', style: TextStyle(color: Colors.black, fontSize: 23, fontWeight: FontWeight.bold, fontStyle: FontStyle.italic, letterSpacing: 4, wordSpacing: 3,),),
              ),
              Container(
                alignment: Alignment.center,
                child:  const Text('binene. Aretsina liwe ye', style: TextStyle(color: Colors.black, fontSize: 23, fontWeight: FontWeight.bold, fontStyle: FontStyle.italic, letterSpacing: 4, wordSpacing: 3,),),
              ),
              Container(
                alignment: Alignment.center,
                child:  const Text('Ongo Akomire."', style: TextStyle(color: Colors.black, fontSize: 23, fontWeight: FontWeight.bold, fontStyle: FontStyle.italic, letterSpacing: 4, wordSpacing: 3,),),
              ),
              Container(
                alignment: Alignment.center,
                height: 40,
                width: 40,
                child:
                const Text('Luka 1:49', style: TextStyle(color: Colors.black45, fontSize: 18, fontWeight: FontWeight.bold, fontStyle: FontStyle.italic, letterSpacing: 4, wordSpacing: 3,),),
              ),
              const SizedBox(height: 30,),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    height: 40,
                    width: 40,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.red, ),
                  ),
                  const SizedBox(width: 30,),
                  Container(
                    height: 35,
                    width: 35,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 30,),
                  Container(
                    height: 30,
                    width: 30,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.brown,
                    ),
                  ),
                  const SizedBox(width: 30,),
                  Container(
                    height: 25,
                    width: 25,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.deepPurple,
                    ),
                  ),
                  const SizedBox(width: 30,),
                  Container(
                    height: 30,
                    width: 30,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.brown,
                    ),
                  ),
                  const SizedBox(width: 30,),
                  Container(
                    height: 35,
                    width: 35,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 30,),
                  Container(
                    height: 40,
                    width: 40,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),

            ],
          )
          )
                    );
  }
}
class about extends StatelessWidget {
  //final Animal info;
  const about({super.key, });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('A propos'),
          titleTextStyle: const TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold),
          //leading: IconButton(onPressed: (){}, icon: Icon(Icons.menu, color: Colors.black,)),
          actions: const <Widget>[
            //IconButton(onPressed: (){}, icon: const Icon(Icons.search)),
          ]),
      //IconButton(onPressed: (){}, icon: Icon(Icons.search, color: Colors.black,))
      body://Padding(padding: EdgeInsets.all(5),
      SingleChildScrollView(
        child: Column(
          //mainAxisAlignment: MainAxisAlignment.center,
          children:  [
            const SizedBox(height: 30,),
            Container(padding: const EdgeInsets.only(left: 20, right: 20),
              child: SizedBox(
                width: 470,
                height: 40,
                child: Row(
                  children: [
                    Column(
                      children: [
                        SizedBox(
                          height: 25,
                          width: 25,),
                      ],
                    ),
                    const SizedBox(width: 10,),
                    Column(
                      children: [
                        SizedBox(
                          width: 410,//MediaQuery.of(context).size.width,
                          height: 40,
                          child:  const Text('Nyimbo Sa Mungu Sa Kihunde', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, wordSpacing: 6),),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10,),
            SizedBox(
              width: 470,
              height: 165,
              child:
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Column(
                    children: [
                      SizedBox(
                        height: 25,
                        width: 25,),
                    ],
                  ),
                  const SizedBox(width: 10,),
                  Column(
                    children: [
                      SizedBox(
                        width: 410,//MediaQuery.of(context).size.width,
                        height: 165,
                        child:  const Text('Cette Application a été conçue dans l’objectif d’aider tout(e) chrétien(e) qui comprend et parle la dialecte KIHUNDE ; à chanter, louer et glorifier Dieu à travers ces cantiques et cela à tout moment et partout où il peut se trouver grâce à son téléphone portable.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20,  wordSpacing: 6),),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10,),
            SizedBox(
              width: 470,
              height: 100,
              child:
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Column(
                    children: [
                      SizedBox(
                        height: 25,
                        width: 25,),
                    ],
                  ),
                  const SizedBox(width: 10,),
                  Column(
                    children: [
                      SizedBox(
                        width: 410,//MediaQuery.of(context).size.width,
                        height: 100,
                        child:  const Text('Si vous voulez nous contacter retrouvez-nous sur : (+243) 977 442 618 ; E-mail : lucienamani309@gmail.com', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20,),),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10,),
            Column(
              children:  [
                SizedBox(
                  width: 410,//MediaQuery.of(context).size.width,
                  height: 100,
                  child:  const Text('    Developed by AMANI BAIBIKA Lucien', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, fontStyle: FontStyle.italic),),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
class liste extends StatelessWidget {
  //final Animal info;
  const liste({super.key, });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('Nyimbo Sa Mungu Sa Kihunde'),
          titleTextStyle: const TextStyle(fontSize: 20, color: Colors.black, fontWeight: FontWeight.bold),
          //leading: IconButton(onPressed: (){}, icon: Icon(Icons.menu, color: Colors.black,)),
          actions: <Widget>[
            IconButton(
              onPressed: () => showSearch(
                context: context,
                delegate: SongSearchDelegate(allSongs: kAllSongs),
              ),
              icon: const Icon(Icons.search),
            ),
          ]),
      //IconButton(onPressed: (){}, icon: Icon(Icons.search, color: Colors.black,))
      body://Padding(padding: EdgeInsets.all(5),
      Container(
        child : Scrollbar(
          thumbVisibility: false,
          thickness: 10,
          radius: const Radius.circular(20),
          scrollbarOrientation: ScrollbarOrientation.right,
          child:
          SingleChildScrollView(
            child: Column(
              //mainAxisAlignment: MainAxisAlignment.center,
              children:  [
                const SizedBox(height: 5,),
                // const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.indigoAccent,
                    foregroundColor: Colors.indigoAccent,
                    radius: 20,
                    child: Text('1', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Ulyoshonde hika yolulu', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.red,
                    radius: 20,
                    child: Text('2', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Anisimire Kitabu kya Mungu', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage1()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.yellow,
                    foregroundColor: Colors.yellow,
                    radius: 20,
                    child: Text('3', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Lola Yesu', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage2()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.green,
                    radius: 20,
                    child: Text('4', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Muhulikye', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage3()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.redAccent,
                    radius: 20,
                    child: Text('5', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Inde atunegenaga Yesu anatutsiyire?', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage4()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.green,
                    radius: 20,
                    child: Text('6', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Tubabuanana Yesu na bakristu', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage5()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.blueGrey,
                    foregroundColor: Colors.blueGrey,
                    radius: 20,
                    child: Text('7', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Ninakuwetu wotushondelere', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage6()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.black12,
                    foregroundColor: Colors.black12,
                    radius: 20,
                    child: Text('8', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Nbe kiki kyangamilamya?', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage7()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.orange,
                    radius: 20,
                    child: Text('9', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Tutechi undi mwira munene', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage8()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.blueAccent,
                    radius: 20,
                    child: Text('10', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Ingye nyinchi mundu muuma Wetuwasa', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage9()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.brown,
                    foregroundColor: Colors.brown,
                    radius: 20,
                    child: Text('11', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Bwana Yesu abawicha', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage10()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.deepOrangeAccent,
                    foregroundColor: Colors.deepOrangeAccent,
                    radius: 20,
                    child: Text('12', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Nahikire kwa Yesu Mulamya', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage11()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.pink,
                    foregroundColor: Colors.pink,
                    radius: 20,
                    child: Text('13', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Munganga alengitse boshe Chuba ali hano', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage12()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.purple,
                    foregroundColor: Colors.purple,
                    radius: 20,
                    child: Text('14', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Twanikire amutsi wa Mungu', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage13()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.pinkAccent,
                    foregroundColor: Colors.pinkAccent,
                    radius: 20,
                    child: Text('15', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Ind\'atokaga mu mbingu?', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage14()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.purpleAccent,
                    foregroundColor: Colors.purpleAccent,
                    radius: 20,
                    child: Text('16', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Kinsi wangashonda', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage15()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.deepPurple,
                    radius: 20,
                    child: Text('17', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Nitsiyire Yesu', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage16()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.deepOrange,
                    foregroundColor: Colors.deepOrange,
                    radius: 20,
                    child: Text('18', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Yesu yewene ananitsiyire', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage17()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.black26,
                    foregroundColor: Colors.black26,
                    radius: 20,
                    child: Text('19', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Mbeni Mwametama na bya bibi?', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage18()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.lightGreen,
                    foregroundColor: Colors.lightGreen,
                    radius: 20,
                    child: Text('20', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Mumumfire Bwana Yesu', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage19()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.indigoAccent,
                    foregroundColor: Colors.indigoAccent,
                    radius: 20,
                    child:  Text('21', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Muhike imwe yamuhulikye', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage20()) ),
                ),
                //SizedBox(height: 10,),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.red,
                    radius: 20,
                    child: Text('22', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Nalamibwa na Mulamya', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage21()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.yellow,
                    foregroundColor: Colors.yellow,
                    radius: 20,
                    child: Text('23', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Twegende wikala yoluulu', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage22()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.green,
                    radius: 20,
                    child: Text('24', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Mwete wani asimire', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage23()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.redAccent,
                    radius: 20,
                    child: Text('25', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Mwatsi wa Mungu muhulikyeo', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage24()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.green,
                    radius: 20,
                    child: Text('26', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Yatupfule ula mwatsi Yesu', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage25()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.blueGrey,
                    foregroundColor: Colors.blueGrey,
                    radius: 20,
                    child: Text('27', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Wiche kwa Mulamya', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage26()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.black12,
                    foregroundColor: Colors.black12,
                    radius: 20,
                    child: Text('28', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Niumfire Nunakwetu Anegena', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage27()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.orange,
                    radius: 20,
                    child: Text('29', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Mwiche kwa Yesu, nimutitinde', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=> const affichage28()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.blueAccent,
                    radius: 20,
                    child: Text('30', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Yesu anibirangira, Mulenge akwirire', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage29()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.brown,
                    foregroundColor: Colors.brown,
                    radius: 20,
                    child: Text('31', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Lwa lutsi lwa mu mbingu', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage30()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.deepOrangeAccent,
                    foregroundColor: Colors.deepOrangeAccent,
                    radius: 20,
                    child: Text('32', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Tuumfire mwatsi uyu', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage31()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.pink,
                    foregroundColor: Colors.pink,
                    radius: 20,
                    child: Text('33', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Bwana naumfa mwatsi', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage32()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.purple,
                    foregroundColor: Colors.purple,
                    radius: 20,
                    child: Text('34', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Katika mwe bera', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage33()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.pinkAccent,
                    foregroundColor: Colors.pinkAccent,
                    radius: 20,
                    child: Text('35', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Yesu anashonda mbu tukoletse', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage34()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.purpleAccent,
                    foregroundColor: Colors.purpleAccent,
                    radius: 20,
                    child: Text('36', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Yesu unishungye kandie', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage35()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.deepPurple,
                    radius: 20,
                    child: Text('37', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Niri mundu wawe', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage36()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.deepOrange,
                    foregroundColor: Colors.deepOrange,
                    radius: 20,
                    child: Text('38', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Mwira wetu ni munene', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage37()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.black26,
                    foregroundColor: Colors.black26,
                    radius: 20,
                    child: Text('39', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Yesu, Mulamya', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage38()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:  const CircleAvatar(
                    backgroundColor: Colors.lightGreen,
                    foregroundColor: Colors.lightGreen,
                    radius: 20,
                    child: Text('40', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:  const Text('Imoga lingi mo kiromo', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:  const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=> const affichage39()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.blueAccent,
                    radius: 20,
                    child: Text('41', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Nge twawimbe lwimbo', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage40()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.brown,
                    foregroundColor: Colors.brown,
                    radius: 20,
                    child: Text('42', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Bwana Yesu ungwatirire', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage41()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.deepOrangeAccent,
                    foregroundColor: Colors.deepOrangeAccent,
                    radius: 20,
                    child: Text('43', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Hofi na musalaba', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage42()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.pink,
                    foregroundColor: Colors.pink,
                    radius: 20,
                    child: Text('44', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title: const Text('Niutikiubahe kinwa kandi', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle: const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage43()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.purple,
                    foregroundColor: Colors.purple,
                    radius: 20,
                    child: Text('45', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Naumfire kula Yesu', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage44()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.pinkAccent,
                    foregroundColor: Colors.pinkAccent,
                    radius: 20,
                    child: Text('46', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Niwete Mulamya mbuya', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage45()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.purpleAccent,
                    foregroundColor: Colors.purpleAccent,
                    radius: 20,
                    child: Text('47', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Aniwimba lwimbo', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage46()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.deepPurple,
                    radius: 20,
                    child: Text('48', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('We lukanga lwa kwa mira', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage47()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.deepOrange,
                    foregroundColor: Colors.deepOrange,
                    radius: 20,
                    child: Text('49', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Nangashonda Yesu', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage48()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.black26,
                    foregroundColor: Colors.black26,
                    radius: 20,
                    child: Text('50', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Ngye nabaga naherire', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage49()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.lightGreen,
                    foregroundColor: Colors.lightGreen,
                    radius: 20,
                    child: Text('51', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Ndangiganya mo bihuo', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage50()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.indigoAccent,
                    foregroundColor: Colors.indigoAccent,
                    radius: 20,
                    child:  Text('52', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Amuliki ametoka', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage51()) ),
                ),
                //SizedBox(height: 10,),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.red,
                    radius: 20,
                    child: Text('53', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Mbende wawicha iwimirira', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage52()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.yellow,
                    foregroundColor: Colors.yellow,
                    radius: 20,
                    child: Text('54', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Mbeni uli na burayi', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage53()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.green,
                    radius: 20,
                    child: Text('55', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Yesu ni mwami wani munene', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage54()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.redAccent,
                    radius: 20,
                    child: Text('56', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Emwatsi wa Mungu ahika', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage55()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.green,
                    radius: 20,
                    child: Text('57', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('He Yesu Kristu ni mwami wani', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage56()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.blueGrey,
                    foregroundColor: Colors.blueGrey,
                    radius: 20,
                    child: Text('58', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Arelama likwirire', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage57()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.black12,
                    foregroundColor: Colors.black12,
                    radius: 20,
                    child: Text('59', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Kondi ko nandi niwichire', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage58()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.orange,
                    radius: 20,
                    child: Text('60', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Mbe binwa kibi bye shalima', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage59()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.blueAccent,
                    radius: 20,
                    child: Text('61', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Twimbe amwatsi wa Yesu', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage60()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.brown,
                    foregroundColor: Colors.brown,
                    radius: 20,
                    child: Text('62', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Nabere nahika', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage61()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.deepOrangeAccent,
                    foregroundColor: Colors.deepOrangeAccent,
                    radius: 20,
                    child: Text('63', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Yesuho remoa rani', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage62()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.pink,
                    foregroundColor: Colors.pink,
                    radius: 20,
                    child: Text('64', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('We Mutima Mutakatifu', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage63()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.purple,
                    foregroundColor: Colors.purple,
                    radius: 20,
                    child: Text('65', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Anshonde kwimitsa', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage64()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.pinkAccent,
                    foregroundColor: Colors.pinkAccent,
                    radius: 20,
                    child: Text('66', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Ninechi njira nguma', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage65()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.purpleAccent,
                    foregroundColor: Colors.purpleAccent,
                    radius: 20,
                    child: Text('67', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Ngye mugendi na mugeni', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage66()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.deepPurple,
                    radius: 20,
                    child: Text('68', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Ulo nemirira Mungu', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage67()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.deepOrange,
                    foregroundColor: Colors.deepOrange,
                    radius: 20,
                    child: Text('69', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Ndi mwa njira ya mu mbingu', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage68()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.black26,
                    foregroundColor: Colors.black26,
                    radius: 20,
                    child: Text('70', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Tsene relama ramebuulwa', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage69()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.lightGreen,
                    foregroundColor: Colors.lightGreen,
                    radius: 20,
                    child: Text('71', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Tunechi lwichi lubuya', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage70()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.brown,
                    foregroundColor: Colors.brown,
                    radius: 20,
                    child: Text('72', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Ngye ndi mugeni hano', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage71()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.indigoAccent,
                    foregroundColor: Colors.indigoAccent,
                    radius: 20,
                    child:  Text('73', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Ngye nakushesherage njama', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage72()) ),
                ),
                //SizedBox(height: 10,),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.blueGrey,
                    foregroundColor: Colors.blueGrey,
                    radius: 20,
                    child: Text('74', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Tupfule mwatsi uyu', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage73()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.black38,
                    foregroundColor: Colors.black38,
                    radius: 20,
                    child: Text('75', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Yesuwe wanipfirage \'ngye', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage74()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.green,
                    radius: 20,
                    child: Text('76', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Kyendehika kiro kiwe', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage75()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.redAccent,
                    radius: 20,
                    child: Text('77', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Yesu atupfirage \'twe', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage76()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.black45,
                    foregroundColor: Colors.black45,
                    radius: 20,
                    child: Text('78', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Tuwimbe mwatsi wa Yesu', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage77()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.blueGrey,
                    foregroundColor: Colors.blueGrey,
                    radius: 20,
                    child: Text('79', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Tuwimanire Yesu', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage78()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.black12,
                    foregroundColor: Colors.black12,
                    radius: 20,
                    child: Text('80', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Mungu ali hano tsene', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage79()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.indigo,
                    radius: 20,
                    child: Text('81', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Yesu Mulamya', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage80()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.blueAccent,
                    radius: 20,
                    child: Text('82', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Ebinwa bya Mungu Tata', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage81()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.brown,
                    foregroundColor: Colors.brown,
                    radius: 20,
                    child: Text('83', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Mwa kitabu kya Munguho', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage82()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.deepOrangeAccent,
                    foregroundColor: Colors.deepOrangeAccent,
                    radius: 20,
                    child: Text('84', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Kolera Mungu kushe', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage83()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.pink,
                    foregroundColor: Colors.pink,
                    radius: 20,
                    child: Text('85', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Mungu endetsiha ngoma', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage84()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.purple,
                    foregroundColor: Colors.purple,
                    radius: 20,
                    child: Text('86', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Tutole yo bushondotsi', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage85()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.pinkAccent,
                    foregroundColor: Colors.pinkAccent,
                    radius: 20,
                    child: Text('87', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Bwamekya, butakiri kiro', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage86()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.purpleAccent,
                    foregroundColor: Colors.purpleAccent,
                    radius: 20,
                    child: Text('88', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Asa ngunga sa Masiya', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage87()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.deepPurple,
                    radius: 20,
                    child: Text('89', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Nitwagenda chuba, tukolere Mungu', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage88()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.deepOrange,
                    foregroundColor: Colors.deepOrange,
                    radius: 20,
                    child: Text('90', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Emirimo yetu yoshe', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage89()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.black26,
                    foregroundColor: Colors.black26,
                    radius: 20,
                    child: Text('91', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Niutikishondere Yesu Mwa katika bapfu', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage90()) ),
                ),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.lightGreen,
                    foregroundColor: Colors.lightGreen,
                    radius: 20,
                    child: Text('92', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Mbe mwa kiro regesha', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage91()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.brown,
                    foregroundColor: Colors.brown,
                    radius: 20,
                    child: Text('93', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('He kubaba ne \'moga koluulu', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage92()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.indigoAccent,
                    foregroundColor: Colors.indigoAccent,
                    radius: 20,
                    child:  Text('94', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Ate neki kwa babula', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage93()) ),
                ),
                //SizedBox(height: 10,),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.blueGrey,
                    foregroundColor: Colors.blueGrey,
                    radius: 20,
                    child: Text('95', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Kuli kihuo, twichi ku kibuya', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage94()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.black38,
                    foregroundColor: Colors.black38,
                    radius: 20,
                    child: Text('96', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Yoluulu kwawa Mungu', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage95()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.green,
                    radius: 20,
                    child: Text('97', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Muli \'moga linene mu mbingu', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage96()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.redAccent,
                    radius: 20,
                    child: Text('98', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Kunaba nyumba nguma', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage97()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.black45,
                    foregroundColor: Colors.black45,
                    radius: 20,
                    child: Text('99', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Kiro kya remoa', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage98()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.blueGrey,
                    foregroundColor: Colors.blueGrey,
                    radius: 20,
                    child: Text('100', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Makyerakyera makwirire', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage99()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.black12,
                    foregroundColor: Colors.black12,
                    radius: 20,
                    child: Text('101', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Kiro Mwami wetu Yesu', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage100()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.indigo,
                    radius: 20,
                    child: Text('102', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Namebonekya kalamo', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage101()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.blueAccent,
                    radius: 20,
                    child: Text('103', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Yesu ananiwatirira', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage102()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.brown,
                    foregroundColor: Colors.brown,
                    radius: 20,
                    child: Text('104', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Mungu ho yonatushalimya', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage103()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.deepOrangeAccent,
                    foregroundColor: Colors.deepOrangeAccent,
                    radius: 20,
                    child: Text('105', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Mungu ho ye butsibu bwetu', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Nyimbo za Wokovu N°. 171', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage104()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.pink,
                    foregroundColor: Colors.pink,
                    radius: 20,
                    child: Text('106', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Retsina ra Yesu nitsiyirero', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('"Ni jina moja nalipenda mno"', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage105()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.purple,
                    foregroundColor: Colors.purple,
                    radius: 20,
                    child: Text('107', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Yesu anegenire mbu ndi mulumuna', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('"Mungu ashukuriwe"', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage106()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.pinkAccent,
                    foregroundColor: Colors.pinkAccent,
                    radius: 20,
                    child: Text('108', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Ngye ndi mukristu ko biro byoshe', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Nyimbo za Wokovu N°. 131', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage107()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.purpleAccent,
                    foregroundColor: Colors.purpleAccent,
                    radius: 20,
                    child: Text('109', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Mulamya atuhere\'moa Linene', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Nyimbo za Wokovu N°. 141', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage108()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.deepPurple,
                    radius: 20,
                    child: Text('110', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Mu njira nyingi mo natsukaga', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Nyimbo za Wokovu N°. 142', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage109()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                //==================================================
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.deepOrange,
                    foregroundColor: Colors.deepOrange,
                    radius: 20,
                    child: Text('111', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Niwete kalamo ka kashngi kale', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Nyimbo za Wokovu N°. 149', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage110()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.black26,
                    foregroundColor: Colors.black26,
                    radius: 20,
                    child: Text('112', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('We mwirani, siga buba', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Nyimbo za Wokovu N°. 154', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage111()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.lightGreen,
                    foregroundColor: Colors.lightGreen,
                    radius: 20,
                    child: Text('113', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Ndaane sa Tata Mungu', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Nyimbo za Wokovu N°. 163', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage112()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.brown,
                    foregroundColor: Colors.brown,
                    radius: 20,
                    child: Text('114', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Arebaho ra kwa kihuo', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Nyimbo za Wokovu N°. 173', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage113()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.indigoAccent,
                    foregroundColor: Colors.indigoAccent,
                    radius: 20,
                    child:  Text('115', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Reshwa ra Mungu ramewera', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Nyimbo za Wokovu N°. 175', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage114()) ),
                ),
                //SizedBox(height: 10,),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.blueGrey,
                    foregroundColor: Colors.blueGrey,
                    radius: 20,
                    child: Text('116', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Yesu atokaga mu mbingu', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Nyimbo za Wokovu N°. 178', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage115()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.black38,
                    foregroundColor: Colors.black38,
                    radius: 20,
                    child: Text('117', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Ninakwetu Yesu atubutsa', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Nyimbo za Wokovu N°. 180', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage116()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.green,
                    radius: 20,
                    child: Text('118', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Malenda makendehwa tsene tsene', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Nyimbo za Wokovu N°. 262', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage117()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.redAccent,
                    radius: 20,
                    child: Text('119', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Anshondeya mu mbingu', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Nyimbo za Wokovu N°. 289', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage118()) ),
                ),
                const Divider(height: 1, color: Colors.black12,),
                ListTile(
                  leading:const CircleAvatar(
                    backgroundColor: Colors.black45,
                    foregroundColor: Colors.black45,
                    radius: 20,
                    child: Text('120', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, color: Colors.white),),
                  ),
                  title:const Text('Twendeshungana ne Yesu Mulamya', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.black, fontSize: 18),),
                  subtitle:const Text('Unknown author', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13, color: Colors.lightBlue),),
                  onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context)=>const affichage119()) ),
                ),
              ],
            ),
          ),
        )
      )
    );
  }
}
//Listes des classes pour les chancons
class affichage extends StatelessWidget {
  //final Animal info;
  const affichage({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 1,
      verses: const [
        VerseEntry(
          label: '1',
          text:
              'ULYOSHONDE hika yolulu, Sindera Yesu, Sindera Yesu. Ulyoshonde njira ya mumbingu, Sindera Yesu Kushe.',
        ),
        VerseEntry(
          label: 'R',
          text:
              'Sindera Yesu, Sindera Yesu, Mutongotsi we twe boshe, Sindera Yesu kushe.',
        ),
        VerseEntry(
          label: '2',
          text:
              'Ulyoshonde singa bibi byawe, Sindera Yesu, Sindera Yesu. Niakashua emutima wawe, Sindera Yesu kushe.',
        ),
        VerseEntry(
          label: '3',
          text:
              'Mbeni ebibi byawe biri bingi? Sindera Yesu, Sindera Yesu. Yangakochye tosa byoshe chuba, Sindera Yesu kushe.',
        ),
      ],
    );

    /*
    return Scaffold(
      appBar: AppBar(
          title: const Text('1. Ulyoshonde hika yolulu'),
          titleTextStyle: const TextStyle(fontSize: 20, color: Colors.black, fontWeight: FontWeight.bold),
          //leading: IconButton(onPressed: (){}, icon: Icon(Icons.menu, color: Colors.black,)),
          actions: <Widget>[
            IconButton(onPressed: (){}, icon: const Icon(Icons.share)),
          ]),
      //IconButton(onPressed: (){}, icon: Icon(Icons.search, color: Colors.black,))
      body://Padding(padding: EdgeInsets.all(5),
      // child:
      Column(
        children: [
          const SizedBox(height: 10,),
          Container(
            padding: const EdgeInsets.only(left: 20, right: 20),
            child: SizedBox(
              width: 470,
              height: 75,
              child: Row(
                children: [
                  Column(
                    children: [
                      Container(
                        height: 25,
                        width: 25,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.red,
                        ),
                        child: const Text(' 1', style: TextStyle(fontSize: 20, color: Colors.white),),),
                    ],
                  ),
                  const SizedBox(width: 10,),
                  Column(
                    children: [
                      Container(
                        decoration: const BoxDecoration(color: Colors.white,),
                        width: 410,//MediaQuery.of(context).size.width,
                        height: 90,
                        child:  const Text('ULYOSHONDE hika yolulu, Sindera Yesu, Sindera Yesu. Ulyoshonde njira ya mumbingu, Sindera Yesu Kushe.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                      ),

                    ],
                  ),
                ],
              ),
            ),
          ),
          //SizedBox(height: 10,),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 60,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.blue,
                      ),
                      child: const Text(' R', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 60,
                      child:  const Text('Sindera Yesu, Sindera Yesu, Mutongotsi we twe boshe, Sindera Yesu kushe.', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20, fontStyle: FontStyle.italic, wordSpacing: 6),),
                    ),
                  ],
                ),

              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red,
                      ),
                      child: const Text(' 2', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 90,
                      child:  const Text('Ulyoshonde singa bibi byawe, Sindera Yesu, Sindera Yesu. Niakashua emutima wawe, Sindera Yesu kushe.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red,
                      ),
                      child: const Text(' 3', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 90,
                      child:  const Text('Mbeni ebibi byawe biri bingi? Sindera Yesu, Sindera Yesu. Yangakochye tosa byoshe chuba, Sindera Yesu kushe.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            //foregroundDecoration: BoxDecoration(color: Colors.yellow),
            width: 470,
            height: 20,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(width: 10,),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.blue,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 20,
                      child:  const Text('                                    Mungu Akuashanire!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white, fontStyle: FontStyle.italic),),
                    ),
                  ],
                ),
              ],
            ),
          ),

          //Text('Je suis content de vous voir', style: TextStyle(color:  Colors.brown, fontSize: 20, fontWeight:  FontWeight.bold), ),
          //Text(info.name.toString(), style: TextStyle(color:  Colors.brown, fontSize: 50, fontWeight:  FontWeight.bold), ),
          //Image.asset(info.image.toString(), height: 400, width: 400,)
        ],
      ),
    );
    */
  }
}
class affichage1 extends StatelessWidget {
  //final Animal info;
  const affichage1({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 2,
      verses: const [
        VerseEntry(
          label: '1',
          text:
              'ANISIMIRE kitabu kya Mungu Kinanengena mbu atutsiyire. Ebinwa bino birengitse byoshe. Binwa bya Mungu yonatutsiyire.',
        ),
        VerseEntry(
          label: 'R',
          text:
              'Anisimre, atustiyire, Yesu Masiya, Mwami munene. Anisimire, Atutsiyire, Anitsiyire ingye.',
        ),
        VerseEntry(
          label: '2',
          text:
              'Ingye nabaga emundu herire, Yesu anibirangiraga ingye. Makyera na katikati mwitsimya Ananishondaga, rebanitsiyire.',
        ),
        VerseEntry(
          label: '3',
          text:
              'Yesu atengaga mu mbingu hale, Anitongotsaga, napfire kubi. Yesu apfaga kuniha kalamo, Kureba anichi anitsiyire.',
        ),
        VerseEntry(
          label: '4',
          text:
              'Yesu anihere magala mingi, Anilamitse mo biro byoshe. Shetani ashaga  retsina liwe, Yesu Mutongotsi anitsiyire.',
        ),
      ],
    );

    /*
    return Scaffold(
      appBar: AppBar(
          title: const Text('2. Anisimire Kitabu kya Mungu'),
          titleTextStyle: const TextStyle(fontSize: 20, color: Colors.black, fontWeight: FontWeight.bold),
          //leading: IconButton(onPressed: (){}, icon: Icon(Icons.menu, color: Colors.black,)),
          actions: <Widget>[
            IconButton(onPressed: (){}, icon: const Icon(Icons.share)),
          ]),
      //IconButton(onPressed: (){}, icon: Icon(Icons.search, color: Colors.black,))
      body://Padding(padding: EdgeInsets.all(5),
      // child:
      Column(
        children: [
          const SizedBox(height: 10,),
          Container(
            padding: const EdgeInsets.only(left: 20, right: 20),
            child: SizedBox(
              width: 470,
              height: 75,
              child: Row(
                children: [
                  Column(
                    children: [
                      Container(
                        height: 25,
                        width: 25,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.red,
                        ),
                        child: const Text(' 1', style: TextStyle(fontSize: 20, color: Colors.white),),),
                    ],
                  ),
                  const SizedBox(width: 10,),
                  Column(
                    children: [
                      Container(
                        decoration: const BoxDecoration(color: Colors.white,),
                        width: 410,//MediaQuery.of(context).size.width,
                        height: 90,
                        child:  const Text('ANISIMIRE kitabu kya Mungu Kinanengena mbu atutsiyire. Ebinwa bino birengitse byoshe. Binwa bya Mungu yonatutsiyire.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                      ),

                    ],
                  ),
                ],
              ),
            ),
          ),
          //SizedBox(height: 10,),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.blue,
                      ),
                      child: const Text(' R', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 90,
                      child:  const Text('Anisimre, atustiyire, Yesu Masiya, Mwami munene. Anisimire, Atutsiyire, Anitsiyire ingye.', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20,fontStyle: FontStyle.italic, wordSpacing: 6),),
                    ),
                  ],
                ),

              ],
            ),
          ),

          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red,
                      ),
                      child: const Text(' 2', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 90,
                      child:  const Text('Ingye nabaga emundu herire, Yesu anibirangiraga ingye. Makyera na katikati mwitsimya Ananishondaga, rebanitsiyire.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),

                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red,
                      ),
                      child: const Text(' 3', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 90,
                      child:  const Text('Yesu atengaga mu mbingu hale, Anitongotsaga, napfire kubi. Yesu apfaga kuniha kalamo, Kureba anichi anitsiyire.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),

                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red,
                      ),
                      child: const Text(' 4', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 90,
                      child:  const Text('Yesu anihere magala mingi, Anilamitse mo biro byoshe. Shetani ashaga  retsina liwe, Yesu Mutongotsi anitsiyire.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            //foregroundDecoration: BoxDecoration(color: Colors.yellow),
            width: 470,
            height: 20,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(width: 10,),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.blue,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 20,
                      child:  const Text('                                    Mungu Akuashanire!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white, fontStyle: FontStyle.italic),),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
    */
  }
}
class affichage2 extends StatelessWidget {
  //final Animal info;
  const affichage2({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 3,
      verses: const [
        VerseEntry(
          label: '1',
          text:
              'LOLA Yesu, lola Yesu, lola Yesu chuba. Chuba yamulole Yesu, Lola Yesu chuba.',
        ),
        VerseEntry(
          label: '2',
          text:
              'Akulola, akulola, akulola chuba. Yesu akulola iwe, akulola chuba.',
        ),
        VerseEntry(
          label: '3',
          text:
              'Akushonda, akushonda, akushonda chuba. Yesu akushonda iwe, Akushonda chuba.',
        ),
        VerseEntry(
          label: '4',
          text:
              'Atulanga, atulanga, atulanga chuba. Yesu atulanga itwe, Atulanga chuba.',
        ),
        VerseEntry(
          label: '5',
          text:
              'Umwimire, umwimire, umwimire chuba. Chuba umwimire Yesu, Umwimire Yesu, Umwimire chuba.',
        ),
        VerseEntry(
          label: '6',
          text:
              'Umwimitse, umwimitse, umwimitse chuba. Chuba umwimitse Yesu, Umwimitse chuba.',
        ),
      ],
    );

    /*
    return Scaffold(
      appBar: AppBar(
          title: const Text('3. Lola Yesu'),
          titleTextStyle: const TextStyle(fontSize: 20, color: Colors.black, fontWeight: FontWeight.bold),
          //leading: IconButton(onPressed: (){}, icon: Icon(Icons.menu, color: Colors.black,)),
          actions: <Widget>[
            IconButton(onPressed: (){}, icon: const Icon(Icons.share)),
          ]),
      //IconButton(onPressed: (){}, icon: Icon(Icons.search, color: Colors.black,))
      body://Padding(padding: EdgeInsets.all(5),
      // child:
      Column(
        children: [
          const SizedBox(height: 10,),
          Container(
            padding: const EdgeInsets.only(left: 20, right: 20),
            child: SizedBox(
              width: 470,
              height: 55,
              child: Row(
                children: [
                  Column(
                    children: [
                      Container(
                        height: 25,
                        width: 25,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.red,
                        ),
                        child: const Text(' 1', style: TextStyle(fontSize: 20, color: Colors.white),),),
                    ],
                  ),
                  const SizedBox(width: 10,),
                  Column(
                    children: [
                      Container(
                        decoration: const BoxDecoration(color: Colors.white,),
                        width: 410,//MediaQuery.of(context).size.width,
                        height: 55,
                        child:  const Text('LOLA Yesu, lola Yesu, lola Yesu chuba. Chuba yamulole Yesu, Lola Yesu chuba.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          //SizedBox(height: 10,),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 60,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red,
                      ),
                      child: const Text(' 2', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 60,
                      child:  const Text('Akulola, akulola, akulola chuba. Yesu akulola iwe, akulola chuba.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 55,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red,
                      ),
                      child: const Text(' 3', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 55,
                      child:  const Text('Akushonda, akushonda, akushonda chuba. Yesu akushonda iwe, Akushonda chuba.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 55,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red,
                      ),
                      child: const Text(' 4', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 55,
                      child:  const Text('Atulanga, atulanga, atulanga chuba. Yesu atulanga itwe, Atulanga chuba.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red,
                      ),
                      child: const Text(' 5', style: TextStyle(fontSize: 20, color: Colors.white),),),

                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 90,
                      child:  const Text('Umwimire, umwimire, umwimire chuba. Chuba umwimire Yesu, Umwimire Yesu, Umwimire chuba.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 55,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red,
                      ),
                      child: const Text(' 6', style: TextStyle(fontSize: 20, color: Colors.white),),),

                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 55,
                      child:  const Text('Umwimitse, umwimitse, umwimitse chuba. Chuba umwimitse Yesu, Umwimitse chuba.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),

                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            //foregroundDecoration: BoxDecoration(color: Colors.yellow),
            width: 470,
            height: 20,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(width: 10,),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.blue,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 20,
                      child:  const Text('                                    Mungu Akuashanire!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white, fontStyle: FontStyle.italic),),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
    */
  }
}
class affichage3 extends StatelessWidget {
  //final Animal info;
  const affichage3({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 4,
      verses: [
        VerseEntry(
          label: '1',
          text:
              'MUHULIKYE, muhulikye Mwatsi uwe mubuya. Muumfire binwa biwe, Nimweche mwimira.',
        ),
        VerseEntry(
          label: 'R',
          text:
              'Mumwimitse, mumwimitse Yesu Kristo, mwami wetu. Nimwabwire bandu boshe Binwa biwe bibuya.',
        ),
        VerseEntry(
          label: '2',
          text:
              'Yesu apfiraga nemwe, Atongotsage boshe. Asheshaga na shigama Aualaga imwe.',
        ),
        VerseEntry(
          label: '3',
          text:
              'Apfukaga na mwa lupfu, Yonawete ma magala, Atsiyire kukwirire, Retuha kalamo.',
        ),
        VerseEntry(
          label: '4',
          text:
              'Nimwatinde retsiyira Bindu byoshe bya hoshi. Muyipfutse bindu biri Mwo bwami bwa Mungu.',
        ),
      ],
    );
    /*
    return Scaffold(
      appBar: AppBar(
          title: const Text('4. Muhulikye'),
          titleTextStyle: const TextStyle(fontSize: 20, color: Colors.black, fontWeight: FontWeight.bold),
          //leading: IconButton(onPressed: (){}, icon: Icon(Icons.menu, color: Colors.black,)),
          actions: <Widget>[
            IconButton(onPressed: (){}, icon: const Icon(Icons.share)),
          ]),
      //IconButton(onPressed: (){}, icon: Icon(Icons.search, color: Colors.black,))
      body://Padding(padding: EdgeInsets.all(5),
      // child:
      Column(
        children: [
          const SizedBox(height: 10,),
          Container(
            padding: const EdgeInsets.only(left: 20, right: 20),
            child: SizedBox(
              width: 470,
              height: 75,
              child: Row(
                children: [
                  Column(
                    children: [
                      Container(
                        height: 25,
                        width: 25,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.red,
                        ),
                        child: const Text(' 1', style: TextStyle(fontSize: 20, color: Colors.white),),),
                    ],
                  ),
                  const SizedBox(width: 10,),
                  Column(
                    children: [
                      Container(
                        decoration: const BoxDecoration(color: Colors.white,),
                        width: 410,//MediaQuery.of(context).size.width,
                        height: 90,
                        child:  const Text('MUHULIKYE, muhulikye Mwatsi uwe mubuya. Muumfire binwa biwe, Nimweche mwimira.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          //SizedBox(height: 10,),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.blue,
                      ),
                      child: const Text(' R', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 90,
                      child:  const Text('Mumwimitse, mumwimitse Yesu Kristo, mwami wetu. Nimwabwire bandu boshe Binwa biwe bibuya.', style: TextStyle(fontWeight: FontWeight.normal, wordSpacing: 6, fontSize: 20,fontStyle: FontStyle.italic,),),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 55,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red,
                      ),
                      child: const Text(' 2', style: TextStyle(fontSize: 20, color: Colors.white),),),

                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 55,
                      child:  const Text('Yesu apfiraga nemwe, Atongotsage boshe. Asheshaga na shigama Aualaga imwe.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),

                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 55,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red,
                      ),
                      child: const Text(' 3', style: TextStyle(fontSize: 20, color: Colors.white),),),

                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 55,
                      child:  const Text('Apfukaga na mwa lupfu, Yonawete ma magala, Atsiyire kukwirire, Retuha kalamo.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red,
                      ),
                      child: const Text(' 4', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 90,
                      child:  const Text('Nimwatinde retsiyira Bindu byoshe bya hoshi. Muyipfutse bindu biri Mwo bwami bwa Mungu.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            //foregroundDecoration: BoxDecoration(color: Colors.yellow),
            width: 470,
            height: 20,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(width: 10,),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.blue,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 20,
                      child:  const Text('                                    Mungu Akuashanire!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white, fontStyle: FontStyle.italic),),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
    */
  }
}
class affichage4 extends StatelessWidget {
  //final Animal info;
  const affichage4({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 5,
      verses: [
        VerseEntry(
          label: '1',
          text:
              'INDE atunegenaga Yesu anatutsiyire? Mungu atunegenaga Katika kitabu kiwe.',
        ),
        VerseEntry(
          label: 'R',
          text:
              'Atutsiyire, Atutsuyire, Atutsuyire, Kitabu kinegena.',
        ),
        VerseEntry(
          label: '2',
          text:
              'Apfaga tushondolaga, Echaga mu njia mbuya. Twangakochya imwimitsa, Nitwehika yolulu.',
        ),
        VerseEntry(
          label: '3',
          text:
              'Yesu ali na magala Metuwasa itwe boshe. Kuwikala hano kushe, Nitwakinda kinsi kibi.',
        ),
        VerseEntry(
          label: '4',
          text:
              'Yesu anatsiyirebo, bali bana bewe boshe, Iye heyobatwalabo Kuwikala naye kandi.',
        ),
      ],
    );
    /*
    return Scaffold(
      appBar: AppBar(
          title: const Text('5. Inde atunegenaga Yesu anatutsiyire?'),
          titleTextStyle: const TextStyle(fontSize: 20, color: Colors.black, fontWeight: FontWeight.bold),
          //leading: IconButton(onPressed: (){}, icon: Icon(Icons.menu, color: Colors.black,)),
          actions: <Widget>[
            IconButton(onPressed: (){}, icon: const Icon(Icons.share)),
          ]),
      //IconButton(onPressed: (){}, icon: Icon(Icons.search, color: Colors.black,))
      body://Padding(padding: EdgeInsets.all(5),
      // child:
      Column(
        children: [
          const SizedBox(height: 10,),
          Container(
            padding: const EdgeInsets.only(left: 20, right: 20),
            child: SizedBox(
              width: 470,
              height: 55,
              child: Row(
                children: [
                  Column(
                    children: [
                      Container(
                        height: 25,
                        width: 25,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.red,
                        ),
                        child: const Text(' 1', style: TextStyle(fontSize: 20, color: Colors.white),),),
                    ],
                  ),
                  const SizedBox(width: 10,),
                  Column(
                    children: [
                      Container(
                        decoration: const BoxDecoration(color: Colors.white,),
                        width: 410,//MediaQuery.of(context).size.width,
                        height: 55,
                        child:  const Text('INDE atunegenaga Yesu anatutsiyire? Mungu atunegenaga Katika kitabu kiwe.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          //SizedBox(height: 10,),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 55,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.blue,
                      ),
                      child: const Text(' R', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 55,
                      child:  const Text('Atutsiyire, Atutsuyire, Atutsuyire, Kitabu kinegena.', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20,fontStyle: FontStyle.italic, wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red,
                      ),
                      child: const Text(' 2', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 90,
                      child:  const Text('Apfaga tushondolaga, Echaga mu njira mbuya. Twangakochya imwimitsa, Nitwehika yolulu.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 55,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red,
                      ),
                      child: const Text(' 3', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 90,
                      child:  const Text('Yesu ali na magala Metuwasa itwe boshe. Kuwikala hano kushe, Nitwakinda kinsi kibi.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 55,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red,
                      ),
                      child: const Text(' 4', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 55,
                      child:  const Text('Yesu anatsiyirebo, bali bana bewe boshe, Iye heyobatwalabo Kuwikala naye kandi.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            //foregroundDecoration: BoxDecoration(color: Colors.yellow),
            width: 470,
            height: 20,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(width: 10,),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.blue,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 20,
                      child:  const Text('                                    Mungu Akuashanire!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white, fontStyle: FontStyle.italic),),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
    */
  }
}
class affichage5 extends StatelessWidget {
  //final Animal info;
  const affichage5({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 6,
      verses: [
        VerseEntry(
          label: '1',
          text:
              'TUBABUANANA Yesu Na bakristu boshe bapfu. Tusimire kwawa Mungu, Tutsiyire ku rekala naye.',
        ),
        VerseEntry(
          label: 'R',
          text:
              'Tubabuanana na Yesu Halaga hakwirire ekutsibu. Na ba bandu boshe bali naye, Tubekala kashangi kaloko.',
        ),
        VerseEntry(
          label: '2',
          text:
              'Baliko bawimba lwimbo, Lwimbo lwa kalamo kahya. Lwimbo lwa Mulamya wetu, Atuulaga twe bandu bewe.',
        ),
        VerseEntry(
          label: '3',
          text:
              'Mungu ali na bukwire, Na mwitsimya ahwere Yesu abekala kyaka, Na twe boshe twegendeba naye.',
        ),
        VerseEntry(
          label: '4',
          text:
              'He kutali na bukoni, Baba liko ni batsibu. Baherwe mubiri muhya, Batikochye ishubepfa kandi.',
        ),
        VerseEntry(
          label: '5',
          text:
              'Bandu imwe muumfire, Lola Yesu mwami menyu. Mwiche chuba, mwa hongerwe, Niyekala na twe bana bewe.',
        ),
      ],
    );
    /*
    return Scaffold(
      appBar: AppBar(
          title: const Text('6. Tubabuanana Yesu na bakristu'),
          titleTextStyle: const TextStyle(fontSize: 20, color: Colors.black, fontWeight: FontWeight.bold),
          //leading: IconButton(onPressed: (){}, icon: Icon(Icons.menu, color: Colors.black,)),
          actions: <Widget>[
            IconButton(onPressed: (){}, icon: const Icon(Icons.share)),
          ]),
      //IconButton(onPressed: (){}, icon: Icon(Icons.search, color: Colors.black,))
      body://Padding(padding: EdgeInsets.all(5),
      // child:
      Column(
        children: [
          const SizedBox(height: 10,),
          Container(
            padding: const EdgeInsets.only(left: 20, right: 20),
            child: SizedBox(
              width: 470,
              height: 75,
              child: Row(
                children: [
                  Column(
                    children: [
                      Container(
                        height: 25,
                        width: 25,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.red,
                        ),
                        child: const Text(' 1', style: TextStyle(fontSize: 20, color: Colors.white),),),
                    ],
                  ),
                  const SizedBox(width: 10,),
                  Column(
                    children: [
                      Container(
                        decoration: const BoxDecoration(color: Colors.white,),
                        width: 410,//MediaQuery.of(context).size.width,
                        height: 90,
                        child:  const Text('TUBABUANANA Yesu Na bakristu boshe bapfu. Tusimire kwawa Mungu, Tutsiyire ku rekala naye.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          //SizedBox(height: 10,),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.blue,
                      ),
                      child: const Text(' R', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 90,
                      child:  const Text('Tubabuanana na Yesu Halaga hakwirire ekutsibu. Na ba bandu boshe bali naye, Tubekala kashangi kaloko.', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20,fontStyle: FontStyle.italic, wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red,
                      ),
                      child: const Text(' 2', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 90,
                      child:  const Text('Baliko bawimba lwimbo, Lwimbo lwa kalamo kahya. Lwimbo lwa Mulamya wetu, Atuulaga twe bandu bewe.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red,
                      ),
                      child: const Text(' 3', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 90,
                      child:  const Text('Mungu ali na bukwire, Na mwitsimya ahwere Yesu abekala kyaka, Na twe boshe twegendeba naye.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red,
                      ),
                      child: const Text(' 4', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 90,
                      child:  const Text('He kutali na bukoni, Baba liko ni batsibu. Baherwe mubiri muhya, Batikochye ishubepfa kandi.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red,
                      ),
                      child: const Text(' 5', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 90,
                      child:  const Text('Bandu imwe muumfire, Lola Yesu mwami menyu. Mwiche chuba, mwa hongerwe, Niyekala na twe bana bewe.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            //foregroundDecoration: BoxDecoration(color: Colors.yellow),
            width: 470,
            height: 20,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(width: 10,),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.blue,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 20,
                      child:  const Text('                                    Mungu Akuashanire!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white, fontStyle: FontStyle.italic),),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
    */
  }
}
class affichage6 extends StatelessWidget {
  //final Animal info;
  const affichage6({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 7,
      verses: [
        VerseEntry(
          label: '1',
          text:
              'NINAKUWETU wotushondelere, Utulanga biro byoshe. We musumba wetu ukwirire, Utuhingye  itwe kushe. Iwe Yesu, Iwe Yesu. Watuulire twe boshe. Iwe Yesu, Iwe Yesu, Itwe tuli bana bawe.',
        ),
        VerseEntry(
          label: '2',
          text:
              'Itwe twashondeba bana bawe, Nitwemitsa Njira yawe. Iwotuganire biro byoshe, Atushondesiga bibi. Iwe Yesu, Iwe Yesu, Utumfire byatuhema Iwe Yesu, Iwe Yesu, Utuwikiritse kushe.',
        ),
        VerseEntry(
          label: '3',
          text:
              'Tubakatsira kushe netwe, Nitwakola binwa byawe. Uwichutse ra mitima yetu, Na magala mawe mangi. Iwe Yesu, Iwe Yesu, Ututsiyire  twe boshe, Iwe Yesu, Iwe Yesu, Utuwase biro byoshe.',
        ),
      ],
    );
    /*
    return Scaffold(
      appBar: AppBar(
          title: const Text('7. Ninakuwetu wotushondelere'),
          titleTextStyle: const TextStyle(fontSize: 20, color: Colors.black, fontWeight: FontWeight.bold),
          //leading: IconButton(onPressed: (){}, icon: Icon(Icons.menu, color: Colors.black,)),
          actions: <Widget>[
            IconButton(onPressed: (){}, icon: const Icon(Icons.share)),
          ]),
      //IconButton(onPressed: (){}, icon: Icon(Icons.search, color: Colors.black,))
      body://Padding(padding: EdgeInsets.all(5),
      // child:
      Column(
        children: [
          const SizedBox(height: 10,),
          Container(
            padding: const EdgeInsets.only(left: 20, right: 20),
            child: SizedBox(
              width: 470,
              height: 125,
              child: Row(
                children: [
                  Column(
                    children: [
                      Container(
                        height: 25,
                        width: 25,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.red,
                        ),
                        child: const Text(' 1', style: TextStyle(fontSize: 20, color: Colors.white),),),
                    ],
                  ),
                  const SizedBox(width: 10,),
                  Column(
                    children: [
                      Container(
                        decoration: const BoxDecoration(color: Colors.white,),
                        width: 410,//MediaQuery.of(context).size.width,
                        height: 140,
                        child:  const Text('NINAKUWETU wotushondelere, Utulanga biro byoshe. We musumba wetu ukwirire, Utuhingye  itwe kushe. Iwe Yesu, Iwe Yesu. Watuulire twe boshe. Iwe Yesu, Iwe Yesu, Itwe tuli bana bawe.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          //SizedBox(height: 10,),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 125,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red,
                      ),
                      child: const Text(' 2', style: TextStyle(fontSize: 20, color: Colors.white),),),

                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 140,
                      child:  const Text('Itwe twashondeba bana bawe, Nitwemitsa Njira yawe. Iwotuganire biro byoshe, Atushondesiga bibi. Iwe Yesu, Iwe Yesu, Utumfire byatuhema Iwe Yesu, Iwe Yesu, Utuwikiritse kushe.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),

                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 125,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red,
                      ),
                      child: const Text(' 3', style: TextStyle(fontSize: 20, color: Colors.white),),),

                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 140,
                      child:  const Text('Tubakwiritsa kushe netwe, Nitwakola binwa byawe. Uwichutse ra mitima yetu, Na magala mawe mangi. Iwe Yesu, Iwe Yesu, Ututsiyire  twe boshe, Iwe Yesu, Iwe Yesu, Utuwase biro byoshe.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            //foregroundDecoration: BoxDecoration(color: Colors.yellow),
            width: 470,
            height: 20,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(width: 10,),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.blue,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 20,
                      child:  const Text('                                    Mungu Akuashanire!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white, fontStyle: FontStyle.italic),),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
    */
  }
}
class affichage7 extends StatelessWidget {
  //final Animal info;
  const affichage7({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 8,
      verses: [
        VerseEntry(
          label: '1',
          text:
              'NBE kiki kyangamilamya? Shigamaho Mulamya. Na reshua mutimani? Shigamaho ya Mulamya.',
        ),
        VerseEntry(
          label: 'R',
          text:
              'Hatali kindi kindu Kyetosa Bibi byani. Byoshe bitangakochya, Shigamaho ya Mulamya.',
        ),
        VerseEntry(
          label: '2',
          text:
              'Kiki kinatose bibi? Shigamaho ya Mulamya. Na retuha na magala? Shigamaho ya Mulamya.',
        ),
        VerseEntry(
          label: '3',
          text:
              'Niutishonde kindi kindu, Shigamaho ya Mulamya. Uhulikye binwa biwe, Shigamaho ya Mulamya.',
        ),
        VerseEntry(
          label: '4',
          text:
              'Ukeshonda ilamibwa, Shigamaho ya Mulamya. Ishashire bibi byawe, Shigamaho ya Mulamya.',
        ),
      ],
    );
    /*
    return Scaffold(
      appBar: AppBar(
          title: const Text('8. Nbe kiki kyangamilamya?'),
          titleTextStyle: const TextStyle(fontSize: 20, color: Colors.black, fontWeight: FontWeight.bold),
          //leading: IconButton(onPressed: (){}, icon: Icon(Icons.menu, color: Colors.black,)),
          actions: <Widget>[
            IconButton(onPressed: (){}, icon: const Icon(Icons.share)),
          ]),
      //IconButton(onPressed: (){}, icon: Icon(Icons.search, color: Colors.black,))
      body://Padding(padding: EdgeInsets.all(5),
      // child:
      Column(
        children: [
          const SizedBox(height: 10,),
          Container(
            padding: const EdgeInsets.only(left: 20, right: 20),
            child: SizedBox(
              width: 470,
              height: 75,
              child: Row(
                children: [
                  Column(
                    children: [
                      Container(
                        height: 25,
                        width: 25,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.red,
                        ),
                        child: const Text(' 1', style: TextStyle(fontSize: 20, color: Colors.white),),),
                    ],
                  ),
                  const SizedBox(width: 10,),
                  Column(
                    children: [
                      Container(
                        decoration: const BoxDecoration(color: Colors.white,),
                        width: 410,//MediaQuery.of(context).size.width,
                        height: 90,
                        child:  const Text('NBE kiki kyangamilamya? Shigamaho Mulamya. Na reshua mutimani? Shigamaho ya Mulamya.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.blue,
                      ),
                      child: const Text(' R', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 90,
                      child:  const Text('Hatali kindi kindu Kyetosa Bibi byani. Byoshe bitangakochya, Shigamaho ya Mulamya.', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20,fontStyle: FontStyle.italic, wordSpacing: 6,),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          //SizedBox(height: 10,),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red,
                      ),
                      child: const Text(' 2', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 90,
                      child:  const Text('Kiki kinatose bibi? Shigamaho ya Mulamya. Na retuha na magala? Shigamaho ya Mulamya.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red,
                      ),
                      child: const Text(' 3', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 90,
                      child:  const Text('Niutishonde kindi kindu, Shigamaho ya Mulamya. Uhulikye binwa biwe, Shigamaho ya Mulamya.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red,
                      ),
                      child: const Text(' 4', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 90,
                      child:  const Text('Ukeshonda ilamibwa, Shigamaho ya Mulamya. Ishashire bibi byawe, Shigamaho ya Mulamya.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            //foregroundDecoration: BoxDecoration(color: Colors.yellow),
            width: 470,
            height: 20,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(width: 10,),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.blue,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 20,
                      child:  const Text('                                    Mungu Akuashanire!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white, fontStyle: FontStyle.italic),),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
    */
  }
}
class affichage8 extends StatelessWidget {
  //final Animal info;
  const affichage8({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 9,
      verses: [
        VerseEntry(
          label: '1',
          text:
              'TUTECHI undi mwira munene, Yesu yewene :|: Hatali undi welamya bandu, Yesu yewene. :|:',
        ),
        VerseEntry(
          label: 'R',
          text:
              'Yesuho yonatwichi kushe, Awichage tulamya itwe. Hatali undi mulamya wetu, Yesu yewene, Yesu yewene.',
        ),
        VerseEntry(
          label: '2',
          text:
              'Mbe undi inde atupfiraga? Yesu yewene. :|: Mbende Yonatutsiyire batya? Yesu yewene. :|:',
        ),
        VerseEntry(
          label: '3',
          text:
              'Hatali undi wangatulanga, Yesu yewene. :|: Ebiro byoshe nianatushunga, Yesu yewene. :|:',
        ),
        VerseEntry(
          label: '4',
          text:
              'Mbende ye nina ebwami bwoshie? Yesu yewene. :|: Emandi moshe mendetsikibwa, Ha bwami buwe bobwendeshiba. :|:',
        ),
      ],
    );
    /*
    return Scaffold(
      appBar: AppBar(
          title: const Text('9. Tutechi undi mwira munene'),
          titleTextStyle: const TextStyle(fontSize: 20, color: Colors.black, fontWeight: FontWeight.bold),
          //leading: IconButton(onPressed: (){}, icon: Icon(Icons.menu, color: Colors.black,)),
          actions: <Widget>[
            IconButton(onPressed: (){}, icon: const Icon(Icons.share)),
          ]),
      //IconButton(onPressed: (){}, icon: Icon(Icons.search, color: Colors.black,))
      body://Padding(padding: EdgeInsets.all(5),
      // child:
      Column(
        children: [
          const SizedBox(height: 10,),
          Container(
            padding: const EdgeInsets.only(left: 20, right: 20),
            child: SizedBox(
              width: 470,
              height: 75,
              child: Row(
                children: [
                  Column(
                    children: [
                      Container(
                        height: 25,
                        width: 25,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.red,
                        ),
                        child: const Text(' 1', style: TextStyle(fontSize: 20, color: Colors.white),),),
                    ],
                  ),
                  const SizedBox(width: 10,),
                  Column(
                    children: [
                      Container(
                        decoration: const BoxDecoration(color: Colors.white,),
                        width: 410,//MediaQuery.of(context).size.width,
                        height: 90,
                        child:  const Text('TUTECHI undi mwira munene, Yesu yewene :|: Hatali undi welamya bandu, Yesu yewene. :|:', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.blue,
                      ),
                      child: const Text(' R', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 90,
                      child:  const Text('Yesuho yonatwichi kushe, Awichage tulamya itwe. Hatali undi mulamya wetu, Yesu yewene, Yesu yewene.', style: TextStyle(fontWeight: FontWeight.normal, wordSpacing: 6,fontSize: 20,fontStyle: FontStyle.italic,),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          //SizedBox(height: 10,),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red,
                      ),
                      child: const Text(' 2', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 90,
                      child:  const Text('Mbe undi inde atupfiraga? Yesu yewene. :|: Mbende Yonatutsiyire batya? Yesu yewene. :|:', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red,
                      ),
                      child: const Text(' 3', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 90,
                      child:  const Text('Hatali undi wangatulanga, Yesu yewene. :|: Ebiro byoshe nianatushunga, Yesu yewene. :|:', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red,
                      ),
                      child: const Text(' 4', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 90,
                      child:  const Text('Mbende ye nina ebwami bwoshie? Yesu yewene. :|: Emandi moshe mendetsikibwa, Ha bwami buwe bobwendeshiba. :|:', style: TextStyle(fontWeight: FontWeight.w300, wordSpacing: 6,fontSize: 20),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            //foregroundDecoration: BoxDecoration(color: Colors.yellow),
            width: 470,
            height: 20,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(width: 10,),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.blue,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 20,
                      child:  const Text('                                    Mungu Akuashanire!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white, fontStyle: FontStyle.italic),),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
    */
  }
}
class affichage9 extends StatelessWidget {
  const affichage9({super.key});

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 10,
      verses: [
        VerseEntry(
          label: '1',
          text:
              'INGYE nyichi mundu muuma Wetuwasa itwe biro byoshe. Iyapfaga kwitulamya, Niatulanga kukwirire. Retsina liwe niye Yesu.',
        ),
        VerseEntry(
          label: 'R',
          text:
              'Mwira munane mi Yesu :|: Aumfire bana bewe, abawasa biro byoshe. Ko mwira munene ni Yesu.',
        ),
        VerseEntry(
          label: '2',
          text:
              'Ngye nabaga mwa njia nyibi, Emunduyo anishunge \'ngye. Atosaga bibi byani, Ingye mbera mwana uwe. Emunduyo ni Yesu, mwira.',
        ),
        VerseEntry(
          label: '3',
          text:
              'Ingye mbera nimutsiyire, Ndanishonda njia nyibi kandi. Nisimire remwimitsa Hoshe hano biro byoshe. Kureba ahera mwirani.',
        ),
      ],
    );
    /*
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '10. Ingye nyinchi mundu muuma Wetuwasa',
          style: TextStyle(
              fontSize: 20, color: Colors.black, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.share)),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            VerseTile(
              label: '1',
              circleColor: Colors.red,
              text:
                  'INGYE nyichi mundu muuma Wetuwasa itwe biro byoshe. Iyapfaga kwitulamya, Niatulanga kukwirire. Retsina liwe niye Yesu.',
              textStyle: const TextStyle(
                  fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),
            ),
            VerseTile(
              label: 'R',
              circleColor: Colors.blue,
              text:
                  'Mwira munane mi Yesu :|: Aumfire bana bewe, abawasa biro byoshe. Ko mwira munene ni Yesu.',
              textStyle: const TextStyle(
                  fontWeight: FontWeight.normal,
                  fontSize: 20,
                  fontStyle: FontStyle.italic,
                  wordSpacing: 6),
            ),
            VerseTile(
              label: '2',
              circleColor: Colors.red,
              text:
                  'Ngye nabaga mwa njira nyibi, Emunduyo anishunge \'ngye. Atosaga bibi byani, Ingye mbera mwana uwe. Emunduyo ni Yesu, mwira.',
              textStyle: const TextStyle(
                  fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),
            ),
            VerseTile(
              label: '3',
              circleColor: Colors.red,
              text:
                  'Ingye mbera nimutsiyire, Ndanishonda njira nyibi kandi. Nisimire remwimitsa Hoshe hano biro byoshe. Kureba ahera mwirani.',
              textStyle: const TextStyle(
                  fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              color: Colors.blue,
              child: const Text(
                'Mungu Akuashanire!',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Colors.white,
                    fontStyle: FontStyle.italic),
              ),
            ),
          ],
        ),
      ),
    );
    */
  }
}
class affichage10 extends StatelessWidget {
  //final Animal info;
  const affichage10({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 11,
      verses: [
        VerseEntry(
          label: '1',
          text:
              'BWANA Yesu abawicha, Niatutwala mu mbingu. Ebakristu bewe boshe Nibabali bamwichi.',
        ),
        VerseEntry(
          label: 'R',
          text:
              'Nga nyenyetsi sa makyera, Twegende ba mo kiromo. Tabekala mlaka yoshe Naye Yesu mu mbingu .',
        ),
        VerseEntry(
          label: '2',
          text:
              'Abashongya bandu bewe Mo bihuo byoshomu. Itwe totumwimirire Tubagenda kuuma.',
        ),
        VerseEntry(
          label: '3',
          text:
              'Kinsi bandu batindire Abya binwa bya Mungu, Batikochye igenda Yoluulu ne Yesu.',
        ),
      ],
    );
    /*
    return Scaffold(
      appBar: AppBar(
          title: const Text('11. Bwana Yesu abawicha'),
          titleTextStyle: const TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold),
          //leading: IconButton(onPressed: (){}, icon: Icon(Icons.menu, color: Colors.black,)),
          actions: <Widget>[
            IconButton(onPressed: (){}, icon: const Icon(Icons.share)),
          ]),
      //IconButton(onPressed: (){}, icon: Icon(Icons.search, color: Colors.black,))
      body://Padding(padding: EdgeInsets.all(5),
      // child:
      Column(
        children: [
          const SizedBox(height: 10,),
          Container(
            padding: const EdgeInsets.only(left: 20, right: 20),
            child: SizedBox(
              width: 470,
              height: 75,
              child: Row(
                children: [
                  Column(
                    children: [
                      Container(
                        height: 25,
                        width: 25,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.red,
                        ),
                        child: const Text(' 1', style: TextStyle(fontSize: 20, color: Colors.white),),),
                    ],
                  ),
                  const SizedBox(width: 10,),
                  Column(
                    children: [
                      Container(
                        decoration: const BoxDecoration(color: Colors.white,),
                        width: 410,//MediaQuery.of(context).size.width,
                        height: 75,
                        child:  const Text('BWANA Yesu abawicha, Niatutwala mu mbingu. Ebakristu bewe boshe Nibabali bamwichi.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.blue,
                      ),
                      child: const Text(' R', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 75,
                      child:  const Text('Nga nyenyetsi sa makyera, Twegende ba mo kiromo. Tabekala mlaka yoshe Naye Yesu mu mbingu .', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20,fontStyle: FontStyle.italic, wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          //SizedBox(height: 10,),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red,
                      ),
                      child: const Text(' 2', style: TextStyle(fontSize: 20, color: Colors.white),),),

                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 75,
                      child:  const Text('Abashongya bandu bewe Mo bihuo byoshomu. Itwe totumwimirire Tubagenda kuuma.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20,wordSpacing: 6),),
                    ),

                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red,
                      ),
                      child: const Text(' 3', style: TextStyle(fontSize: 20, color: Colors.white),),),

                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 75,
                      child:  const Text('Kinsi bandu batindire Abya binwa bya Mungu, Batikochye igenda Yoluulu ne Yesu.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            //foregroundDecoration: BoxDecoration(color: Colors.yellow),
            width: 470,
            height: 20,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(width: 10,),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.blue,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 20,
                      child:  const Text('                                    Mungu Akuashanire!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white, fontStyle: FontStyle.italic),),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
    */
  }
}
class affichage11 extends StatelessWidget {
  //final Animal info;
  const affichage11({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 12,
      verses: const [
        VerseEntry(
          label: '1',
          text:
              'NAHIKIRE kwa Yesu Mulamya, Mbera mgwete kalamo ka Mungu. Nismire Malamya kutsibu, Nimwimitse, ninamutsiyire.',
        ),
        VerseEntry(
          label: 'R',
          text:
              'Namusima, namusima, Yesu Kristo ambere kalamo. Namusima, namusima, Yesu Kristu, Mutongotsi wani.',
        ),
        VerseEntry(
          label: '2',
          text:
              'Bibi byani byabaga binene, Bitosibwa mwa shigama yiwe. Nieneshua mutima kutsibu. Niananiha na magala mewe.',
        ),
        VerseEntry(
          label: '3',
          text:
              'Namemuha emubiri wani, Na ma matwi na bwa bunu kandi. Ku reumfa ebinwa bya Mungu, Na renegne byoshe kubuya.',
        ),
        VerseEntry(
          label: '4',
          text:
              'Namemuha na bishando kandi, Mbu byeregenda mwa nzira yiwe. Nera minwe mbu yikole kushe Amirimo ya Mungu kutsibu.',
        ),
        VerseEntry(
          label: '5',
          text:
              'Abahika mu kiro kiuma, Abatubirangira twe boshe. Nitwebwanana kwawe Mulamya, Nitwekala kashangi kaloko.',
        ),
      ],
    );
    /*
    return Scaffold(
      appBar: AppBar(
          title: const Text('12. Nahikire kwa Yesu mulamya'),
          titleTextStyle: const TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold),
          //leading: IconButton(onPressed: (){}, icon: Icon(Icons.menu, color: Colors.black,)),
          actions: <Widget>[
            IconButton(onPressed: (){}, icon: const Icon(Icons.share)),
          ]),
      //IconButton(onPressed: (){}, icon: Icon(Icons.search, color: Colors.black,))
      body://Padding(padding: EdgeInsets.all(5),
      // child:
      Column(
        children: [
          const SizedBox(height: 10,),
          Container(
            padding: const EdgeInsets.only(left: 20, right: 20),
            child: SizedBox(
              width: 470,
              height: 95,
              child: Row(
                children: [
                  Column(
                    children: [
                      Container(
                        height: 25,
                        width: 25,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.red,
                        ),
                        child: const Text(' 1', style: TextStyle(fontSize: 20, color: Colors.white),),),
                    ],
                  ),
                  const SizedBox(width: 10,),
                  Column(
                    children: [
                      Container(
                        decoration: const BoxDecoration(color: Colors.white,),
                        width: 410,//MediaQuery.of(context).size.width,
                        height: 95,
                        child:  const Text('NAHIKIRE kwa Yesu Mulamya, Mbera mgwete kalamo ka Mungu. Nismire Malamya kutsibu, Nimwimitse, ninamutsiyire.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20,wordSpacing: 6),),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.blue,
                      ),
                      child: const Text(' R', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 75,
                      child:  const Text('Namusima, namusima, Yesu Kristo ambere kalamo. Namusima, namusima, Yesu Kristu, Mutongotsi wani.', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20,fontStyle: FontStyle.italic, wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          //SizedBox(height: 10,),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red,
                      ),
                      child: const Text(' 2', style: TextStyle(fontSize: 20, color: Colors.white),),),

                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 75,
                      child:  const Text('Bibi byani byabaga binene, Bitosibwa mwa shigama yiwe. Nieneshua mutima kutsibu. Niananiha na magala mewe.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),

                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red,
                      ),
                      child: const Text(' 3', style: TextStyle(fontSize: 20, color: Colors.white),),),

                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 75,
                      child:  const Text('Namemuha emubiri wani, Na ma matwi na bwa bunu kandi. Ku reumfa ebinwa bya Mungu, Na renegne byoshe kubuya.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 95,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red,
                      ),
                      child: const Text(' 4', style: TextStyle(fontSize: 20, color: Colors.white),),),

                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 95,
                      child:  const Text('Namemuha na bishando kandi, Mbu byeregenda mwa njira yiwe. Nera minwe mbu yikole kushe Amirimo ya Mungu kutsibu.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red,
                      ),
                      child: const Text(' 5', style: TextStyle(fontSize: 20, color: Colors.white),),),

                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 75,
                      child:  const Text('Abahika mu kiro kiuma, Abatubirangira twe boshe. Nitwebwanana kwawe Mulamya, Nitwekala kashangi kaloko.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            //foregroundDecoration: BoxDecoration(color: Colors.yellow),
            width: 470,
            height: 20,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(width: 10,),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.blue,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 20,
                      child:  const Text('                                    Mungu Akuashanire!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white, fontStyle: FontStyle.italic),),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
    */
  }
}
class affichage12 extends StatelessWidget {
  //final Animal info;
  const affichage12({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 13,
      verses: const [
        VerseEntry(
          label: '1',
          text:
              'MUNGANGA alengitse boshe Chuba ali hano. Ashubeshonda baherire, Yesu ye Mulamya.',
        ),
        VerseEntry(
          label: 'R',
          text:
              'Restsina ra Yesu linene, Retsina ra Mutongotsi wetu, Lirengitse mandi moshe, Yesu Mwami wetu.',
        ),
        VerseEntry(
          label: '2',
          text:
              'Ebibi ni bukoni bubi, Yesu angalamya. Shigama yiwe yangakochya Tosa byoshe Chuba.',
        ),
        VerseEntry(
          label: '3',
          text:
              'Ashondelamya bandu boshe Bali bemirire. Atwere bwa bukoni bwetu Mwa mubiri uwe.',
        ),
        VerseEntry(
          label: '4',
          text:
              'Tumwimirire Bwana Yesu, Tumwimitse hano. Atushashire bibi byetu, Alamitse mwete.',
        ),
      ],
    );
    /*
    return Scaffold(
      appBar: AppBar(
          title: const Text('13. Munganga alengitse boshe Chuba ali hano'),
          titleTextStyle: const TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold),
          //leading: IconButton(onPressed: (){}, icon: Icon(Icons.menu, color: Colors.black,)),
          actions: <Widget>[
            IconButton(onPressed: (){}, icon: const Icon(Icons.share)),
          ]),
      //IconButton(onPressed: (){}, icon: Icon(Icons.search, color: Colors.black,))
      body://Padding(padding: EdgeInsets.all(5),
      // child:
      Column(
        children: [
          const SizedBox(height: 10,),
          Container(
            padding: const EdgeInsets.only(left: 20, right: 20),
            child: SizedBox(
              width: 470,
              height: 75,
              child: Row(
                children: [
                  Column(
                    children: [
                      Container(
                        height: 25,
                        width: 25,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.red,
                        ),
                        child: const Text(' 1', style: TextStyle(fontSize: 20, color: Colors.white),),),
                    ],
                  ),
                  const SizedBox(width: 10,),
                  Column(
                    children: [
                      Container(
                        decoration: const BoxDecoration(color: Colors.white,),
                        width: 410,//MediaQuery.of(context).size.width,
                        height: 75,
                        child:  const Text('MUNGANGA alengitse boshe Chuba ali hano. Ashubeshonda baherire, Yesu ye Mulamya.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20,wordSpacing: 6),),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.blue,
                      ),
                      child: const Text(' R', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 75,
                      child:  const Text('Restsina ra Yesu linene, Retsina ra Mutongotsi wetu, Lirengitse mandi moshe, Yesu Mwami wetu.', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20,fontStyle: FontStyle.italic, wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          //SizedBox(height: 10,),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red,
                      ),
                      child: const Text(' 2', style: TextStyle(fontSize: 20, color: Colors.white),),),

                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 75,
                      child:  const Text('Ebibi ni bukoni bubi, Yesu angalamya. Shigama yiwe yangakochya Tosa byoshe Chuba.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),

                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.red, ),
                      child: const Text(' 3', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 75,
                      child:  const Text('Ashondelamya bandu boshe Bali bemirire. Atwere bwa bukoni bwetu Mwa mubiri uwe.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.red, ),
                      child: const Text(' 4', style: TextStyle(fontSize: 20, color: Colors.white),),),

                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 75,
                      child:  const Text('Tumwimirire Bwana Yesu, Tumwimitse hano. Atushashire bibi byetu, Alamitse mwete.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            //foregroundDecoration: BoxDecoration(color: Colors.yellow),
            width: 470,
            height: 20,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(width: 10,),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.blue,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 20,
                      child:  const Text('                                    Mungu Akuashanire!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white, fontStyle: FontStyle.italic),),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
    */
  }
}
class affichage13 extends StatelessWidget {
  //final Animal info;
  const affichage13({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 14,
      verses: const [
        VerseEntry(
          label: '1',
          text:
              'TWANIKIRE  amutsi wa Mungu Ku misike ya lwichi lubuya. Bamehika batiendepfa kandi, Bamehabwa kalamo katsibu. Analyuko Analyuko, Twanikire amutsi wa Mungu:|:',
        ),
        VerseEntry(
          label: '2',
          text:
              'Twanikire ebera beraga, Batushondoleraga kwa mira. Abawimba isingya kashangi, Banashunga ku Mungu wa nsiyi. Abo uko, Abo uko. Twanikire ebera beraga.',
        ),
        VerseEntry(
          label: '3',
          text:
              'Twanikire Mulamya ulaga, Achochibwaga ku bwishi bwetu. Mutsiyira amebonekera Ku totumwirire kutsibu. Analyuko, Analyuko, Twanikire Mulamya ulaga.',
        ),
        VerseEntry(
          label: '4',
          text:
              'Tuli hano he twashondehika Ku Iwa lwichi lutula kwa mutsi. Twegendeba koshyuko ne bwira, Twendetola emutsi wa Mungu. Analyuko, Analyuko, Twendetola emutsi wa Mungu.',
        ),
      ],
    );
    /*
    return Scaffold(
      appBar: AppBar(
          title: const Text('14. Twanikire amutsi wa Mungu'),
          titleTextStyle: const TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold),
          //leading: IconButton(onPressed: (){}, icon: Icon(Icons.menu, color: Colors.black,)),
          actions: <Widget>[
            IconButton(onPressed: (){}, icon: const Icon(Icons.share)),
          ]),
      //IconButton(onPressed: (){}, icon: Icon(Icons.search, color: Colors.black,))
      body://Padding(padding: EdgeInsets.all(5),
      // child:
      Column(
        children: [
          const SizedBox(height: 10,),
          Container(
            padding: const EdgeInsets.only(left: 20, right: 20),
            child: SizedBox(
              width: 470,
              height: 120,
              child: Row(
                children: [
                  Column(
                    children: [
                      Container(
                        height: 25,
                        width: 25,
                        decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.red, ),
                        child: const Text(' 1', style: TextStyle(fontSize: 20, color: Colors.white),),),
                    ],
                  ),
                  const SizedBox(width: 10,),
                  Column(
                    children: [
                      Container(
                        decoration: const BoxDecoration(color: Colors.white,),
                        width: 410,//MediaQuery.of(context).size.width,
                        height: 120,
                        child:  const Text('TWANIKIRE  amutsi wa Mungu Ku misike ya lwichi lubuya. Bamehika batiendepfa kandi, Bamehabwa kalamo katsibu. Analyuko Analyuko, Twanikire amutsi wa Mungu:|:', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 95,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.red, ),
                      child: const Text(' 2', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 95,
                      child:  const Text('Twanikire ebera beraga, Batushondoleraga kwa mira. Abawimba isingya kashangi, Banashunga ku Mungu wa nsiyi. Abo uko, Abo uko. Twanikire ebera beraga.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 95,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.red, ),
                      child: const Text(' 3', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 95,
                      child:  const Text('Twanikire Mulamya ulaga, Achochibwaga ku bwishi bwetu. Mutsiyira amebonekera Ku totumwirire kutsibu. Analyuko, Analyuko, Twanikire Mulamya ulaga.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),

                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 120,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.red, ),
                      child: const Text(' 4', style: TextStyle(fontSize: 20, color: Colors.white),),),

                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 120,
                      child:  const Text('Tuli hano he twashondehika Ku Iwa lwichi lutula kwa mutsi. Twegendeba koshyuko ne bwira, Twendetola emutsi wa Mungu. Analyuko, Analyuko, Twendetola emutsi wa Mungu.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20, wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            //foregroundDecoration: BoxDecoration(color: Colors.yellow),
            width: 470,
            height: 20,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(width: 10,),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.blue,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 20,
                      child:  const Text('                                    Mungu Akuashanire!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white, fontStyle: FontStyle.italic),),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
    */
  }
}
class affichage14 extends StatelessWidget {
  //final Animal info;
  const affichage14({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 15,
      verses: const [
        VerseEntry(
          label: '1',
          text:
              'IND\'ATOKAGA mu mbingu? Yesu mutongotsi. Inde yawichaga hoshi? Yesu Mutongotsi',
        ),
        VerseEntry(
          label: 'R',
          text:
              'Twimbe mwatsi uwe kushe, Twimbe lwimbo lukwirire. Yesu ahongera banda Ne shigama yiwe.',
        ),
        VerseEntry(
          label: '2',
          text:
              'Inde yabambwaga muti? Yesu Mutongotsi. Atulamye itwe boshe, Yesu Mutongotsi.',
        ),
        VerseEntry(
          label: '3',
          text:
              'Inde yonatushashira? Yesu Mutongotsi. Yonaleta na kalamo, Yesu Mutongotsi.',
        ),
        VerseEntry(
          label: '4',
          text:
              'Inde yobawicha kandi? Yesu Mutongotsi. Echeshongye bandu bewe, Yesu Mutongotsi.',
        ),
      ],
    );
    /*
    return Scaffold(
      appBar: AppBar(
          title: const Text('15. Ind\'atokaga mu mbingu?'),
          titleTextStyle: const TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold),
          //leading: IconButton(onPressed: (){}, icon: Icon(Icons.menu, color: Colors.black,)),
          actions: <Widget>[
            IconButton(onPressed: (){}, icon: const Icon(Icons.share)),
          ]),
      //IconButton(onPressed: (){}, icon: Icon(Icons.search, color: Colors.black,))
      body://Padding(padding: EdgeInsets.all(5),
      // child:
      Column(
        children: [
          const SizedBox(height: 10,),
          Container(
            padding: const EdgeInsets.only(left: 20, right: 20),
            child: SizedBox(
              width: 470,
              height: 75,
              child: Row(
                children: [
                  Column(
                    children: [
                      Container(
                        height: 25,
                        width: 25,
                        decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.red, ),
                        child: const Text(' 1', style: TextStyle(fontSize: 20, color: Colors.white),),),
                    ],
                  ),
                  const SizedBox(width: 10,),
                  Column(
                    children: [
                      Container(
                        decoration: const BoxDecoration(color: Colors.white,),
                        width: 410,//MediaQuery.of(context).size.width,
                        height: 75,
                        child:  const Text('IND\'ATOKAGA mu mbingu? Yesu mutongotsi. Inde yawichaga hoshi? Yesu Mutongotsi', style: TextStyle(fontWeight: FontWeight.w300 ,fontSize: 20,  wordSpacing: 6),),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.blue, ),
                      child: const Text(' R', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 75,
                      child:  const Text('Twimbe mwatsi uwe kushe, Twimbe lwimbo lukwirire. Yesu ahongera banda Ne shigama yiwe.', style: TextStyle(fontWeight: FontWeight.normal, wordSpacing: 6, fontSize: 20, fontStyle: FontStyle.italic),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 55,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.red, ),
                      child: const Text(' 2', style: TextStyle(fontSize: 20, color: Colors.white),),),
                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 55,
                      child:  const Text('Inde yabambwaga muti? Yesu Mutongotsi. Atulamye itwe boshe, Yesu Mutongotsi.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20,  wordSpacing: 6),),
                    ),

                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 55,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.red, ),
                      child: const Text(' 3', style: TextStyle(fontSize: 20, color: Colors.white),),),

                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 55,
                      child:  const Text('Inde yonatushashira? Yesu Mutongotsi. Yonaleta na kalamo, Yesu Mutongotsi.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20,  wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 470,
            height: 75,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      height: 25,
                      width: 25,
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.red, ),
                      child: const Text(' 4', style: TextStyle(fontSize: 20, color: Colors.white),),),

                  ],
                ),
                const SizedBox(width: 10,),
                Column(
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.white,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 75,
                      child:  const Text('Inde yobawicha kandi? Yesu Mutongotsi. Echeshongye bandu bewe, Yesu Mutongotsi.', style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20,  wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            //foregroundDecoration: BoxDecoration(color: Colors.yellow),
            width: 470,
            height: 20,
            child:
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(width: 10,),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      decoration: const BoxDecoration(color: Colors.blue,),
                      width: 410,//MediaQuery.of(context).size.width,
                      height: 20,
                      child:  const Text('                                    Mungu Akuashanire!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white, fontStyle: FontStyle.italic,  wordSpacing: 6),),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
    */
  }
}
class affichage15 extends StatelessWidget {
  //final Animal info;
  const affichage15({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 16,
      verses: const [
        VerseEntry(label: '1', text: 'KINSI wangashonda, Mungwa birangira, Yatupfule mwatsi mo bihuo byoshe, Wangashonde hika, njira yiwe mbuya, Mundu wangashonda, eche.'),
        VerseEntry(label: 'R', text: 'Kinsi wangashonda :|: Yatupfuleo ko bitwa na mo bihya. Mulamya wetu atubirangira itwe, Mundu wangashonda, eche.'),
        VerseEntry(label: '2', text: 'Kinsi wangashonda, chuba niatikale, Aishoge nyumba kushe, awingire. Mulamya yenawene njira ya rehika, Mundu wangashonda, eche.'),
        VerseEntry(label: '3', text: 'Kinsi wangashonda, Mungu abulatyo Kwawe kinsi mundu mo bihuo byoshe. Mundu wangashonda ahabwe kalamo, Mundu wangashonda, eche.'),
        VerseEntry(label: '4', text: 'Kinsi wangashonda, Mungwa tabinduka Kinwa kwira nsiyi kirawahulaga. Mulamya endekwitsa byoshe kukwirire, Mundu wangashonda, eche.'),
      ],
    );
  }
}
class affichage16 extends StatelessWidget {
  //final Animal info;
  const affichage16({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 17,
      verses: const [
        VerseEntry(label: '1', text: 'NITSIYIRE Yesu,:|: Ku bwisha bwe nsiyi yiwe.'),
        VerseEntry(label: '2', text: 'Aniwasa ingye,:|: Na magala moshe mewe.'),
        VerseEntry(label: '3', text: 'Anubaga lingi,:|: Ku bwishi bwe bibi byani.'),
        VerseEntry(label: '4', text: 'Batyo awicha,:|: Nihabwe kalamo kewe.'),
        VerseEntry(label: '5', text: 'Anilamya ingye,:|: Anishondehema Mungu.'),
        VerseEntry(label: '6', text: 'Ndibamwibirire,:|: Ehoshe munera wani.'),
      ],
    );
  }
}
class affichage17 extends StatelessWidget {
  //final Animal info;
  const affichage17({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 18,
      verses: const [
        VerseEntry(label: '1', text: 'YESU yewene ananitsiyire, Yesu yewene ye mwira mubuya. Anipfirage \'ngye kwa musalaba, Kunishashira, nendosa mwa bibi.'),
        VerseEntry(label: '2', text: 'Yesu yewene ambere kalamo, Yesu yewene ananilamitse. Echaga kwishua mutima wani, Amenichutsa na remoa liwe.'),
        VerseEntry(label: '3', text: 'Yesu yewene mo magala mani, Yesu yewene ninamutsiyire. Mu kindi kiro ninendemushunga, Ninewikala ne Yesu mu mbingu.'),
      ],
    );
  }
}
class affichage18 extends StatelessWidget {
  //final Animal info;
  const affichage18({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 19,
      verses: const [
        VerseEntry(label: '1', text: 'MBENI Mwametama na bya bibi? Mubwire Yesu:|: Yabahongeraga bibi byenu, Mubwire Yesu yewene.'),
        VerseEntry(label: 'R', text: 'Mubwire Yesu:|: Yangabomfira imwe. Hate undi mwira \'linga Yesu, Mubwire Yesu yewene.'),
        VerseEntry(label: '2', text: 'Mukeshonda remwimitsa Yesu, Mubwire Yesu:|: Iyashonda \'baha mwete muhya, Mubwire Yesu yewene.'),
        VerseEntry(label: '3', text: 'Mukewata bibi na bukoni, Mubwire Yesu:|: Ali na magala mabelamya, Mubwire Yesu yewene.'),
      ],
    );
  }
}
class affichage19 extends StatelessWidget {
  //final Animal info;
  const affichage19({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 20,
      verses: const [
        VerseEntry(label: '1', text: 'MUMUMFIRE Bwana Yesu, Ababutsa imwe tsene. Ali hofi na mutima, Mumumbwire awingire.'),
        VerseEntry(label: 'R', text: 'Mumfirire Yesu tsene, Mumukingulire mwete. Nimutirindire kandi, Muhikire kwawe tsene.'),
        VerseEntry(label: '2', text: 'Biro byoshe niamutsina, Niamukola kinsi kindu. Mwamuwibirire Yesu, Iye yowabapfiraga.'),
        VerseEntry(label: '3', text: 'Munabula: Mbu twehika, Tukaumfa binwa biwe. Muganitse munobwire, Mwangakochya ipfa chuba.'),
        VerseEntry(label: '4', text: 'Handu hewe hakwirire, Mungu ababirangira. Byoshe abibakulula, Muwingire chuba chuba.'),
        VerseEntry(label: '5', text: 'Mumwimitse Yesu tsene, Imwe muli amushonda. Mwendehika kwawa Mungu, Iye abatsiyiremwe.'),
      ],
    );
  }
}
class affichage20 extends StatelessWidget {
  //final Animal info;
  const affichage20({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 21,
      verses: const [
        VerseEntry(label: '1', text: 'MUHIKE imwe yamuhulikye Ko binwa byoshe bya Ninakwetu. He \'twe tunamutsiyire Yesu, Anatsiyire nemwe mwe boshe.'),
        VerseEntry(label: 'R', text: 'Ye Mutongotsi:|: He Yesu Kristu ye mwami wetu ye Mutomgotsi:|: Ira shigama yenatulamya.'),
        VerseEntry(label: '2', text: 'He Yesu yatupfiraga itwe, Ashondeshua mitima yetu. Kandi niatuha mutima uwe, Nitwakochyeba banyaki ye itwe.'),
        VerseEntry(label: '3', text: 'Atunashonde vimitsa Yesu, Mwa njira yiwe ko biro byoshe. Nitwamukolera ko mirimo, Niatwangiritsa magala mewe.'),
      ],
    );
  }
}
class affichage21 extends StatelessWidget {
  //final Animal info;
  const affichage21({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 22,
      verses: const [
        VerseEntry(label: '1', text: 'NALAMIBWA na Mulamya, Nisimire Kukwirire. Ametosa bibi byani, Ameniha na remoa.'),
        VerseEntry(label: 'R', text: 'Yesu, Yesu, Haleluya, Namehika hofi nawe, Yesu, Yesu, Haleluya, Nalamibwa mawe Yesu.'),
        VerseEntry(label: '2', text: 'Mberanshonde wimba kushe Ku remoa rani lingi. Biro byoshe ninditame Ku rewimba lwimbo lwani.'),
        VerseEntry(label: '3', text: 'Emwatsuyu nipfuleo Chuba mo bihuo byoshe. Mungu uniwase kushe, Ngenabwire bandu boshe.'),
        VerseEntry(label: '4', text: 'Yesu abashubehika, Nani ninahika kwawe. Ka kalamo nikamehwa, Nianikingulira lutsi.'),
        VerseEntry(label: '5', text: 'Kandi nendewimba kushe, Mbera mwamwe yoluulu. Ya bomalaika bali. Na ba bandu bewe boshe.'),
      ],
    );
  }
}
class affichage22 extends StatelessWidget {
  //final Animal info;
  const affichage22({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 23,
      verses: const [
        VerseEntry(label: '1', text: 'TWEGENDE wikala yoluulu, Mo nyumba ya Mungu:|: Anyumba yiwe mbuya.'),
        VerseEntry(label: '2', text: 'He Yesu Mulamya analiho, Mo nyumba ya Mungu,:|: Anyumba yiwe mbuya.'),
        VerseEntry(label: '3', text: 'Mutali bukoni yuluulu, Mo nyumba ya Mungu,:|: Anyumba yiwe mbuya.'),
        VerseEntry(label: '4', text: 'Mutali ndibata yoluulu, Mo nyumba ya Mungu:|: Anyumba yiwe mbuya.'),
        VerseEntry(label: '5', text: 'He muli na biryo yoluulu, Mo nyumba ya Mungu,:|: Anyumba yiwe mbuya.'),
      ],
    );
  }
}
class affichage23 extends StatelessWidget {
  //final Animal info;
  const affichage23({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 24,
      verses: const [
        VerseEntry(label: '1', text: 'MWETE wani asimire, Awichire na remoa. Na bwa bonjo bwani buhwa, Yesu aba Mulamya wani.'),
        VerseEntry(label: '2', text: 'Amelamya mwete kushe, Ashashire bibi byoshe. Ingye mbera mwana uwe, Ambera bitwe biwe bingi.'),
        VerseEntry(label: '3', text: 'Ha retsina randikirwe Kwa kitabu kya kalamo. Mbende yangakochya tokya, Yesu yaandikaga roko?'),
        VerseEntry(label: '4', text: 'Mbera nangakochya bula Kwawa Mungu: Mbuli Tata. Yesu anihingya ingye, Nanie ninamwimitsa iye.'),
        VerseEntry(label: '5', text: 'Namesiga bibi byani, Ndanishonda kubi kandi. Yesu yaniboholaga, Yonanilanga kukwirire.'),
        VerseEntry(label: '6', text: 'He mu mbingu abawimba Lwimbo luhya na lubuya. Na mutima niekiritsa: Mbwami, amina, Haleluya.'),
      ],
    );
  }
}
class affichage24 extends StatelessWidget {
  //final Animal info;
  const affichage24({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 25,
      verses: const [
        VerseEntry(label: '1', text: 'MWATSI wa Mungu muhulikyeo, Mungu ashonda abaherire. Bangaba bali bakulukulu, Ne bana boshe anashondabo .'),
        VerseEntry(label: '2', text: 'Imwe mwe boshe he mwaherire, Muhike chuba, mutole shashi. Kiki kyatuma mulindirira? Mungu ashonde balamya chuba.'),
        VerseEntry(label: '3', text: 'Ebiro byoshe munamushaga Mulamya wenyu yabapfiraga. Mutakiende mushaga kandi, Mushube kwawe, abalindire.'),
        VerseEntry(label: '4', text: 'Hatali kindu kyelamya kushe, Bibi bitangatuha remoa. He mwangashona resima liwe, He mwangasiga mirimo mibi.'),
        VerseEntry(label: '5', text: 'He biro byoshe mwanendesima, Kiro mwangapfa nimusimire. Byendeba bityo, he mwangatola Luhembo luwe lwa Mungwa tuha.'),
      ],
    );
  }
}
class affichage25 extends StatelessWidget {
  //final Animal info;
  const affichage25({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 26,
      verses: const [
        VerseEntry(label: '1', text: 'YATUPFULE ula mwatsi Yesu atusigiraga. Yatutwale \'tsina liwe Mo bihuo byoshe muno.'),
        VerseEntry(label: 'R', text: 'Itsina liwe ni linene, Lirengitse mandi moshe. Itsina liwe ni libuya, Remogera biro byoshe.'),
        VerseEntry(label: '2', text: 'Yatupfule mwatsi uwe Kiro twangashekwa lingi. Yesu atulanga kushe, Yatutwale \'tsina liwe.'),
        VerseEntry(label: '3', text: 'Yatupfule mwatsi uwo Kiro twakola mirimo. Nietsibuhye myete yetu, Nitwakochye kola kushe.'),
        VerseEntry(label: '4', text: 'Yatupfule mwatsi uwe, Nitwahema Mungu kushe. Emagala mewe mangi Manakinde bibi byoshe.'),
      ],
    );
  }
}
class affichage26 extends StatelessWidget {
  //final Animal info;
  const affichage26({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 27,
      verses: const [
        VerseEntry(label: '1', text: 'WICHE kwa Mulamya,:|: Chuba, Chuba,:|: Wiche kwa Mulamya.'),
        VerseEntry(label: '2', text: 'Angalamya iwe,:|: Chuba, Chuba,:|: Angalamya iwe.'),
        VerseEntry(label: '3', text: 'Ube umwimire,:|: Chuba, Chuba,:|: Ube umwimire.'),
        VerseEntry(label: '4', text: 'Siga bibi byawe,:|: Chuba, Chuba,:|: Siga bibi byawe.'),
        VerseEntry(label: '5', text: 'Umfe binwa biwe,:|: Chuba, Chuba,:|: Umfe binwa biwe.'),
        VerseEntry(label: '6', text: 'Tola shashi siwe,:|: Chuba, Chuba,:|:  Tola shashi siwe.'),
        VerseEntry(label: '7', text: 'Muhe Yesu mwete,:|: Chuba, Chuba,:|: Muhe Yesu mwete.'),
        VerseEntry(label: '8', text: 'Akulamye mwete,:|: Chuba, Chuba,:|: Akulamye mwete.'),
        VerseEntry(label: '9', text: 'Habwa na kalamo,:|: Chuba, Chuba,:|: Habwa na kalamo.'),
        VerseEntry(label: '10', text: 'Ube na lumoo,:|: Chuba, Chuba,:|: Ube mu muhao.'),
      ],
    );
  }
}
class affichage27 extends StatelessWidget {
  //final Animal info;
  const affichage27({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 28,
      verses: const [
        VerseEntry(label: '1', text: 'NUMPFIRE Nunakwetu Anegena kushe kushe: Mwana wani mutetera, Tola emagala mani.'),
        VerseEntry(label: 'R', text: 'Yesu apfuhaga Mwinda wani mungi, Naminwaga bibi byani, Yesu aniboholaga.'),
        VerseEntry(label: '2', text: 'Ndangakochya ngyenawene, Nameyimenyera kushe. Yesu angakochya  tokya Bibi byaniyenawene.'),
        VerseEntry(label: '3', text: 'Tuti twoshe tunakwitsa, He tutangatosa bibi, Eshigama ya Yesuho, Yangashua mwete yetu.'),
        VerseEntry(label: '4', text: 'Nikeshunga buba bungi Bwishi bibi byani bingi. Nameanikira Yesu, Nisimikya mwete kandi.'),
        VerseEntry(label: '5', text: 'Mwa kiganiro nibapfa Nisimire ngendo nyingi. Kwira nsiyi ya Mulamya, Ninagenda ninsimire.'),
      ],
    );
  }
}
class affichage28 extends StatelessWidget {
  //final Animal info;
  const affichage28({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 29,
      verses: const [
        VerseEntry(label: '1', text: 'MWICHE kwa Yesu, nimutitinde, Atubwerekya njira kutsibu. Anawikere ho tuli hano, Abuherera Mwiche.'),
        VerseEntry(label: 'R', text: 'Mwiche chuba chuba kwawa Yesu, Yangabashashire bibi byoshe. Akawasikya imwe kutsibu, Mukebindule myete.'),
        VerseEntry(label: '2', text: 'Yesu abirangira mwe boshe, Ashondelamya bo baherire. Muli mo bwonjo neri mirimo, Mwiche, mutamukibwe.'),
        VerseEntry(label: '3', text: 'Njira ya Mungu ikingukera, Tutsuke muyo mo kiro muno. Chuba tuwiche, yatushashirwe, Tusige bibi byoshe.'),
        VerseEntry(label: '4', text: 'Ebiro byetu abihwa ohuba, Yesu akinatulindirire, Tola remoa, habwa kalamo, Nimutitinde kandi.'),
      ],
    );
  }
}
class affichage29 extends StatelessWidget {
  //final Animal info;
  const affichage29({super.key, });
  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 30,
      verses: const [
        VerseEntry(label: '1', text: 'YESU anibirangira, Mulenge akwirire. Anibirangira mbu nyiche, Yanihabwe kalamo. Anihika Bwana. Nyangiritse shashi! Ushua mutima kushe, Nimirira shigama.'),
        VerseEntry(label: '2', text: 'Nabihitsa mutimani, Ku retenguha Mungu. He kandi ndangakiubaha Ku bwishi bwa Mulamya. Namehika Bwana, Unihe magala! Anshonda kalamo kawe, Nimirira shigama.'),
        VerseEntry(label: '3', text: 'Yesu anibwira kandi Mbu nimumenye kushe. Nimwimire kukwirire, Nimusingye kustibu. Nendehika Bwana, Wanibirangira. Nendemenya iwe kushe, Nera shigama yawe.'),
      ],
    );
  }
}
class affichage30 extends StatelessWidget {
  //final Animal info;
  const affichage30({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 31,
      verses: const [
        VerseEntry(label: '1', text: 'LWA lutsi lwa mu mbingu tsene Lolwamekingukala. Kya Kyaka Kyahikire kwitwe Kwe nsiyi ya Mulamya.'),
        VerseEntry(label: 'R', text: 'Ni shashi nyingi sanishunga. Yesu ayihingyage \'ngye. Ni kushe, kushoko, Ye lutsi lwa mu mbingu.'),
        VerseEntry(label: '2', text: 'Lwa lutsi lwakingwirwe kushe Ku ba bagereshonda. Tunashashirwe bibi byetu Ku bwishi bwa Mulamya.'),
        VerseEntry(label: '3', text: 'Lwa lutsi lwomo lukwirire Kwe bandu boshe. Bakulukulu neri bana, Na mu so nganda soshe.'),
        VerseEntry(label: '4', text: 'Lwa lutsi lwameshungwa kushe, Nitwawingira chuba. Tusige bibi byetu hale, Nitwalamibwa naye.'),
      ],
    );
  }
}
class affichage31 extends StatelessWidget {
  //final Animal info;
  const affichage31({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 32,
      verses: const [
        VerseEntry(label: '1', text: 'TUUMFIRE mwatsi uyu, Yesu atutongotsaga. Tupfulewo mo bihuo! Yesu atutongotsaga. Kikwirire alyahika Kwe bongumwa na kwe bana. Mwatsi uyu we mogera. Yesu atutongotsaga.'),
        VerseEntry(label: '2', text: 'Atushonde shubewimba, Yesu atutongotsaga. Ni butsibu bwa kwe bolo, Yesu atutongotsaga. Batyo kwa tuboholaga. Yawachaga bulebule. Atuminulaga kushe, Yesu atutongotsaga.'),
        VerseEntry(label: '3', text: 'Mwatsi uyu ni mubuya, Yesu atutongotsaga. Alengitse miatsi yoshe, Yesu atutongotsaga. Tupfulewo tukiriho, Twanitsewo mwa mipfire. Atushondeumfa kandi, Yesu atutongotsaga.'),
        VerseEntry(label: '4', text: 'Imwe muumfewo kushe, Yesu atutongotsaga. Na twe boshe tusimire, Yesu atutongotsaga. Biro bya remoa lingi, Bandu boshe bamemenya Rewimbawo mwa mitima, Yesu atutongotsaga.'),
      ],
    );
  }
}
class affichage32 extends StatelessWidget {
  //final Animal info;
  const affichage32({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 33,
      verses: const [
        VerseEntry(label: '1', text: 'BWANA naumfa mwatsi wa moyu, Kulonalamya ebandwa bashonda Nihikire \'ngye ku rekvimirira, Unishashire, ngewananilamya.'),
        VerseEntry(label: 'R', text: 'Ingye Bwana, Ingye Bwana, Unishashire, ngewananilamya.'),
        VerseEntry(label: '2', text: 'Ninakuwetu, wowete magala, Hatali kindu kye kufunda hano. Wo walamyage babensi ni babi, Unishashire, ngewananilamya.'),
        VerseEntry(label: '3', text: 'Iwe utawete hotalamitsa, Ebindu byoshe binakwikiritsa. Repfa linabanekubaha kandi, Unishashire, ngewananilamya.'),
        VerseEntry(label: '4', text: 'Ekinsi bibi bikeshondenyisa, Iwoli mutsibu we hense byoshe. Iwe oshonde wasikya ebolo, Unishashire, ngewananilamya.'),
      ],
    );
  }
}
class affichage33 extends StatelessWidget {
  //final Animal info;
  const affichage33({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 34,
      verses: const [
        VerseEntry(label: '1', text: 'KATIKA mwe bera ninegenda ne Mulamya. Ngebalama hale, nininali mundu uwe. Hakanebe \'moa lingi, nali bonjo bungi. Anishonde kulikira Yesu kushe.'),
        VerseEntry(label: 'R', text: 'Mitsa,mitsa, nimwimitsa Yesu Hano hoshe, biro byoshe, nimukulikire. Mitsa, mitsa nimwimitse Yesu, Ashondole, nimwimitse, njira mbuya.'),
        VerseEntry(label: '2', text: 'Nikeya ku mfuli ninanyumfirire Yesu, Neri mo migeri ayeyishungya kwingye kandi. Hali mwishi, neri kero, neri bukoni, Ashonde kulikira Yesu kushe.'),
        VerseEntry(label: '3', text: 'Nikeya ku lwichi, neri mwishwa na mu soko, Rewikala kwa ninaba, neri ngebalama. Niganitse ekinweki hano biro byoshe, Kya reshonde kulikira Yesu kushe.'),
      ],
    );
  }
}
class affichage34 extends StatelessWidget {
  //final Animal info;
  const affichage34({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 35,
      verses: const [
        VerseEntry(label: '1', text: 'YESU anashonda mbu tukoletse Mo bihuo muno nga kuno matala. Emwitsimya ali mungi, tukoletse, Iwe, nani, kwa misike yetu yoshe.'),
        VerseEntry(label: '2', text: 'Yesu anashonda mbu tube kyaka. Anechiye ku retala niri buya. Anatutangula retushunga kushe, Iwe, nani kwa misike yetu yoshe.'),
        VerseEntry(label: '3', text: 'Yesu anashonda mbu tupfulewo Mo bihuo ula mwatsi wa Mulamya. Ngebamenya kwali hofi netwe tsene, Iwe, nani, kwa misike yetu yoshe.'),
        VerseEntry(label: '4', text: 'Emwitsimya ali mutsibu hano, Repfa ne relwala, neri bwanjo bungi. Itwe nitwaleta kyaka kya Mulamya, Iwe, nani, kwa misike yetu yoshe .'),
      ],
    );
  }
}
class affichage35 extends StatelessWidget {
  //final Animal info;
  const affichage35({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 36,
      verses: const [
        VerseEntry(label: '1', text: 'YESU unishungye kandi Musalaba wawe. Ndinahabireo nawe, Waninubiraga.'),
        VerseEntry(label: 'R', text: 'Musalaba wawe Yesu, Twanitseo kushe. Wo watupfiraga uko, Ku retushashira.'),
        VerseEntry(label: '2', text: 'Ndangashunga bibi kushe, Ndakulolireko Ku reninubira iro, Nasimire ingye.'),
        VerseEntry(label: '3', text: 'Bibi byani bingi bingi Byakulyatangaga. Kwa rehumbwa rawe lingi Ranilamyage \'ngye.'),
        VerseEntry(label: '4', text: 'Mwa kiranga wabambwaga. Waniboholaga. Nahabwaga Mutongotsi, Weniwatirira.'),
      ],
    );
  }
}
class affichage36 extends StatelessWidget {
  //final Animal info;
  const affichage36({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 37,
      verses: const [
        VerseEntry(label: '1', text: 'NIRI mundu wawe, we Ninakuwetu Nawewikiritsa muelenge. Anshonda mbu ngewanishegetsa, Ninahika hofi nawe.'),
        VerseEntry(label: 'R', text: 'Unihikye ha musikye kwiwe, Ha lubapfu lwachibwaga. Unihikye hamusike kwiwe Bwana, Ninatole nsihi yawe'),
        VerseEntry(label: '2', text: 'Unisiyitse kushe mirimo yawe, Niwaniha mwete mutsibu. Ninakukolera kwa kukwirire, Nga kwa wangashonda iwe.'),
        VerseEntry(label: '3', text: 'Kinsi kashalimo ka rekuhema  Ninamoga mwa mbere yawe. Uniwangiritse ruhusa lwawe. Nibe mwira wawe ingye.'),
        VerseEntry(label: '4', text: 'Nsiyi nyingi kwawa Mulamya wetu, ndetsi namenyata kutsibu. Nibabanahika mu mbingu kandi, nendemenya kushe kushe.'),
      ],
    );
  }
}
class affichage37 extends StatelessWidget {
  //final Animal info;
  const affichage37({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 38,
      verses: const [
        VerseEntry(label: '1', text: 'MWIRA wetu ni munene, Yonatumfirira kushe. Iwe Yesu mo magala Ma rehema retu roshe. Twahushire abuholo. Twabangene ngendo nyingi, Reba twahabire \'bwira Ninakwetu binwa byoshe.'),
        VerseEntry(label: '2', text: 'Ngendo nyingi atushunga Mesiritso mangi mangi. Twangakochye \'wata mwete, Nitwakinde bibi byohse. Yatupfulireo Bwana, Yangakochye tuwasikya, Yangamenye bwolo bwetu Na kwe binwa byoshe biri.'),
        VerseEntry(label: '3', text: 'Tukewata bwonjo bungi, Neri tuketsitoherwa. Tuganitse ekinwekyo, Reba Yesu ali hofi. Ko bihuo byoshe kuno, Na bya binwa byetu byoshe. Yatupfilireo Bwana. Yonatumfirira kushe.'),
      ],
    );
  }
}
class affichage38 extends StatelessWidget {
  //final Animal info;
  const affichage38({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 39,
      verses: const [
        VerseEntry(label: '1', text: 'YESU, Mulamya, uhike hofi, Nani unikululire haloli! Niutinisige kiro na hake, Kiro ku kindi unashibe hofi! Buli na nwishi nikaba kalengyo.'),
        VerseEntry(label: '2', text: 'Yesu Mulamya, uhike hofi, Iwe we nina ansiyi kutsibu. Ingye ndi mubi mbana mubesi, Uhike hofi, yaunishashire! Buli na kiro nikaba kalengyo.'),
        VerseEntry(label: '3', text: 'Yesu Mulamya, uhike hofi, Iwoli mulangi wani mubuya. Ingye ndi muke, niri na mwaolo, uhike hofi, unsibuhiritse! Kuli bitsibu niwaba kalengyo.'),
        VerseEntry(label: '4', text: 'Yesu Mulamya, uhike hofi, Mwa kiganiro mirimo yendehwa! Ingye nashunga ku repfa recha. Uhuke hofi, nimenye rewimba Ku Yesu ni hofi nani kutsibu.'),
      ],
    );
  }
}
class affichage39 extends StatelessWidget {
  //final Animal info;
  const affichage39({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 40,
      verses: const [
        VerseEntry(label: '1', text: 'IMOGA lingi mo kiromo, Kiranilamyagamo Yesu. Ni kwirire nikepfula Emwatsi uwe hoshe hoshe.'),
        VerseEntry(label: 'R', text: 'Ekirwekyo ni kinene, Kiranilamyangamo Yesu. Anihanaga remushunga, Nimuheme kukwirire. Ekirwekyo ni kinene, Kiranilamyagamo Yesu.'),
        VerseEntry(label: '2', text: 'Namelamibwa kukwirire, Nihera mundu uwe tsene. Anibwiraga mbu niwiche, Yaniwikale naye ingye.'),
        VerseEntry(label: '3', text: 'Eratama biro byoshe Ramewingira mwa mutima. Nabere nameumfa batya, Mbu nametosa bibi byawe.'),
        VerseEntry(label: '4', text: 'Niyire batyo biro byoshe, Nimwimirire Yesu kushe. Ninamukolera kutsibu, Ninamwimitsa nirindemfa.'),
      ],
    );
  }
}
class affichage40 extends StatelessWidget {
  //final Animal info;
  const affichage40({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 41,
      verses: const [
        VerseEntry(label: '1', text: 'NGE twawimbe lwimbo Lwa resingya Mungu, Reba mundu amalama tsene. Emunduyu amesiga bibi biwe, Ameshubehika kwawa Mungu.'),
        VerseEntry(label: 'R', text: 'Nyimbo nyingi sa remoa kushe, Itwe nabo malayika boshe. Mungu ametola mundu uwe kandi, Tusimire kushe munobwire.'),
        VerseEntry(label: '2', text: 'Nge twawimbe lwimbo. Lwa resingye Mungu, Twameshunga ula waheraga. Emunduyu ametoka mwa mipfire, Mungu amemuha mwete muhya.'),
        VerseEntry(label: '3', text: 'Nge twawimbe lwimbo Lwa resingya Mungu. Mbingu yoshe inechwire \'moa. Bubuya bwa Mungu bwameshungwa tsene, Na sa shashi samehika kwitwe.'),
        VerseEntry(label: '4', text: 'Nge twawimba lwimbo Lwa resingya Mungu. Emunduyu ashubeba muhya. Mungu ametosa bibi biwe byoshe, Aberangashunge njira nyihya.'),
      ],
    );
  }
}
class affichage41 extends StatelessWidget {
  //final Animal info;
  const affichage41({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 42,
      verses: const [
        VerseEntry(label: '1', text: 'BWANA Yesu ungwatirire Ko sa nyanja se bwishuke! Mwe mihusi ne mpfunda Ne mabale mabishirwe. Bwana Yesu ungwatirire! Wenawene we na mwenge.'),
        VerseEntry(label: '2', text: 'Bwana Yesu ungwatirire! Iwe wo wichikye nyanja. Iwe watsitsage nyanja, Inabanekwikiritsa. Bwana Yesu ungwatirire! Unihe buholo bwawe.'),
        VerseEntry(label: '3', text: 'Bwana Yesu ungwatirire! Ngenatinde bibi byoshe. Hali bingi byenge byenge Biba nenimina ingye. Bwana Yesu ungwatirire! Unibohole kustibu!'),
        VerseEntry(label: '4', text: 'Bwana Yesu ungwatirire! Wo walyatangaga repfa. Nikehika kwa musike, Ngeubaha mwe mwitsimya. Bwana Yesu ungwatirire! Unihikye ira mwawe.'),
      ],
    );
  }
}
class affichage42 extends StatelessWidget {
  //final Animal info;
  const affichage42({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 43,
      verses: const [
        VerseEntry(label: '1', text: 'HOFI na musalaba anshonde wikaleho. Hali kapfupfu aho emwishi ali mungi. Bwikalo ubu bukwirire, Kitulo kya bugende bule. Ko nangatamukira uko, Ko kuli na buholo.'),
        VerseEntry(label: '2', text: 'Hofi na musalaba hohali lushairo. Hohali nsiyi nyingi hauma na bukwire. Hatsenwe ko ku njira mbuya, Ihikire yoluulu. Yo mbuanano ikwirire, Ya Mungu na banyakye.'),
        VerseEntry(label: '3', text: 'Hofi na musalaba anshungabo kutsibu Ko Yesu anubaga, anipfire \'ngye kandi. Ninashalima nalolandyo, Ninaganitsa nsiyi yiwe. Ensiyi yiwe iri nyingi, He bibi byani bingi.'),
        VerseEntry(label: '4', text: 'Hofi na musalaba ha Yesu apfiraga, Anishashire bibi, anihe na kalamo. Nashunga ku remoa chuba, Erirengitse rindi roshe, Nikale ha musike kwiye. Mwa nsiyi ya Mulamya.'),
      ],
    );
  }
}
class affichage43 extends StatelessWidget {
  //final Animal info;
  const affichage43({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 44,
      verses: const [
        VerseEntry(label: '1', text: 'NIUTIKUBAHE kinwa kandi, Mungu anakulanga. Umwimire kwe binwa byoshe, Mungu anakulanga.'),
        VerseEntry(label: 'R', text: 'Mungu anakulanga Kiro ku kindi Mo njira yoshe. Anakulanga kubuya. Umwimirire kutsibu!.'),
        VerseEntry(label: '2', text: 'Mungu awete magala mangi, Mungu anakulanga. Niutikishage kipfupfu kisha, Mungu anakulanga.'),
        VerseEntry(label: '3', text: 'Kiro wakola mirimo mingi, Mungu anakulanga. Hale na bandi ushibe naye, Mungu anakulanga.'),
        VerseEntry(label: '4', text: 'Ukelindeshunga kindu kibi, Mungu anakulanga. Nikitikochye magala mewe, Mungu anakulanga.'),
        VerseEntry(label: '5', text: 'Byoshe bikeche kuwisa iwe, Mungu anakulanga. Mungu aliho musike kwiwe, Mungu anakulanga.'),
      ],
    );
  }
}
class affichage44 extends StatelessWidget {
  //final Animal info;
  const affichage44({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 45,
      verses: const [
        VerseEntry(label: '1', text: 'NAUMFIRE kula Yesu Aendaga kwira nyanja, Amipfumba yanatsira anegena. Akwitsaga kushe kushe, Awasikya bandu boshe, Ninamoga maganitsa Kwiye kwa kinali batyo.'),
        VerseEntry(label: 'R', text: 'Yesu atabindukeye:|: Akinalyalamye bandu, Anashonde baherire. He Yesu atabindukeye  .'),
        VerseEntry(label: '2', text: 'Na kihumahumi nakyo Kyanahera kyahulikya, Mbuhe Yesu ametsuka, kimuhema. Yesu amulamya kushe, Naye nianamoga lingi. Ninamoga naganitsa Kwiwe kwa kinali batyo .'),
        VerseEntry(label: '3', text: 'Ebirema ne bakoni Naba batamire boshe. Neri bandu babi beche kwawa Yesu. Nibahika hofi naye, Nibahabwa magalebo, Ninamoga naganitsa Kwiwe kwa kinali batyo.'),
        VerseEntry(label: '4', text: 'Naumfire kula Yesu Ayiraga amebambwa. Atabaga babamwita kiro hake. Ahemaga Mungu batya: Mbu hoshashirebo kushe. Ninamwoga naganitsa Kwiwe kwa kinali batyo.'),
      ],
    );
  }
}
class affichage45 extends StatelessWidget {
  //final Animal info;
  const affichage45({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 46,
      verses: const [
        VerseEntry(label: '1', text: 'NIWETE Mulamya mbuya, Nabaga nindetsi namenya. He kandi anshondepfulao, Mbwe boshe bamenye mwatsuyo.'),
        VerseEntry(label: 'R', text: 'Eboshe bendemushunga:|: Niwete Mulamya mubuya, Eboshe bendemushunga.'),
        VerseEntry(label: '2', text: 'Mulamya alengitse boshe Ni Yesu mugala wa Mungu. He yonaniluka mwalabo, Naho ingye nindi munduho.'),
        VerseEntry(label: '3', text: 'Shetani anagereshonde Nikikira njira ya Mungu. Nani nininechi kutsibu Ku Mungu yanganiwasikya.'),
        VerseEntry(label: '4', text: 'Ensiyi na mutima wani Anshonde twalirao Yesu. Kureba ra nsiyi ya Yesu Yo mbere yananilamyaga.'),
      ],
    );
  }
}
class affichage46 extends StatelessWidget {
  //final Animal info;
  const affichage46({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 47,
      verses: const [
        VerseEntry(label: '1', text: 'ANIWIMBA lwimbo ko biro bysohe, Lwimbo lubuya lwaniha remoa. Elwimbo lwatoka mwa mutima wani, Elwimbo niye Yesu.'),
        VerseEntry(label: 'R', text: 'Yesu, Yesu, Lwimbo lwani ni Yesu. Aniwimba batya ko biro byoshe: Mbu Yesu, mwami wani!.'),
        VerseEntry(label: '2', text: 'Niwete remoa mwa mutimani, Nimoa ra bandu babetsi bamenya. Ndashonde gingyaro ku bindu bya bashi, Ne remoa niye Yesu.'),
        VerseEntry(label: '3', text: 'Niwete na mwira ali mubuya, Ninechi kustibu ku anitsiyira. Ndanishonde musiga kiro na hake, Ne mwirani niye Yesu.'),
        VerseEntry(label: '4', text: 'Niwete na nyumba mbuya mu mbungu, Na mo kindi kiro nendewikalako. Mu mbingu ndikyendetimana na kibi, Nendeshunga Yesu, mwira.'),
      ],
    );
  }
}
class affichage47 extends StatelessWidget {
  //final Animal info;
  const affichage47({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 48,
      verses: const [
        VerseEntry(label: '1', text: 'WE lukanga lwa kwa mira, Lwaniberekerage ngye. Niyibishe haloliwe, Unishwike kukwirire. Unshashire bibi byani, Unihikye hofi nawe.'),
        VerseEntry(label: '2', text: 'Watubolangwage \'singa, Mbapfu sawe sagalaga. Kwa shigama na kwa mechi, Yanitokeraga ingye, Inshashire bibi byani, Ibe na magala mani.'),
        VerseEntry(label: '3', text: 'Emirimo yani yoshe Itikochye kiro kinwa, Neribwaonjo bwani bungi, Ne rerira biro byoshe. Byoshe bitangamfuhira, Iweho we na mupfuhi.'),
        VerseEntry(label: '4', text: 'Ngyenawene ndi muchene, Iwe wo wanganishokya. Unyambike kukwirire, Niwaniha na magala, Ndiko mwera, unihake, Uketinda ninelaga.'),
        VerseEntry(label: '5', text: 'Na mwa kiro nashondepfa, Kandi ndakitsene kushe. Nasige bihuo bino, Ninahika kwawa Mungu, We lukanga lwa kwa mira, Unibishe kukwirire.'),
      ],
    );
  }
}
class affichage48 extends StatelessWidget {
  //final Animal info;
  const affichage48({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 49,
      verses: const [
        VerseEntry(label: '1', text: 'NANGASHONDA Yesu, mbeni nienitola? Mbeni mwira wani, ingye ngyongerandyo?.'),
        VerseEntry(label: 'R', text: 'Nangashonda Yesu, nimemoga kushe. Anibirangire bake bake boshe.'),
        VerseEntry(label: '2', text: 'Nangashonda Yesu, mbeni nienibwira: Mbu niwecha, wanameba mundu wani?.'),
        VerseEntry(label: '3', text: 'Nangashonda Yesu, mbeni nienyumfira, Kuti niewitaba erehema rani?.'),
        VerseEntry(label: '4', text: 'Nangashonda Yesu, mbeni nienilamya Bibi byoshe byani, nibe mundu uwe?.'),
        VerseEntry(label: '5', text: 'Nangashonda Yesu, mbeni nienilanga Biro byoshe ninalindembika kwawe?'),
        VerseEntry(label: '6', text: 'Mwa kiro mbahika nimushunge kushe, Ninesingya Yesu nabo malayika.'),
      ],
    );
  }
}
class affichage49 extends StatelessWidget {
  //final Animal info;
  const affichage49({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 50,
      verses: const [
        VerseEntry(label: '1', text: 'NGYE nabaga naherire. Ninatsukire mwa bibi. Ndetsi naganitsa Yesu, Iye yanipfirage \'ngye.'),
        VerseEntry(label: 'R', text: 'He Mulamya ahikaga, Aniyiraga murayi. Anishishiraga bibi, Nalamibwa naye kushe.'),
        VerseEntry(label: '2', text: 'Ngye anabaga ndaganitsa Ku kya kiro kyehika. Kya twende tumitsibwamo Ne Ninakuwetu, Mungu.'),
        VerseEntry(label: '3', text: 'Nabaga nametama, Ninahika kwawa Mungu. Anibwira kukwirire, Niananiha na kalamo.'),
        VerseEntry(label: '4', text: 'Nali nasimire kushe, Yesu nianibonekya. Anitamukira kwawe, Iro lirengitse byoshe.'),
      ],
    );
  }
}
class affichage50 extends StatelessWidget {
  //final Animal info;
  const affichage50({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 51,
      verses: const [
        VerseEntry(label: '1', text: 'NDANGIGANYA  mo bihuo muno, Kiro ndangawata bitwe bingi. Ninemitse Yesu biro byoshe. He ne Mungu ali Tata ingye.'),
        VerseEntry(label: '2', text: 'Ndangiganya kiro bya bitsibu. Byangahika na mwa njira yani. Reba Yesu anilanga kushe, Anangwatirira mwa na minwe.'),
        VerseEntry(label: '3', text: 'Ndangiganya kiro nangashunga Ku muyaga mungi hano. Neri \'tsuba likanikolera, Ndibekale hano biro byoshe.'),
        VerseEntry(label: '4', text: 'Ndangiganya kiro naba muke, Ndaganagere shekwa na ba bandu. Ninalya ninakolera Mungu, Ninanendehika yoluulu.'),
        VerseEntry(label: '5', text: 'Ndangiganya kiro nanganaba Ndyanitandayira ku mipfumba. He nindiyiganye, nemba batya, Reba Yesu yobambikya kwawe.'),
      ],
    );
  }
}
class affichage51 extends StatelessWidget {
  //final Animal info;
  const affichage51({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 52,
      verses: const [
        VerseEntry(label: '1', text: 'AMULIKI ametoka, Nabohwerwe ingye tsene. Nashashirwe bibi byani, Nabohwerwe kukwirire.'),
        VerseEntry(label: 'R', text: 'Haleluya, Haleluya, Yesu anipfiraga. Haleluya,Haleluya,Nabohwerwe kukwirire.'),
        VerseEntry(label: '2', text: 'Ngye nabere namesiga Bibi byani, niboholwa. Namehabwa na magala Ma rekinda bibi byoshe.'),
        VerseEntry(label: '3', text: 'Amiriki ya kwa mira Yametoka, nasimire. Bibi byani byatokire, Nalamire kushe ingye.'),
        VerseEntry(label: '4', text: 'Anishondepfula mwatsi Wa kalamo biro byoshe. Anishondesingya Yesu Reba ingye nalamire.'),
      ],
    );
  }
}
class affichage52 extends StatelessWidget {
  //final Animal info;
  const affichage52({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 53,
      verses: const [
        VerseEntry(label: '1', text: 'MBENDE  wawicha iwimirira Yesu, Mulamya mo kiro muno? Mbende wawichepfulao chuba, Ku yamebutwa kushe kandi?'),
        VerseEntry(label: 'R', text: 'Mbende wawicha? Mbende wawicha? Mbende wawichapfula mwatsi? Mbende wawiche wikiritsa chuba? Uyo ni wa Yesu.'),
        VerseEntry(label: '2', text: 'Mbende wawicha itubwerekya, Itwe ensiyi ya Mutongotsi? Mbende wawiche tupfulirao, Mbu Yesu amupfirageye?'),
        VerseEntry(label: '3', text: 'Mbende wawicha iyemwimitsa, Yesu mwa njira ya Mungu Tata? Mbende wawicha iyewindama, Mwa mbere ya Mungu kutsibu?'),
        VerseEntry(label: '4', text: 'Mbende wawicha wimbira Yesu, Chuba hauma ne bandu bewe? Mbende wawiche wikiritsanya, Naba bageresingya Mungu?'),
        VerseEntry(label: '5', text: 'Mbende wawicha yabatisibwe, Emitse Yesu mwa lwichi chuba? Mbende wawichetoka mwa lupfu, Yabe na Mungu biro byoshe.'),
      ],
    );
  }
}
class affichage53 extends StatelessWidget {
  //final Animal info;
  const affichage53({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 54,
      verses: const [
        VerseEntry(label: '1', text: 'MBENI uli na burayi Bwewimitsa Yesu tsene? Kiro wangashekwa lingi Neri shunga ku bitsibu.'),
        VerseEntry(label: '2', text: 'Mbeni wangashonda wicha Kwawa Yesu munobwire? Utawete bwa burayi Mbe rangahwa lite kandi.'),
        VerseEntry(label: '3', text: 'Yesu akaba munene Mwa mutima wawe kushe; Utanganakochye bisha Rewimira rawe kandi.'),
        VerseEntry(label: '4', text: 'Ha rebawa neri nsiyi Ya bihuo iri busha, Aushonde singya Yesu Newimitsa binwa biwe.'),
        VerseEntry(label: '5', text: 'Uyishone kukwirire, Ulioshonde kalamwako. Ukinatindire Mungu, Ubindule munobwire.'),
        VerseEntry(label: '6', text: 'Ushabe na kwa bukwirire Mwa shigama ya Mulamya. Ube na butsibu buwe Bwemwimitsa biro byoshe.'),
        VerseEntry(label: '7', text: 'Ushondole chuba chuba, Wangakochya iyishoga. He olyochochibwa hano, Wendesima ra mwa Mungu.'),
      ],
    );
  }
}
class affichage54 extends StatelessWidget {
  //final Animal info;
  const affichage54({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 55,
      verses: const [
        VerseEntry(label: '1', text: 'YESU ni mwami wani munene, Ananiluka munyakye kandi. Ansima kushe mwa mutimani, Yesu anibohwere kutsibu.'),
        VerseEntry(label: 'R', text: 'Iye yemoa rani newimba, Ninamusingya mo biro byoshe. Iye yendeba ye lwimbo lwani Mu mbingu kandi kashangi kale.'),
        VerseEntry(label: '2', text: 'Tsene nihera nangakochya Musingya kushe ne mutsiyira. Ingye ndi mundu, ndi na muchene. Yesuho ananishokitse \'ngye.'),
        VerseEntry(label: '3', text: 'Anyangiritsa mutima uwe, Nyichya magala mewe kustibu. Mwa mutimani muli muchanwa, Yesu aniwichwitse ansiyi.'),
      ],
    );
  }
}
class affichage55 extends StatelessWidget {
  //final Animal info;
  const affichage55({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 56,
      verses: const [
        VerseEntry(label: '1', text: 'EMWATSI wa Mungu ahika, Omfirwe mo bihuo byoshe. Mwabwirwe ne Mungu mbu mwiche, Mutoke mwe bibi kustibu.'),
        VerseEntry(label: 'R', text: 'Mushube, mushube, Mubindule mitima yenyu. Mushube, mushube, Mutole sa shashi sa Mungu.'),
        VerseEntry(label: '2', text: 'Mukaba mwa mirimo yenyu, Amubirangirwa ne Mungu. Muumfe mulenge wokushe, Abula mbu mushonde Yesu.'),
        VerseEntry(label: '3', text: 'Mwe boshe muwikere hano, Mulamya akibalindire. Ashonde bashashire bibi, Ashondeba mwira we boshe.'),
      ],
    );
  }
}
class affichage56 extends StatelessWidget {
  //final Animal info;
  const affichage56({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 57,
      verses: const [
        VerseEntry(label: '1', text: 'HE Yesu Kristu ni mwami wani, Nimutsiyire kutsibu. Retsina liwero ni linene, Liwete magala mangi, Na binwa biwe binakwirire, He binatsibu nga lukangaho.'),
        VerseEntry(label: 'R', text: 'He hano hano nikere kushe, nitamukire kutsibu.'),
        VerseEntry(label: '2', text: 'Ehandu hano ni hakwirire, Hembisha kuli muyaga. Ngye ndangakochye ubaha kandi Aba balenda bechire. Ebindu byoshe byangabihibwa, He nineshiba, He nineshiba ko lukangoko.'),
        VerseEntry(label: '3', text: 'Nyikere ingye irambashiro Sa bibi byoshe bya hoshi. Ninindishunge mulenda wani, Niatangakochye mbikako. Mulamya wani ananilanga. Alyanahensa shetani hale.'),
        VerseEntry(label: '4', text: 'Ho niri hano andola kushe Ko nyunda soshe sa hale. Ho niri hano natolagaho, Kureba Yesu apfaga. He hano hatali kiro njala, Neri bukoni buteho kandi.'),
      ],
    );
  }
}
class affichage57 extends StatelessWidget {
  //final Animal info;
  const affichage57({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 58,
      verses: const [
        VerseEntry(label: '1', text: 'ARELAMA likwirire Liri nga lwichi lubuya. Alushenda biro byoshe Kwitulera kalamo.'),
        VerseEntry(label: 'R', text: 'Nisimirelo, nisimirelo, Lwichi lwa insiyi ya Mungu,Alushenda biro byoshe, Lwanihikirira ingye.'),
        VerseEntry(label: '2', text: 'Mungu anatutsiyire, Kiro twangamusigeye, Shashi neri nsiyi yiwe Ninali kwe biro byoshe.'),
        VerseEntry(label: '3', text: 'Iwe Yesu, ngutsiyire, Ingye niri mundu wawe. Yanipfule mwatsi wawe, Yangusingye kukwirire.'),
      ],
    );
  }
}
class affichage58 extends StatelessWidget {
  //final Animal info;
  const affichage58({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 59,
      verses: const [
        VerseEntry(label: '1', text: 'Kondi ko nandi niwichire, Ndawete kindu ngyenawene. Wanapfiraga ku rendamya, Ko nyichirendyo Bwanawe.'),
        VerseEntry(label: '2', text: 'Kondi ko nadi ndangakochya, Itosa bibi byani byoshe. Iwonishue kukwirire, Ko nyichirendyo Bwanawe.'),
        VerseEntry(label: '3', text: 'Kondi ko nandi niri mwipfa, Ra sambangano na mu buba. Na mwe bitsibu na mu bwonjo, Ko nyichirendyo Bwanawe.'),
        VerseEntry(label: '4', text: 'Kondi ko nandi ndi muchene, Anishondeba mushoki \'ngye. Anshondetola bindu byawe, Ko nyichirendyo Bwanawe.'),
        VerseEntry(label: '5', text: 'Kondi ko nandi ndangakochye, Shunga ebwami bwawe kushe. Anshonda mbunshungyebo iwe, Ko nyichirendyo Bwanawe.'),
        VerseEntry(label: '6', text: 'Kondi ko nandi hera nsiyi, Yewe ho yekinde bitsibu. Anishondeba mundu wawe, Ko nyichirendyo Bwanawe.'),
      ],
    );
  }
}
class affichage59 extends StatelessWidget {
  //final Animal info;
  const affichage59({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 60,
      verses: const [
        VerseEntry(label: '1', text: 'MBE binwa kibi bye shalima, Bye bandu becha bangaha hano? Bahulikitse kulayira Baritimayo kihumahumi. Bawikiritsa, banegena: Yesu Munasarete yotsuka. Bapfula mwatsi akwirire: Yesu Munasarete yotsuka.'),
        VerseEntry(label: '2', text: 'Munasarete uyu yende, Kwikongya bandu ko myunda yoshe? Munasarete mi Mulamya, Ni Yesu anatsiyire bandu. Bawikiritsa kushe kandi: Yesu Munasarete yotsuka, Mbwe mwatsi uyu akwirire: Yesu Munasarete yotsuka.'),
        VerseEntry(label: '3', text: 'Mo biro byoshe alyagenda, Bakoni boshe bageremoga. Ebabi bamenya kustibu Ku Yesu yangakochye lamyabo. Kihumahumi kihulikya: Yesu Munasarete yotsuka. Amenya kwe humukaleye: Yesu Munasarete yotsuka.'),
        VerseEntry(label: '4', text: 'Ahika hano munobwire, Ashonde tulamya bibi byetu. Tumwimire Yesu chuba, Atetsi ashubetsuka kandi. Tuhabwe shashi siwe chuba, Yesu Munasarete yotsuka. Mulamya wetu ali hofi, Yesu Munasarete yotsuka.'),
      ],
    );
  }
}
class affichage60 extends StatelessWidget {
  //final Animal info;
  const affichage60({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 61,
      verses: const [
        VerseEntry(label: '1', text: 'TWIMBE amwatsi wa Yesu Ku latwangakochye wimbao Twahule lutsi lwe mbingu Lwakingulirwe ba boshe.'),
        VerseEntry(label: 'R', text: 'Twimbe, Yatwimbe emwatsi uyu Ku kinsi mundu aumfe. Twimbe mo bihuo muno Abinwa bya Mungu wetu.'),
        VerseEntry(label: '2', text: 'Twimbe amwatsi wa Yesu, Emwatsuyu wetuminula. Twahule nera shigama Renashua mitimetu.'),
        VerseEntry(label: '3', text: 'Twimbe amwatsi wa Yesu, Anatuletera kalamo. Twahule relama retu, Ra Mungu atuhage \'twe.'),
        VerseEntry(label: '4', text: 'Twimbe amwatsi wa Yesu, He kwawe ko twatamukire. Twahule resima kandi Ritokire kwawa Mungu.'),
      ],
    );
  }
}
class affichage61 extends StatelessWidget {
  //final Animal info;
  const affichage61({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 62,
      verses: const [
        VerseEntry(label: '1', text: 'NABERE nahika kwawa Yesu, Nirira: Mbu nishashire kushe. Anikiritsa, anikokera. Yesu asingibwe!'),
        VerseEntry(label: 'R', text: 'Yesu asingibwe, Yesu asingibwe kutsibu! Anikiritsa, anikokera, Yesu asingibwe.'),
        VerseEntry(label: '2', text: 'Ingye nabere nahema batyo, Namushungaga kubuya kandi. Ashua mutima wani kushe, Yesu asingibwe!'),
        VerseEntry(label: '3', text: 'Iwe wa\'riko reoya bibi, Iwe we\'moga raniho kandi. Yesu ambere muyisha mungi, Yesu asingibwe!'),
        VerseEntry(label: '4', text: 'Wiche kwa Yesu mo kiro muno, Ashue mutima wawe kushe. Niakuha muhao mungi kangi, Yesu asingibwe!'),
      ],
    );
  }
}
class affichage62 extends StatelessWidget {
  //final Animal info;
  const affichage62({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 63,
      verses: const [
        VerseEntry(label: '1', text: 'YESUHO remoa rani, Anitsiyire kutsibu. Iye yonanitsibuhya, Ananiha na magala. Yesuho yanganakochye Nchira mikocho mibuya. Kiro rangabwirwa mbwipfa, Nianayiraro buholo.'),
        VerseEntry(label: '2', text: 'Ansiyi ya Yesu nyingi, Yaniminire kutsibu. Hate kindu kyangakochye Nitokya mwa minwe yiwe. Namemuha mutimani, Mbera mwana uwe ingye. Nalamire kushe kushe, Nametoka kwawa mubi.'),
        VerseEntry(label: '3', text: 'Yesu ansiyire ingye, Kiro nanganaba hoshi. He sa shashi siwe nyingi Sitangakochya iganjwa. Na magala anihere Mali mangi mangi kwingye, Anshondeya yoluulu, Yesu Ankwiritsa njira. '),
      ],
    );
  }
}
class affichage63 extends StatelessWidget {
  //final Animal info;
  const affichage63({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 64,
      verses: const [
        VerseEntry(label: '1', text: 'WE Mutima Mutakatifu, Wiche hofi utuwasikye. Utuendye ko biro byoshe Hano hoshe ko lwendo lwetu. Bobalimo bwonjo ne nuba Banamoga wanegana: We mugendi, wotumambika, Unimitse, tuye mu mbingu!'),
        VerseEntry(label: '2', text: 'ULI hofi we mwira wetu, Unashonda ituwasikya. Hali buba neri mbangano, Utatusigaga kustibu. Buhindule bukeba bungi, Nitwemoga wanegena: We mugendi, wotumambika, Unimitse, tuye mu mbingu!'),
        VerseEntry(label: '3', text: 'KANDI twendesige bihuo, Twasigana ne bera betu. Mwa kiganiro tubatsuka Mwa mwitsimya wa lupfu lwetu. Tubalinda retutimana, Nitwemoga wanegena: We mugendi, motomabika, Unimitse, tuye mu mbingu!'),
      ],
    );
  }
}
class affichage64 extends StatelessWidget {
  //final Animal info;
  const affichage64({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 65,
      verses: const [
        VerseEntry(label: '1', text: 'ANSHONDE kwimitsa, Yesu, Ngwimitse mo ajira yoshe. Kiro mwaba na mo bitwa Neri mo migeri yoshe. Hala wametsuka iwe. Nani hengatsuka ingye. Nyichi kwe bishando byoshe Byendenihikya mu mbingu.'),
        VerseEntry(label: '2', text: 'Ndangakikubutsa kandi: Mbu mbe waya hayi, Bwana? Neri ndangakiyiganya. Netsuka mo njira yawe. Ingye ndakirya nishonda Indi njira ngyenawene, He ninanakwikiritsa, Niwonanemitsa iwe.'),
        VerseEntry(label: '3', text: 'Hangaba hakeba kindu, Kikemina mutimani. Kirya kinitsibirire Njira ye kihuo kyawe. Niwaniminula chuba, Niwashue mutimani. Ninakutsiyira kushe, Ninaba nekukolera.'),
        VerseEntry(label: '4', text: 'Unyangirire Yesuwe, Unilange kushe kushe. Nangaba ngetama indye, Niwambuherera batya: Mbwiwe uli mundu wani, Ukenimitsewe hano, Niwendewikala nani Kwawa Mungu biro byoshe.'),
      ],
    );
  }
}
class affichage65 extends StatelessWidget {
  //final Animal info;
  const affichage65({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 66,
      verses: const [
        VerseEntry(label: '1', text: 'NINECHI njira nguma iyire yoluulu, Ihulukene kuno na mo mitsimya yoshe. He kandi nabikire mwa mutsi akwirire, He Yesu yona njira, He Yesu yona njira.'),
        VerseEntry(label: '2', text: 'Niechi retamuka relitangahwa chuba, Litangakochye ulwa mu bindu bya bihuo. He lunahembo ula lwa Ninakwetu, Mungu He Yesu retamuka, He Yesu retamuka.'),
        VerseEntry(label: '3', text: 'Ninechi ma magala marelamya mutima, Manansibuhiritsa, ngushene na bitsibu. Mananilanga kushe, nindikiyire kubi, He Yesu mo magala, He Yesu mo magala.'),
        VerseEntry(label: '4', text: 'Ninechi na kihuo akinikohetse \'ngye, Nashibya hake hake, nianishungakyo kushe. Anshonderonsa njira ya nendenihikyako, Mu mbingu kyo kihuo, Mu mbingu kyo kihuo.'),
      ],
    );
  }
}
class affichage66 extends StatelessWidget {
  //final Animal info;
  const affichage66({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 67,
      verses: const [
        VerseEntry(label: '1', text: 'NGYE mugendi na mugeni, Anigenda ko bihuo. Muli byara neri mahwa Ira njira nsibu nsibu: Na mwitsimya  ali mungi, Ne balenda ko misike, Nindiubahe kutsibu, Reba Tata echye byoshe.'),
        VerseEntry(label: '2', text: 'Ananyichi, anishunga, Ansiyire, anilanga, Ananiwasikya kushe Biro byoshe hano kandi. Eregenda rendetsuka, Nendeshunga kwa nsindiro. Nendehika chuba chuba Kwawa Mungu Tata kandi.'),
        VerseEntry(label: '3', text: 'Ira njira ikegenda Mwa migeri ya mipfire, Nindyubahe reba Mungu anechiyo kukwirire. Ananbuherera kushe Yokananihikya kwawe. Ndi mutsibu njira yoshe Kweganitsa ekinwekyo.'),
        VerseEntry(label: '4', text: 'Uko kuli \'moga lingi, Nendeshunga Yesu kushe. Emulamya andamyaga, Endenyangirira kandi, Uko kute bibi kandi So mbangano sitaliko, Yesu endenilange \'ngye Yoluulu biro bysohe.'),
      ],
    );
  }
}
class affichage67 extends StatelessWidget {
  //final Animal info;
  const affichage67({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 68,
      verses: const [
        VerseEntry(label: '1', text: 'Ulo nemirira Mungu kukwirire, Anatsibuhibwa naye biro byoshe. Yesu abulaga mbu twegendekola Mulimo mutsibu, twamemwimirira.'),
        VerseEntry(label: 'R', text: 'Hima Ngabo Kwa butsibu buwe. Hima Ngabo Tuhimeto kushe. Tunechi ku Mungu Anatuwasikya, Tukemwimirira, Nitwehima kushe.'),
        VerseEntry(label: '2', text: 'Kiro ira ngabo yanganitsibula, Nitwaba barayi balwa ne Shetani. Mungu mo magala matu biro byoshe, Yangatuma tugerelwa kukwirire.'),
        VerseEntry(label: '3', text: 'Tuwimitse Yesu mu sa ngabo siwe, Tutokye kwa bandu bali na balenda. Yesu anashonda ituha burayi Bwa rehima ngabo kushe biro byoshe.'),
      ],
    );
  }
}
class affichage68 extends StatelessWidget {
  //final Animal info;
  const affichage68({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 69,
      verses: const [
        VerseEntry(label: '1', text: 'NDI mwa njira ya mu mbingu, mobekere banyakyetu, Nisimire kukwirire. Angya mu kihuo kite mwepfa neri kiro kibi, Nisimire njira yoshe.'),
        VerseEntry(label: 'R', text: 'Yesuwe. Haleluya! Ndi mu njira ya mu mbingu, Nisimire kukwirire. Yesuwe, Haleluya! Ndi mu njira ya mu mbingu, Nisimire njira yoshe.'),
        VerseEntry(label: '2', text: 'Ndi mwa njira ya mu mbingu. Muli na buholo bungi, Nisimire kukwiririre. Nola mutsi akwirire akwitsibwa na Mulamya, Nisimire njira yoshe.'),
        VerseEntry(label: '3', text: 'Ndi mwa njira ya mu mbingu, Nendeshunga ku Mulamya, Nisimire kukwirire. Nendeba nahika kwawe, ninamuwimbira kushe, Nisimire njira yoshe.'),
      ],
    );
  }
}
class affichage69 extends StatelessWidget {
  //final Animal info;
  const affichage69({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 70,
      verses: const [
        VerseEntry(label: '1', text: 'TSENE relama ramebuulwa, Yesu apfaga ku retulamya. Tuli bakotsi ba bibi itwe, He Yesu atutongotsaga.'),
        VerseEntry(label: 'R', text: 'Mbu kinsi mundu Yo Mungu ahula, Mbu kinsi mundu, Uwikiritse. Ushibe hofi na musalaba, Ha Yesu atupfirage \'twe.'),
        VerseEntry(label: '2', text: 'Twameboholwa kushe ne Yesu, Iye atanganatwibirira. Anatuwasa kwisiga bibi, Ashondelamya bandu boshe.'),
        VerseEntry(label: '3', text: 'Ni kikwirire kutsibu kwitwe, Twangakochyeba bana ba Mungu. Anatulanga ko biro byoshe, Twameshashirwa naye kushe.'),
      ],
    );
  }
}
class affichage70 extends StatelessWidget {
  //final Animal info;
  const affichage70({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 71,
      verses: const [
        VerseEntry(label: '1', text: 'TUNECHI lwichi lubuya, Lwetuletera kalamo. Lweshenda mo biro byoshe, He lutalinda lwatsika Anjana ya Yesu lo lwichi Lutokire musalaba. Lo lunashuna mutimani Elwichi lubuya ulo.'),
        VerseEntry(label: 'R', text: 'Elwichi lubuya, lubuya, Lwatokaga mwa bihulu. Lunashua bya bibi byetu, Lo lunatuma tukwirira.'),
        VerseEntry(label: '2', text: 'He kinsi halunahika, Lunabindulaho kundi. Emuyaga libe \'tsuba, Nihatikibe bulenda. He hali shashali ndokolo Na kweru kubi kutsibu, Nihabinduke \'shwa libuya, Nihaba mitsi mibuya.'),
        VerseEntry(label: '3', text: 'He kinsi mundu olira, Akehika ko lwichiko, Bya bibi biwe nibyehwa, Nielama kukwirireye. Bya binyoho bya bibi byete Ko binafumira uko. He bashabali bolobolo, Nibaba batsibutsibu.'),
      ],
    );
  }
}
class affichage71 extends StatelessWidget {
  //final Animal info;
  const affichage71({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 72,
      verses: const [
        VerseEntry(label: '1', text: 'NGYE ndi mugeni hano, Niri mo bihuomu. Kwa wetu hale hale Mu mbingu yoluulu. Ngye niri ndumwa hano Ya Mungu, mwami wani, Yepfula mwatsi uwe kushe.'),
        VerseEntry(label: 'R', text: 'Amwatsi uwe ni mubuya, Ebandu bewe nibamoga. Muhike kwawe chuba, Ngemwalamibwa kushe, Uyoyo wo na mwatsi uwe.'),
        VerseEntry(label: '2', text: 'He kinsi mundu hano abwirwa ne Mulamya, Mbwashube kwawa Mungu, Niasige bibi biwe. Ushungye bibi byawe, Uhike munobwire. Amwatsi wa Mulamya woyu.'),
        VerseEntry(label: '3', text: 'Kwa wetu ni ku mbingu, He kukwirire uko. He kuli \'moga lingi, He kuli na buholo, Ulawemira Yesu Niendewikala uko, Amwatsi uyu ni wa Mungu.'),
      ],
    );
  }
}
class affichage72 extends StatelessWidget {
  //final Animal info;
  const affichage72({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 73,
      verses: const [
        VerseEntry(label: '1', text: 'NGYE nakushesherage njama, Ninaba nekupfira. Mbu ubonekye ilamibwa Utoke na mo lupfu. Ngye nakuhaga kalamo kandi, Mbe nawe wanihereki?'),
        VerseEntry(label: '2', text: 'Ngye nasigaga Tata ingye Na mutsi akwirire. Nianinahika ko bihuo Ku bwishi bwawe mubi. Ngye nasigaga ebyoshe byoshe, Mbe nawe wasigagaki?'),
        VerseEntry(label: '3', text: 'Ngye nakunubiraga lingi, Niutangamenyirekyo, Nechaga ninalinda nipfa Ku rekulamya bibi. Ngye nanubaga ku bwishi bwawe, Mbe nawe wamfuhagaki?'),
        VerseEntry(label: '4', text: 'Ngye nakuleteraga bitwe Bya Tata yoluulu. Niuhera muchenewe kandi, Nionaba mushokiwe. Ngye nakuleteragewe bitwe, Mbe nawe wanihagaki?'),
      ],
    );
  }
}
class affichage73 extends StatelessWidget {
  //final Animal info;
  const affichage73({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 74,
      verses: const [
        VerseEntry(label: '1', text: 'TUPFULE mwatsi uyu Atoka kwawa Mungu. Aketsa kinsi mundu Oshonde hulikyao. Tusingye Mungu kushe Kureba Muwasikya Echire mo bihuo.'),
        VerseEntry(label: 'R', text: 'Muwasikya mubuya. Muwasikya mubuya! Atoka kwawa Mungu Ahika mo bihuo. Tupfule mwatsi uyu, Ku kinsi mundu hano, Muwasikya echire.'),
        VerseEntry(label: '2', text: 'A Mutima wa Mungu, Anatupfulirao, Kwa twangakochye lama, Twahabwa na kalamo. He nsiyi nene nene Yo Mungu atuhere, Muwasikya echire.'),
        VerseEntry(label: '3', text: 'Tuwimbe kukwirire, Tulehye amirenge Irindehika hale Kwe bandu boshe aba. Balinde baumfalo Ngebemirire Yesu, Muwasikya echire.'),
      ],
    );
  }
}
class affichage74 extends StatelessWidget {
  //final Animal info;
  const affichage74({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 75,
      verses: const [
        VerseEntry(label: '1', text: 'YESUWE wanipfiirage \'ngye, We mwami wani iwe. Iweho mubuya kutsibu. Wanitongwetse kushe.'),
        VerseEntry(label: 'R', text: 'Yesuwe unilamye kushe, Ni kikwirire iwe. Mwa kiro ubahika kandi. Ninakutimane \'ngye.'),
        VerseEntry(label: '2', text: 'Iwewe waninubiraga Ku renshashira ingye ingye. He ndangakochye menya kushe Ansiyi yawe yoshe.'),
        VerseEntry(label: '3', text: 'Ni kikwirire ngepfukama Ha musalaba wawe. Nilire nashungako ingye Kwa wanipfiragako.'),
        VerseEntry(label: '4', text: 'Sa ndiro sitangamfuhira Amwinda nyindikire. Aniyangiritsewe tsene, Ndawete kindi kindu.'),
      ],
    );
  }
}
class affichage75 extends StatelessWidget {
  //final Animal info;
  const affichage75({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 76,
      verses: const [
        VerseEntry(label: '1', text: 'KYENDEHIKA kiro kiwe, Mungu akeshonda batyo. Atuumfe mwatsi uyo biro byoshe. Kikwirire kula mundu, Aretsina remahirwa. Kwa kitabu kya kalamo Ne Mulamya.'),
        VerseEntry(label: 'R', text: 'Kinsi mundu Lobakinda Bibi byoshe biri hano, Yobahabwa aretsina, Lihya. lihya Ne Mulamya He niyanamemenyaro Yenawene.'),
        VerseEntry(label: '2', text: 'Kinsi mundu wichi Mungu Niameshunga ku bwikalo Bwebishamiramo kuli na bitsibu. Nianekochya hense bibi Bya shetani analeta. Nianaba nemulamyatanga Yenawene.'),
        VerseEntry(label: '3', text: 'Mungu anishondolaga, Ananduka mwana uwe. Nisimire ingye kwira nsiyi yiwe. Anshondeya yoluulu, Yanyambikwe kushe kushe. Ekirwekyo nandindakyo Biro byoshe.'),
        VerseEntry(label: '4', text: 'Yesu abahika kandi, Biro binatsuka chuba. Tunahulikya mulenge uwe kushe. Anegena mbwali hofi, Netwe twikiritse batya: Mbego, Ninakwetu, wiche, Twekushunga.'),
      ],
    );
  }
}
class affichage76 extends StatelessWidget {
  //final Animal info;
  const affichage76({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 77,
      verses: const [
        VerseEntry(label: '1', text: 'YESU atupfirage \'twe, Abere abambwa batyo, Yashendagako nga lwichi, Ashigama. Mbeni waogeragako? Mbeni wanabohokere? Mbeni wakwirire kushe Mwa shigama? Mwa shigama, Mwa shigama, Mbeni waogeragako? Mbeni wanabohokere? Mwa shigama, Mwa shigama, Mbeni wakwirire kushe, Mwa shigama?'),
        VerseEntry(label: '2', text: 'Ukewata bibi bingi, Bikekutsitoherewe, Relamibwa liri lingi Mwa shigama. Bibi byawe byoshe byoshe Byangakochye toka chuba. Ulamibwe kikwirire Mwa shigama. Mwa shigama, Mwa shigama. Bibi byawe byoshe byoshe Byangakochye toka chuba, Mwa shigama, Mwa shigama. Ulamibwe kikwirire Mwa shigama.'),
        VerseEntry(label: '3', text: 'Twameumfa mwatsi uyu, Mbu he Yesu endahika. Mbeni wakwirire kushe Mwa shigama? Mbeni ushigire Yesu? Mbeni mwete akwirire? Mbeni wakindire bibi Kwa shigama, Kwa shigama, Kwa shigama, Mbeni ushigire Yesu? Mbeni mwete akwirire? Kwa shigama, Kwa shigama, Mbeni wakindire bibi Kwa shigama?.'),
        VerseEntry(label: '4', text: 'Ngusimire Bwana Yesu, Reba wanihere ingye Emagala mawe mangi Mwa shigama. Kiro kyawe kyendehika, Bwonjo bwani nibwanahwa, Ninawimba kushe kushe Kwa shigama, Kwa shigama, Kiro kyawe kyendehika, Bwonjo bwani nibwanahwa. Kwa shigama, Ninawimba kushe kushe Kwa shigama.'),
      ],
    );
  }
}
class affichage77 extends StatelessWidget {
  //final Animal info;
  const affichage77({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 78,
      verses: const [
        VerseEntry(label: '1', text: 'TUWIMBE mwatsi wa Yesu, Twahule abinwa byoshe. Tuwimbe lwimbo lubuya, Lwalolengitse asoshe. Lwimbo lwa bomalayika, Lobawimbaga kwa mira, Isingya kwa Mungu wetu, Nemoga kwe bandu boshe.'),
        VerseEntry(label: 'R', text: 'Tuwimbe mwatsi wa Yesu, Twahule abinwa byoshe. Tuwimbe lwimbo lubuya, Lwa lolengitse asoshe.'),
        VerseEntry(label: '2', text: 'Tushube twahule kandi, Yesu atuwichiraga. Ali muchene kutsibu, Alya nashekerwa lingi. Regala letu aroshe Ne bibi anahekaga. Abaga alamya bandu, Anawasikya eboshe.'),
        VerseEntry(label: '3', text: 'Atushonda newibukya Kwa Yesu atupfiraga. Tushunge ko musalaba, Tuanikire minubo. Nsiyi ya Yesu ni nyingi, Yoyatuhulikiraga. Apfaga ku bwishi bwetu, Tusingye Mungu kutsibu.'),
      ],
    );
  }
}
class affichage78 extends StatelessWidget {
  //final Animal info;
  const affichage78({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 79,
      verses: const [
        VerseEntry(label: '1', text: 'TUWIMANIRE Yesu, Nitwamwimitsa kushe. Na rebendera liwe, Tuhanikero chuba. Ne bandu bewe bangi Anahabo magala Mekinda bibi byoshe Mwe \'tsina ra Mulamya.'),
        VerseEntry(label: '2', text: 'Tuwimanire Yesu, Tuwikiritsa ngunga. Tugende chuba chuba, Yatulwe kwa bulenda. Twe bandu bewe boshe, Twipfunde hofi naye. Mulamya alengitse Balenda betu boshe.'),
        VerseEntry(label: '3', text: 'Tuwimanire Yesu Kutsibu biro byoshe. Ebinwa biwe biri Nge\'singa retu hano. Rehema retu roshe Ni nguba yetu mbuya. Kukeba kyuba kingi, Nitutikiubahe.'),
        VerseEntry(label: '4', text: 'Tuwimanire Yesu, Renuba likanahwa. Erelwa lingi tsene, He mungya nyimbo kandi. Akinsi babarayi, Endehembabo kushe. Baba wimikwa kandi Hauma na Mulamya.'),
      ],
    );
  }
}
class affichage79 extends StatelessWidget {
  //final Animal info;
  const affichage79({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 80,
      verses: const [
        VerseEntry(label: '1', text: 'MUNGU ali hano tsene Ku retuha kwa muyisha. Atushonda mbu tulamye Mwa mitima yetu yoshe.'),
        VerseEntry(label: 'R', text: 'Mungu, Tata tukuhema, Utwichutse na muyisha, Atulinda, hotumfire, Uyishungye kwitwe tsene!'),
        VerseEntry(label: '2', text: 'Mungu ali hano tsene, Tuumfire mwa mitima, Hatushonda mbu utuhe Kwa magala mawe mangi.'),
        VerseEntry(label: '3', text: 'Mungu ali hano tsene, Tumuheme kyatushonda. Mungu wakitse muchanwa Mwa mitima yetu yoshe!.'),
        VerseEntry(label: '4', text: 'Mungu ali hano tsene, Echi kwatushonda itwe. Utukimitse muyisha, Abe mungi nga mfulewa!'),
      ],
    );
  }
}
class affichage80 extends StatelessWidget {
  //final Animal info;
  const affichage80({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 81,
      verses: const [
        VerseEntry(label: '1', text: 'YESU Mulamya, emwitsimya mungi, Aluyirire ko misike yoshe. Iwe we kyaka kyanganikoletsa, Uhike hofi, Uikale nani!'),
        VerseEntry(label: '2', text: 'Iwoli muwasikya wa babolo, Ne boshe ba bangakushonda kushe. Ebandi boshe bakenisige \'ngye, Uhike hofi, Uikale nani!'),
        VerseEntry(label: '3', text: 'Kuno kuhere bindulanga lingi, Ebindu byoshe abihera chuba. Iwe utibakibinduke kandi, Uhike hofi, Uikale nani!'),
        VerseEntry(label: '4', text: 'Anshonda mbu wikale hofi nani, Kinsi kashangi ka nangesibwamo, Hatali undi wangandamya ingye, Uhike hofi, Uikale nani!'),
        VerseEntry(label: '5', text: 'Kinsi mulenda anakushagewe, Wikere abitsibu nibyeshaga, Ne bwonjo bwoshe unatokya bwewe Uhike hofi, Uikale nani!'),
        VerseEntry(label: '6', text: 'Mwa kiganirwe lupfu lwandehika, Uniwibukye musalaba wawe! Wo wanipfuhirage bibi byani, Uhike hofi, Uikale nani!'),
      ],
    );
  }
}
class affichage81 extends StatelessWidget {
  //final Animal info;
  const affichage81({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 82,
      verses: const [
        VerseEntry(label: '1', text: 'EBINWA bya Mungu Tata Bitangakochyepfa. Ebinwa bya Mungu ibi Biwete kalamo. Byo binatulamya kushe Mo myete yetu yoshe. Biri nga kuno kyaka Mwa njira yiwe. Ebinwa bya Mungu Tata bitibapfe, bitibapfe, Ebinwa bya Mungu Tata bitibakipfe.'),
        VerseEntry(label: '2', text: 'Sa shashi sa Mungu Tata Sitihabwe kandi. Esindi sibahwa chuba, Hesi sirengitse. Sa shashi sa ka kalamo Sitabahere kandi, Ngesiri sabihaga, Ngetwaherire. Sa shashi sa Mungu Tata sitibapfe, sitibapfe. Sa shashi sa Mungu Tata sitibapfe, sitibapfe. Sa shashi sa Mungu Tata sitibapfe.'),
        VerseEntry(label: '3', text: 'Emyete itibakipfe Iri mo kalamo. Mubumbi atubumbaga, Atuha na myete. Mwa kirwe mibiri yetu Ibapfa ko bihuo, Hera mitima yetu Nitikochepfa. Emyete yatwamehabwa itibapfe itibapfe. Emyete yatwamehabwa itibapfe.'),
      ],
    );
  }
}
class affichage82 extends StatelessWidget {
  //final Animal info;
  const affichage82({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 83,
      verses: const [
        VerseEntry(label: '1', text: 'MWA kitabu kya Munguho Muli bitwe. Ulioshonda wetolabyo, Nibyendeba byawe. Byendekiyira mushoki, Niwendesimabyo kushe, Hano hoshi na mu mbingu Biro byoshe kandi.'),
        VerseEntry(label: 'R', text: 'Ulioshonda, niwatola, Utahwere pfuhbyo. Bibyeba kalamo kawe Ka kashangi kale.'),
        VerseEntry(label: '2', text: 'Birengitse abihuo Bitwe ibyo Ulioshonde shokibwabyo, Uhemebyo Mungu. Uloshaba niakahabwa, Noloshonda niakatola Nolonokongota naye, Newingira kushe.'),
        VerseEntry(label: '3', text: 'Ebitwebi niye Yesu, Mwami wetu.Iwe muchenewe, Yesu ni mushoki. Anatosa bibi byawe Anshonda kulamya repfa, Nekuha bushoki buwe Nekulanga kushe.'),
      ],
    );
  }
}
class affichage83 extends StatelessWidget {
  //final Animal info;
  const affichage83({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 84,
      verses: const [
        VerseEntry(label: '1', text: 'KOLERA Mungu kushe Mo biro byawe byoshe. Tangira mu makyera, Na mo mwishi kandi. Tsuba liketsibuha, Ni utitame chuba. Kolera Mungu tsene, Ko bukitsene kushe.'),
        VerseEntry(label: '2', text: 'Kolera Mungu kushe, Kuli mirimo mingi. Nyutiganitse bwolo, Neri tulo kandi. Biro byatsuka chuba, Uberetse byoshe. Kolera Mungu tsene, Ko bukitsene kushe.'),
        VerseEntry(label: '3', text: 'Mungu anakushonda Mo kiro muno muno. Mango ma Mungu mano, Matalindirira. Mwishi atangashuba, Anaba ne tusiga. Kolera Mungu tsene, Ko bukitsene kushe.'),
        VerseEntry(label: '4', text: 'Kola kukiri\'tsuba, Kiro kyashondehika. Wamekolera Mungu, Ni wemoa kushe. Kiro akiyipfunda, Kwa tukusibya mesha. Kolera Mungu tsene, Ko bukitsene kushe.'),
      ],
    );
  }
}
class affichage84 extends StatelessWidget {
  //final Animal info;
  const affichage84({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 85,
      verses: const [
        VerseEntry(label: '1', text: 'MUNGU endetsiha ngoma yiwe mu kiro kiuma, Yatubirangira nitwehika chuba. Iriyo Mungu asoma kya kitabu kya kalamo, Mbeni Mungu endekubirangirewe?'),
        VerseEntry(label: 'R', text: 'Abahula kinsi \'tsina, Abahula kinsi \'tsina, Abahula kinsi \'tsina, Mbeni Mungu endekubirangirewe?'),
        VerseEntry(label: '2', text: 'Tubashunga bapfu bewe boshe nibapfuka kandi. Na bakiriho boshe bahinduke. Niberuke boshe batimane Bwana yoluulu. Mbeni Mungu endekubirangirewe?'),
        VerseEntry(label: '3', text: 'Na to tukiriho kikwirire tukeandikwe \'twe Reaba repfa linamina emagala. Tuandikwe chuba, chuba, reba kiro kiri hofi. Mbeni Mungu endekubirangirewe?'),
      ],
    );
  }
}
class affichage85 extends StatelessWidget {
  //final Animal info;
  const affichage85({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 86,
      verses: const [
        VerseEntry(label: '1', text: 'TUTOLE yo bushondotsi, Biro bihya byendehika. Ebihuo byendetolwa Na ba bandu bewe Mungu. Yatutsimbe kinsi lunda Lwamekingulwa ne Mungu. Itwe tuhimane kushe, Mungu anatuwasikya.'),
        VerseEntry(label: '2', text: 'Tuumfire ngunga kandi, Twende yatushubetulwe.Mungu atubirangira Mbu yatumukolereye. Tusimikye amitima Itwe tuli bandu bewe, Tusigange bwolo bwoshe, Tuwate magala mangi.'),
        VerseEntry(label: '3', text: 'Nitwasingya Mungu kushe, Batya ko twangahimana. Mungu wetu yenawene Yanetuha rehimana. Nitwamuha bya bitambo Na magalametu moshe. Nitutikishonda bitwe Biri mo bihuo muno.'),
        VerseEntry(label: '4', text: 'Hali bandi banndu bangi Batetsi bamenya Mungu. Banalinga baminire, Banakere na mwa bibi. Twende yatubwerekyebo Mbu bahabwe kwa kalamo. Yatushabe Mungu kushe Mo biromo tukiriho.'),
      ],
    );
  }
}
class affichage86 extends StatelessWidget {
  //final Animal info;
  const affichage86({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 87,
      verses: const [
        VerseEntry(label: '1', text: 'BWAMEKYA, butakiri kiro, Retsuba rashonde kola kukwirire. Tumfire mulenge mutsibu; Mbu Yesu akahika.'),
        VerseEntry(label: 'R', text: 'Ahika hano nga muyaga mo bihuo, Emwatsuyo apfulwa mu mulenge mule. Twaumfa tutyo, nitwamoga, nitwawimba: Mbu Yesu akahika.'),
        VerseEntry(label: '2', text: 'Ebandu banabutwa hano, Bagereshubepfa mo bihuo muno. He bitibashubeba bityo, Yesu ahika hano.'),
        VerseEntry(label: '3', text: 'Ba bandi bamesisimuka, Bametoka mwa mwitsimya wa bya bibi. Twashibya hake, niatutwalwa, Ne Yesu amehika.'),
      ],
    );
  }
}
class affichage87 extends StatelessWidget {
  //final Animal info;
  const affichage87({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 88,
      verses: const [
        VerseEntry(label: '1', text: 'ASA ngunga sa Masiya asitsihwe hoshe hoshe, Banya Yesu boshe banatondekene mwa bulenda. Ne batsibutsibu be balenda nitwaneshubabo, Reba Yesu ashondwere.'),
        VerseEntry(label: 'R', text: 'Twende! Atubirangirwa. Twende! Banya Yesu boshe, Twende, tuyanguhiritse! Yesu atushondelere.'),
        VerseEntry(label: '2', text: 'Yesu ni Munene shanegena mbu tumwimitseye, Atushondelere iye ulotutsiyire kushe. Hatakiri buba kandi, Kinsi mundu munarayi, Reba Yesu ashondwere.'),
        VerseEntry(label: '3', text: 'Tuli na Munene hale nitwashubwa ne balenda. Tulwe chuba chuba nge twakulikira Ninakwetu. Ira bushondotsi iri mishokolo yetu mingi, Reba Yesu ashondwere.'),
        VerseEntry(label: '4', text: 'Ebulenda bwegendehwa, ira ngunga yametsihwa Kinsi shirikani niyatola amuhango uwe. Nitwawimba kukwirire. nitwemoga biro byoshe, Reba Yesu ashondwere.'),
      ],
    );
  }
}
class affichage88 extends StatelessWidget {
  //final Animal info;
  const affichage88({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 89,
      verses: const [
        VerseEntry(label: '1', text: 'NITWAGENDA chuba, tukolere Mungu. Nitwemitsa bandi bashondotsi bako. Nitwapfule mwatsi wa Mulamya wetu, Tumuwangiritse na bya bindu byetu.'),
        VerseEntry(label: '2', text: 'Nitwalingalinga kwa Mulamya wetu. Atsiyire bandu boshe baheraga. Nitwatsiyorabo ngaye, tushondebo. Yesu anashonda mbwa tuwasikye \'twe.'),
        VerseEntry(label: '3', text: 'Itwe twimirire Yesu munobwire, Nitutiwikale hatali mulimo. He tukole kushe, nitwagerehema, Na mo kindi kiro twendeshembwa kushe.'),
      ],
    );
  }
}
class affichage89 extends StatelessWidget {
  //final Animal info;
  const affichage89({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 90,
      verses: const [
        VerseEntry(label: '1', text: 'EMIRIMO yetu yoshe Yendekolwa kukwirire, Tukewasikanya kushe biro byoshe. Kinsi bashibire nyuma, Bawanguhe chuba chuba, Nitwemoga kushe tushondwere nabo.'),
        VerseEntry(label: 'R', text: 'Tushondolerane chuba, Mwa bugende twangakochya. Ulo kashondola chuba, Awasikye mulikyabo, Nianayitsibuhiritsa yenawene.'),
        VerseEntry(label: '2', text: 'Tubikire binwa bingi, Atushondebwerekyabo. Na bashaba bakwirire batuwase. Mo bihuo byoshe muno Muli bindu bingi, Hetwe atushonda luhembo lwa Mungu.'),
        VerseEntry(label: '3', text: 'Bandu bali mo bihuo Banatsuka chuba chuba, Na babolo nibasiwa hale nabo. Tuwasikye balikyetu, Nitwagenda kushe itwe, Nge twahika ira bushondotsi chuba.'),
        VerseEntry(label: '4', text: 'Tuwikiritsanye kushe Ku rehika yoluulu, Nge twalola kwawa Yesu, mwami wetu. Twibirire bindu byoshe, Twimitsanye yoluulu. Mungu agendeba netwe biro byoshe.'),
      ],
    );
  }
}
class affichage90 extends StatelessWidget {
  //final Animal info;
  const affichage90({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 91,
      verses: const [
        VerseEntry(label: '1', text: 'NIUTIKISHONDERE Yesu Mwa katika bapfu kandi, Reba iye apfukire, Atokire na mwe\'shinda. Yesu Kristu akineho, Ashokwere amipfire. Yesu Kristu akineho, Ye na mwami muneneho.'),
        VerseEntry(label: '2', text: 'Ebalenda bakingage Lutsi lwa resinda liwe. Heye Yesu akingula Anakinda ne shetani. Yesu Kristu akineho, Nitwagere wimba batyo. Yesu Kristu akineho, Ye na mwami muneneho.'),
        VerseEntry(label: '3', text: 'Yesu Kristu akineho. Yatupfule mwatsi uyu! Yesu apfukire kunji, Twalamire kukwirire. Yesu Kristu akineho, Anatuha na kalamo. Yesu Kristu akineho, Ye mwami muneneho.'),
      ],
    );
  }
}
class affichage91 extends StatelessWidget {
  //final Animal info;
  const affichage91({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 92,
      verses: const [
        VerseEntry(label: '1', text: 'MBE mwa kiro regesha Libahika kutsibu, Ne Mungu atuma bageshi. Mbeni nibabashongya. Babatwale kwa wabo, Neri mbeni nimwerekerwa?'),
        VerseEntry(label: 'R', text: 'Mbe mwa kiro regesha Libaotolwa naye, Nemwe mwahikireko, Mwachirirwa lubanja, Mbeni mumwerekerwa mo biti?.'),
        VerseEntry(label: '2', text: 'Na mwa kiro alwimbo Lwa relama re bandu. Lwahemwa mo bihuo muno. Mbe mubayira mute, Mulimwatindirelo ? Nimweya mwa mwitsimya lero.'),
        VerseEntry(label: '3', text: 'Mbe mwe bandu be bibi, Mwangere hunira, Mutangaganitsa kya kire, He kyendeba kitsibu Kwimwe iryomwapfa, Mutetsi mwashashirwa bibi.'),
      ],
    );
  }
}
class affichage92 extends StatelessWidget {
  //final Animal info;
  const affichage92({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 93,
      verses: const [
        VerseEntry(label: '1', text: 'HE kubaba ne \'moga koluulu, Ebendehembwa ne Yesu kukwirire, Ebakristu bengirako. Ebakristu bengirako.'),
        VerseEntry(label: 'R', text: 'Ebakristu bengirako:|: He mu mbingu kwendeba muhao mungi, Ebakristu bengirako.'),
        VerseEntry(label: '2', text: 'Babasigana, bendebuanana, Ebakristu bengirako. Bendewambala ngimba situkula, Ebakristu bengirako.'),
        VerseEntry(label: '3', text: 'Kinsi bunu bukanasingya Mungu, Ebakristu bengirako, Bendewimbira Yesu kushe kushe, Ebakristu bengirako.'),
        VerseEntry(label: '4', text: 'Yesu Mulamya endeshubeshungwa, Ebakristu bengirako. Yesu endesingibwa biro byoshe, Ebakristu bengirako.'),
      ],
    );
  }
}
class affichage93 extends StatelessWidget {
  //final Animal info;
  const affichage93({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 94,
      verses: const [
        VerseEntry(label: '1', text: 'ATE neki kwa babula, Banaumfa mwatsi uwe. He babashunga kindi kiro Ku Mungi atindebwirabo.'),
        VerseEntry(label: 'R', text: 'Wiche chuba, Wiche chuba! Yesu akubirangira. Wiche chuba, Wiche chuba! Atashonda mbulindirire.'),
        VerseEntry(label: '2', text: 'Ate neki konegana, Wabirangirwa munobwire. We nwiraniwe, mbenioshonda, Mbu Mungu agendakuhense?'),
        VerseEntry(label: '3', text: 'Ate neki, kute kushe, Wanashubitsa Yesu batyo. Nieyindendera, niayongirwe, Utechi nga niatikiwiche.'),
        VerseEntry(label: '4', text: 'Ate neki, uganitse Kwa nganahetsa mutimawe. Angakusiganitse lama Re biro byoshe kwawa Mungu.'),
      ],
    );
  }
}
class affichage94 extends StatelessWidget {
  //final Animal info;
  const affichage94({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 95,
      verses: const [
        VerseEntry(label: '1', text: 'KULI kihuo, twichi ku kibuya, Kutali mwitsimyoko. Kandi kutali na mwishi mukali, Na muyaga ataliko.'),
        VerseEntry(label: 'R', text: 'Twenemitsa Yesu hano. Nitwahika uko kandi. Twendehembwa kukwirire, Nitwekale biro byoshe.'),
        VerseEntry(label: '2', text: 'Kinahuo kya kyaka kisha kisha, Butahumana uko. Bo balyuko batasgunga minubo, Kute ngabo uko kandi.'),
        VerseEntry(label: '3', text: 'Emakoni moshe mahwere uko, Kute kira na lipfu. Bo balyuko batalola ku bwonjo. Basimire kutsibuko.'),
        VerseEntry(label: '4', text: 'Itwe ko tutetsi twabirangirwa, Nitwemirira Yesu. Chuba tuhendane ne bibi byoshe, Ninanenderinda hika.'),
      ],
    );
  }
}
class affichage95 extends StatelessWidget {
  //final Animal info;
  const affichage95({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 96,
      verses: const [
        VerseEntry(label: '1', text: 'YULUULU  kwawa Mungu, Kukwirire kutsibuko, Kutange \'ngitsibwa bibi. Bindu byoshe byoshe byoko Binalangwa kukwirire, Kutange \'ngitsibwa bibi.'),
        VerseEntry(label: 'R', text: 'Kutange \'ngitsibwa bibi:|: Ulo tawikwirire kushe Mwa mutima ali hano. Niatikochye hika uko.'),
        VerseEntry(label: '2', text: 'Ulyoshonde hika uko, Niwashua mutimawe Mwa shigama ya Mulamya. Hate kiro kindi kindu Kyangakochya retushua, Kutanga \'ngitsibwa bibi.'),
        VerseEntry(label: '3', text: 'Wangakochye kola bibi, Wanatinda ne Mulamya, He niutibahike uko. Birokola nibyekinga Lutsi lwa mu mbingu kwiwe, Kutange \'ngitsibwa bibi.'),
      ],
    );
  }
}
class affichage96 extends StatelessWidget {
  //final Animal info;
  const affichage96({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 97,
      verses: const [
        VerseEntry(label: '1', text: 'MULI \'moga linene mu mbingu, Mwa kihuo kye bandu ba Mungu. Uko ko tubamogera kushe, Mo nyumbomo mutali bibi.'),
        VerseEntry(label: 'R', text: 'Kwendebe\'moga bahikako banyakye Kwawa Mungu, kwawa Mungu. Kwendebe moga bahikako banyaki, Kwawa Mungu kukwirire.'),
        VerseEntry(label: '2', text: 'Hano tunagere siganaho, Nitwalira kwe kinwekyo lingi. He mwa kiro tubahika uko, Nitwashungana ne bakristu.'),
        VerseEntry(label: '3', text: 'Kiro kwangaba bitsibu kuno Ko bihuo na mo njira yetu. Tunashunga kihuo kibuya Mwa katike bitsibu byoshe.'),
      ],
    );
  }
}
class affichage97 extends StatelessWidget {
  //final Animal info;
  const affichage97({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 98,
      verses: const [
        VerseEntry(label: '1', text: 'KUNABA nyumba nguma ikwirire. Kunaba nyumba yo banembiramo, Basingya Yesu biro byoshe, Mo mwani umo, Mo mwani umo.'),
        VerseEntry(label: '2', text: 'Kunaba nyumba kwe shirya sa repfa, Umo mutali muunda na mwami. Eboshe hano basimire, Mo mwani umo, Mo mwani umo.'),
        VerseEntry(label: '3', text: 'Kunaba nyumba ya hale ne bibi, Enyumba iyo yotubengiramo, Totwimirire Yesu hano. Momwani umo, Mo mwani umo.'),
        VerseEntry(label: '4', text: 'Kunaba nyumba, ite mo bihuo, He yoluulu mu mbingu mwenali. Ensiyi yanechwire uko. Mo mwani umo, Mu mwani umo.'),
        VerseEntry(label: '5', text: 'Nashibya hake niangya mo nyumbomo Ninayenewikale biro byoshe. He nendewimba nahikamo: Mo mwani umo, Mo mwani umo.'),
      ],
    );
  }
}
class affichage98 extends StatelessWidget {
  //final Animal info;
  const affichage98({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 99,
      verses: const [
        VerseEntry(label: '1', text: 'KIRO kya remoa Kyatuhikiraga Na mo bihuo byoshe muno. Nitwasingya Mungu Hofi neri hale, Tuwimbe hauma nabo malayika.'),
        VerseEntry(label: '2', text: 'E Mulamya wetu, Yesu abutirwe, Ninakuwetu ashungurwe. Ni biro bibuya Bya Mulamya wetu, Byamehikirira, nitwasima kushe.'),
        VerseEntry(label: '3', text: 'Luhembo lunene Lula twamehabwa Mwa na minwe ya Mungu, Tata. Mungu anashonda Retulamya itwe, Tuli twimirire Yesu kukwirire.'),
        VerseEntry(label: '4', text: 'Kandi atuhere A Mutima uwe, Mbu nitwamutsiyira kushe. Na Mutima uwe Ali na magala, Metuhikya yoluulu kwawa Mungu.'),
      ],
    );
  }
}
class affichage99 extends StatelessWidget {
  //final Animal info;
  const affichage99({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 100,
      verses: const [
        VerseEntry(label: '1', text: 'MAKYERAKYERA makwirire, Ma mahulwaga mira mira Na banabi ba Mungu. Ekiro kinene kutsibu, Kwa nsiyi nyingi ya mu mbingu, Yahikagamo hoshi. Bandu Boshe Abawimba Babwanene Mo Kiromo, Ku resingya Mwami Yesu.'),
        VerseEntry(label: '2', text: 'Echire Mugala wa Mungu, alinga mundu ngetwe boshe. Ku retulamya itwe. Echire na kalamo kangi. Ashonda naba baherire, Newasa ba bakoni. Bandu Boshe Babwanene Hofi naye, Nibawata Nsiyi na kalamo kewe.'),
        VerseEntry(label: '3', text: 'Enderira ngetwe bandu, Niamenya bwonjo bwetu bwoshe, Niyangatuwasikya. Niatuberekya binwa biwe, Na shashi siwe Mungu Tata Mwa rechochibwa liwe. Bandu Boshe Balamibwe, Batokibwe Na mwa lupfu, Bangahika kwawa Mungu.'),
        VerseEntry(label: '4', text: 'He yatumirwe kwitulamya. Retsuba ra sa shashi siwe, Alitukolerako. Ashondeba Mulangi wetu, Nitwaba bandu bewe itwe, Nitwawamwimitsa kushe. Bandu Bewe Bamushunge Yenawene, Yoluulu, Bendeshushana ne Yesu.'),
      ],
    );
  }
}
class affichage100 extends StatelessWidget {
  //final Animal info;
  const affichage100({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 101,
      verses: const [
        VerseEntry(label: '1', text: 'KIRO Mwami wetu Yesu endehika kandi, Mesha metu mendemushunga kushe. Bakristu ba myunda yoshe bendemusinya kushe. Aho twendemusingya ko biro byoshe.'),
        VerseEntry(label: 'R', text: 'Asingibwe, Asingibwe! Akiro Yesu endehika, twenderemoa naye. Asingibwe, Asingibwe! Twendeshungana ne Yesu mu lumoo.'),
        VerseEntry(label: '2', text: 'Abakristu bo bapfaga bali bemirire, Bendepfuka mo ke bapfu. Bendeshungana na Yesu kwa remoa linene. Aho twendemusingya ko biro byoshe.'),
        VerseEntry(label: '3', text: 'Twendewimbala mibiri mihya iri nga Yesu, Twendeshushana na mubake Yesu. Hatakiri repfa kandi neri bwonjo na buteho. Aho twendemusingya ko biro byoshe.'),
        VerseEntry(label: '4', text: 'Twendeshalima mu mbingu iri yo twameshunga, Mungu Tata na Mwami wetu, Yesu. Twendemusingya lingi na Mutongotsi wetu. Aho twendemusingya ko biro byoshe.'),
        VerseEntry(label: '5', text: 'Kiro kyera hofi kya rehika liwe Yesu, Basimirwe bo balindirakyo. Yesu endehika, nabo bendemoa naye. Aho twendemusingya ko biro byoshe.'),
      ],
    );
  }
}
class affichage101 extends StatelessWidget {
  //final Animal info;
  const affichage101({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 102,
      verses: const [
        VerseEntry(label: '1', text: 'NAMEBONEKYA kalamo, Nindikichirwe lubanja. Namekomibwa kutsibu, Mungu mo magala mani.'),
        VerseEntry(label: 'R', text: 'Ebiro byoshe Yesu ni hofi, Anibohola miriki yoshe. Buholo buwe Nameshungabo, Nikere kubuya ingye.'),
        VerseEntry(label: '2', text: 'Ingye nabaga napfire, He unihekera bibi Shigama ipfuha mwinda, Arepfa wahimagaro.'),
        VerseEntry(label: '3', text: 'Mwe\'pfuka rawe nahabwa Magala mekinda bibi Mwiwe nakochye himana, Byoshe byanishunga hano.'),
        VerseEntry(label: '4', text: 'Imoa lingi kutsibu, Yesu anitsiyire. Tsene na ko biro byoshe Nesingya restina liwe.'),
        VerseEntry(label: '5', text: 'Yesu mwirani mubuya Ashonde\'fuluka kandi. Ku retwala muheruki Ira mwa Mungu mwa Mbingu.'),
      ],
    );
  }
}
class affichage102 extends StatelessWidget {
  //final Animal info;
  const affichage102({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 103,
      verses: const [
        VerseEntry(label: '1', text: 'YESU ananiwatirira, Haleluya, Haleluya! Ananiuutya mutima, Yesu asingibwe.'),
        VerseEntry(label: 'R', text: 'Haleluya ko ninawimba Biro byoshe mwi\'moa lingi, Reba Yesu ye lwimbo lwani, Yesu asingibwe.'),
        VerseEntry(label: '2', text: 'Namehabwa byoshe ne Yesu, Haleluya, Haleluya! Ndangausha kiro na kindu, Yesu asingibwe.'),
        VerseEntry(label: '3', text: 'Anikindira na bulenda, Haleluya! Anibisha mwa minwe yiwe, Yesu asingibwe.'),
        VerseEntry(label: '4', text: 'Atetsi aniwibirira, Haleluya, Haleluya! Kiro nangashonwa kutsibu, Yesu asingibwe.'),
        VerseEntry(label: '5', text: 'Amenibohola mwa bibi, Haleluya, Haleluya! Nishiyire Mwami munene, Yesu asingibwe'),
        VerseEntry(label: '6', text: 'Anishungya bya bikwirire, Haleluya, Haleluya! Namusima mwa mutimani, Yesu asingibwe!'),
      ],
    );
  }
}
class affichage103 extends StatelessWidget {
  const affichage103({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 104,
      verses: const [
        VerseEntry(label: '1', text: 'MUNGU ho yonatushalimya Mwa nsiyi na bunene buwe. Ni yende yangamuhangira Iwasa ulo mwimirire?'),
        VerseEntry(label: '2', text: 'Kwa mira mwa bandu ba Mungu, Herode ashondemalabo. Ahiraga Petre mwe\'tsamu, Nianamumina kutsibu.'),
        VerseEntry(label: '3', text: 'Bakristu bahemaga Mungu, Mwa kiro bawikiritsanya. Mutima wa Mungu endyabo Kwi wimirira kukwirire.'),
        VerseEntry(label: '4', text: 'Bahulikya niakongota ho, Mbendoyo yoshonde wingira? Bamenya ku Petro ahika, Baumfa ni amulenge uwe.'),
        VerseEntry(label: '5', text: 'Babutsa wameboholwote? Itsuka mwa bipfundo byoshe? Utupfulireo wo kushe, Kwa shauminulwa miriki.'),
        VerseEntry(label: '6', text: 'Mungu ho yaumfa rehema, Atuma malayka mwe\'tsamu. Akochye bohola muminwa Nepfungula byuma na miti.'),
        VerseEntry(label: '7', text: 'Miriki na byuma byatoka, Nameba newambala ngimba. Balangi nibayire tulo, Nabere natoka mwe\'tsamu.'),
        VerseEntry(label: '8', text: 'Na tutsi lwikingula chuba, Binaba nga kuno biloto. Nabere nalambula mesha, Malayka niatokireho.'),
        VerseEntry(label: '9', text: 'Kwe kolera abandu bewe, Malayka batumwa ne Mungu. Balange ba bamwimirire Kwilama mishono ya mubi.'),
      ],
    );
  }
}
class affichage104 extends StatelessWidget {
  //final Animal info;
  const affichage104({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 105,
      verses: const [
        VerseEntry(label: '1', text: 'MUNGU ho ye butsibu bwetu, Biruu byetu byoshe. Na mwiye mwinihire wetu Mwa kati ka bitsibu. Nina bubi ahikire, Kwitubahya itwe. Anayiambikire Na bubi na bitingo, He tutatumubaha.'),
        VerseEntry(label: '2', text: 'Magala metu matikochye Tuhimanira iwe. He netwe twawimana mwiye, Yena magala metu. Mbendoyo, retsina liwe, Ni Yesu Kristu ho Ye Ninakuwetu\'yo. Ye Nina rehimana, Ne shinga bwami buwe.'),
        VerseEntry(label: '3', text: 'He kiro bichire byalua Mo kati ka bihuo, Hakeba Mungu ali netwe, Ni hate kye rebahya. Amubi anamehimwa, Na butsibu buwe. Atangakiyiraki, Ku kututsikya itwe, Kinwa ho kyamuhima.'),
        VerseEntry(label: '4', text: 'Abinwa bya Mungu bitsibu, Ni tutiwibirire. Ku bwishi bwa mitima yetu Atulwa mwa resima. Atuyitsibuhiritsa, Tuliende hulukya Kalamo na bya bitwe. Nga kwa Mungu ashonda, Tushibe na bubake.'),
      ],
    );
  }
}
class affichage105 extends StatelessWidget {
  //final Animal info;
  const affichage105({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 106,
      verses: const [
        VerseEntry(label: '1', text: 'RETSINA ra Yesu nitsiyirero, Iriyo nguba ninayinihire. Kiro nan gashekwa na banyakyetu, Retsina ra Yesu wo mwandu wani.'),
        VerseEntry(label: 'R', text: 'Eretsineri ni ra bishishalo, Rinangwasikya mwa malenda moshe Ne retsineri ranilamitse\'nye, Na mutimani alamire kushe.'),
        VerseEntry(label: '2', text: 'Ngeba mu bwonjo lin aniwasikya, Na mwitsimya kebika mwa njirani. Nikewingira mu maale mangi, \'Tsina ra Yesu mo magala mani.'),
        VerseEntry(label: '3', text: 'Retsina ra Yesu litibanahwe, Amandi moshe mendeyitsimira. Na bukwire bwa kihuo bwendehwa, Retsina ra Yesu ho rendeshiba.'),
      ],
    );
  }
}
class affichage106 extends StatelessWidget {
  //final Animal info;
  const affichage106({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 107,
      verses: const [
        VerseEntry(label: '1', text: 'YESU anegenire mbu ndi mulamuna. Ongo asinge kushe. Na byoshe byaweteko binahera byani, Ongo asinge kushe. Andokitse mwa bibi, nashishirwe ingye, Anihulukitsaga na shigama yiwe, Nameoyibwa naye, ingye nasimire, Ongo asinge kushe.'),
        VerseEntry(label: '2', text: 'Naherwe na bubuya bwoshe bwakolaga Ongo asinge kushe. Na mwa bitsibu byoshe anerengwasikya, Ongo asinge kushe. Echya bitsibu na magala mani moshe, Anerebindulao nyaniha buholo. Ongo asinge reba anerenyumfira, Ongo asinge kushe.'),
        VerseEntry(label: '3', text: 'Niwete mwandu akwirire yoluulu, Ongo asinge kushe Hashibya hake nyatushunga ngoa nyingi, Ongo asinge kushe. Bo bakomire bendelangala nge\'tsuba, Yesu endetwambika nsita ya kalamo. Tuyiringiriranye, endehika chuba, Ongo asinge kushe.'),
      ],
    );
  }
}
class affichage107 extends StatelessWidget {
  //final Animal info;
  const affichage107({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 108,
      verses: const [
        VerseEntry(label: '1', text: 'NGYE ndi mukristu ko biro byoshe, Kiro retsuba ratindekola. Ngye ndi mukristu, nineyahula, Eboshe bakenisheka ingye. Ngye ndi mukristu mwa mutimani, Kureba nimutsiyire Kristu. Ansiyi yani namuhereyo. Iye ho amenilamya mwete.'),
        VerseEntry(label: '2', text: 'Ngye ndi mukristu, kyeshalimekyo, Nameboholwa mwa bibi byani. Ngye ndi mukristu, batangambira Mwa micho mibi neri migomba. Ngye ndi mukristu, anshondeyelwa Ne bibi bya mo bihuo muno. Niri murayi, munyakye Yesu. Nendehimana ku bwishi bwaye.'),
        VerseEntry(label: '3', text: 'Ngye ndi mukristu, mugeni hano Mwibo ba becha bihuo bino. Anshunga byoshe biri bya busha, Ndi na kikandi kyehika mbingu. Ngye ndi mukristu, mwa mwani kandi, Muli\'luulu kwe bibi bysohe. Mutiendeshungwa muhemi muno, Kureba boshe baherwe  byoshe.'),
        VerseEntry(label: '4', text: 'Ngye ndi mukristu, aretsinaro Niyitsirero nga kuno lwimbo. Linanirukya na hambashiro, Ninashunga ho buholo bungi. Ngye ndi mukristu, mwa kiro repfa Rendekongota kwa lutsi lwani. Ni nendegenda ninisimire, Mwa mwani nendehikamo kushe.'),
      ],
    );
  }
}
class affichage108 extends StatelessWidget {
  //final Animal info;
  const affichage108({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 109,
      verses: const [
        VerseEntry(label: '1', text: 'MULAMYA atuhere\'moa Linene kwa kihuo. Mwa shashi siwe mwa tuendya, Nitwauuta  kushe. Iye ekere hauma netwe, Sa shashi siwe sitawetehwa. Asingibwe, Asingibwe, Ongo asinge kushe.'),
        VerseEntry(label: '2', text: 'Kikwirire twe tutsiyire Mulamya wetu Yesu Nitwabindula bandu bewe, Nitutiende\'tsika. Twendeba na lumoo lunene, Mwa kiranga byoshe byendetsika. Asingibwe, Asingibwe, Ongo asinge kushe.'),
        VerseEntry(label: '3', text: 'Mwitsimya mungi akehika, Na mwishi akebishama. Abya mishono bikehika, Ni bikanahwa chuba. Mu mbingu tutiende shubeshunga Biriro neri na bwonjo kandi. Asingibwe, Asingibwe, Ongo asinge kushe.'),
        VerseEntry(label: '4', text: 'Ni tutikitamira biryo Neri manyumba metu. Kureba atuhabwa byoshe Mwa shashi siwe Ongo. Anatuendya mu kinsi njira, Ne tuhekera mitsigo yetu. Asingibwe, Asingibwe, Ongo asinge kushe.'),
        VerseEntry(label: '5', text: 'Arewimirira Yesu hano Likwirire kutsibu Na kya lumoo kikwirire Kweshunga mesha mewe. Twendemumoera kushe uko, Kwa remushunga iye yewene. Asingibwe, Asingibwe, Ongo asinge kushe.'),
      ],
    );
  }
}
class affichage109 extends StatelessWidget {
  //final Animal info;
  const affichage109({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 110,
      verses: const [
        VerseEntry(label: '1', text: 'MU njira nyingi mo natsukaga, Mbu yenamoa mwa mutimani. Abwolo bwani bushube\'lua, He ye ho Yesu Kristu.'),
        VerseEntry(label: '2', text: 'Na mutim\'ali na bibi bingi, Nya ninahikire Mwami Yesu. Ira mwiye nahabwa kalamo, Na magala mehima.'),
        VerseEntry(label: '3', text: 'Mu nsiyi nene Mulamya wani Nyanahulukya kalamo kewe. Kiro nekala kuno kihuo, He ndi ne Yesu Kristu.'),
        VerseEntry(label: '4', text: 'Kiro nabawa na bandu bangi, Ngye nashondwerwe ne Mwami Yesu. Nsiyire kushe aremwimitsa, Nihike\'ra mwa Mungu.'),
      ],
    );
  }
}
class affichage110 extends StatelessWidget {
  //final Animal info;
  const affichage110({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 111,
      verses: const [
        VerseEntry(label: '1', text: 'NIWETE kalamo ka kashangi kale, Yesu ho ko kalamo kani. Abera wimgira mwa mutima wani Nyaniha burayi bungi.'),
        VerseEntry(label: 'R', text: 'Niwete remoa mwa mutima wani, Ongo Tata awichwiremo. Nikere mu kati ka kyaka kinene, Iye Yesu kyo kyaka kyani.'),
        VerseEntry(label: '2', text: 'Niwete kalamo na muyisha mungi, Ndahulukitse kiro kindu. Nakolaga kubi nyananishashira, Reba Yesu ye Mutongotsi.'),
        VerseEntry(label: '3', text: 'Mulamya anitokitse\'ngye mwe tongo, Mbera niri mwesha ra Ongo. Mu mfula, mu mwishi na bitsibu byoshe, Ingye na mbera mundu uwe.'),
        VerseEntry(label: '4', text: 'Arebaho rani ringakwira kushe, Niry\'anikolera Mulamya. Yesu ye kalamo na repfa ni ngoa, Kwa boshe bakomire kushe.'),
      ],
    );
  }
}
class affichage111 extends StatelessWidget {
  //final Animal info;
  const affichage111({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 112,
      verses: const [
        VerseEntry(label: '1', text: 'WE mwirani, siga buba, Niwatwalirabo Yesu. Kinsi ulo mwairani, Iye nyatiendepfa shoni.'),
        VerseEntry(label: 'R', text: 'Niwimire, Nikwimire, Nikwimire Yesu Kristu. Nikwimire, Ngwimirire, Nikiritsa kinwa kyawe.'),
        VerseEntry(label: '2', text: 'Niwasiga bibi byoshe, Niwaoga mwa shigama. Nyakwembika kwa bukwire, Akondekuhikya kwawe.'),
        VerseEntry(label: '3', text: 'Aminubo yawe yoshe, Niwaletayo halali. Uketsuka mu kipfutsa, Yesu wetu niane nawe.'),
        VerseEntry(label: '4', text: 'Na mwa kati ka remoa Ni wabwerekyalo Yesu. Yenawenee ye na mwami, Ali na muyisha mungi.'),
        VerseEntry(label: '5', text: 'Uyirete\'ra mwa Yesu, Amubiri wawe woshe. Na byoshe bya weteko, Ereshonda mbu bikome.'),
      ],
    );
  }
}
class affichage112 extends StatelessWidget {
  //final Animal info;
  const affichage112({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 113,
      verses: const [
        VerseEntry(label: '1', text: 'NDAANE sa Tata Mungu Sitakochyeybinduka. Saminirwe mwa shigama Ya Yesu Mutongotsi.'),
        VerseEntry(label: 'R', text: 'Butuku buketoka, Kihuo kiketsika. Binwa bya Ninakwetu Bitakochye binduka.'),
        VerseEntry(label: '2', text: 'Ukole nga Ibrahimu, Sindera yoluulu. Uanje na sa nyenyetsi, Ni wewimira kushe.'),
        VerseEntry(label: '3', text: 'Mwitsimya\'keba mwa njira, Ni twanawimirira. Welola, kashangi kake, Retsuba nyalikola.'),
        VerseEntry(label: '4', text: 'Na Bandu baketutamya, Ni twanawimirira. Yesu yonatuwasikya Mwa kati ka mishono.'),
        VerseEntry(label: '5', text: 'Mwirani utaweteki Ni twawimira Ongo. Yesu mwiretu munene Nyatitusige itwe.'),
        VerseEntry(label: '6', text: 'Mwa kati ka binwa bingi, Ni twawimira Ongo. Mu mbingu tukendeshunga, Byo twawimiriraga.'),
      ],
    );
  }
}
class affichage113 extends StatelessWidget {
  //final Animal info;
  const affichage113({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 114,
      verses: const [
        VerseEntry(label: '1', text: 'AREBAHO ra kwa kihuo Liri nge sholeka ne shola. Ulo sholeka kwa mubiri, Endeshola ipfa kabiri. He tukekolera Mulamya, Twendembwa luhembo mu mbingu. Tukebaho neri liripfa Mwa kati ka binwa bya Ongo.'),
        VerseEntry(label: '2', text: 'Mwa shashi nyingi sa Mulamya, Twawikiritsibwe ne Ongo. Na sa shashi sa sirengitse, Twabwirwe mbu tumukolere. Rebaho kuuma ne Yesu Mwa kati ka byoshe bya kihuo, Tukepfula na mwatsi uwe, Uyo ni munguruko wetu.'),
        VerseEntry(label: '3', text: 'Banya Yesu bendewingira Mu mbingu kwisingya Mulamya. Nani ngye anshonde hikamo, Ninawimba kuuma nabo. Twendesingya Mulamya Yesu, Iy\'atuulaga mwa shigama. Na bo bakolaga mu nsiyi, Bendemuamba biro byoshe.'),
      ],
    );
  }
}
class affichage114 extends StatelessWidget {
  //final Animal info;
  const affichage114({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 115,
      verses: const [
        VerseEntry(label: '1', text: 'RESHWA ra Mungu ramewera, Rihera rangasholwa tsene. Mo bashotsi, muhike chuba, Nge mwashola mirime yiwe.'),
        VerseEntry(label: 'R', text: 'Mungu wetu tukuhema, Tuma bakotsi ba mulimo. Nge bashongya miganda yoshe Ira mwawe Mulamya wetu.'),
        VerseEntry(label: '2', text: 'Niwatumabo mu makyera Na bandi mu kati ka mwishi. Kiro kwaba luoloolo, Niwatuma bashotsi bawe.'),
        VerseEntry(label: '3', text: 'We mukirisitu ulairweko Enda chuba, utalindaga. Ni walambula mesha mawe, Reba Yesu ahika chuba.'),
      ],
    );
  }
}
class affichage115 extends StatelessWidget {
  //final Animal info;
  const affichage115({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 116,
      verses: const [
        VerseEntry(label: '1', text: 'YESU atokaga mu mbingu, Nyanawingira kuno, Mwa bibi na mu mwitsimya Kwa retuufule\'twe.'),
        VerseEntry(label: 'R', text: 'Enda, Enda, Kola ko Yesu atsiyire. Niwahema kya muhango Kwa mbuto kwa kihuekyo.'),
        VerseEntry(label: '2', text: 'Bangi bapfa mwa mwitsimya, Bandu bo twichi kushe. Yaupfulirebw\'amwatsi, Mbu Twaherwe kalamo.'),
        VerseEntry(label: '3', text: 'Yopfulirebo kwa mwatsi Aba sa nganda soshe. Kinwa kya Yesu Mulamya, Anegene mbu wiche.'),
      ],
    );
  }
}
class affichage116 extends StatelessWidget {
  //final Animal info;
  const affichage116({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 117,
      verses: const [
        VerseEntry(label: '1', text: 'NINAKWETU Yesu atubutsa, Mbu mbe ngatuma\'nde nga yeshola? Bandu bangi bahera mwa bibi, Niwahabwa mwatsi wa sa shashi.'),
        VerseEntry(label: 'R', text: 'Tata Ongo, unibwire, Ni wawakya na muchanwa kwingye. Tata Ongo, unibwire, Ngulindire, unitume tsene.'),
        VerseEntry(label: '2', text: 'Mupfuku wa Ninakwetu Mungu, Abula mbu ndakwirire ingye. Akehabwa kwa muchananwa muhya, Nyanegene mbu nitume ingye.'),
        VerseEntry(label: '3', text: 'Hali bandi bangi aberepfa, Batechi kalamo kewe Yesu. Tutibite nge twabwerekyabo, Abinwa bya kalamo ka Yesu.'),
        VerseEntry(label: '4', text: 'Biro bya reshola bikendehwa, Abakotsi bendefulukibwa. Ninakwabo endebingulabo, Endenegena mbu: Kikwirirekyo.'),
      ],
    );
  }
}
class affichage117 extends StatelessWidget {
  //final Animal info;
  const affichage117({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 118,
      verses: const [
        VerseEntry(label: '1', text: 'MALENDA makendehwa tsene tsene, Na mipfumba yendekemerwa chuba. Na mutwe wani nendeterekao Mwa mbapfu siwe ulanipfiraga. :|: Nendeshungako ngoa na buholo, Mu mbingu kutyendeshubeba bibi. :|:'),
        VerseEntry(label: '2', text: 'Biro bike ho nya mutima\'lumwa, Maale mamangi mali mwa mwitsimya. Sa ndiro sinerendoka mwa mesha, Reba ndetsi nalola ku Mulamya. :|: He mwa makyera matanga kochye\'hwa, Mu mbingu nindikibe na buyongwa. :|:'),
        VerseEntry(label: '3', text: 'Nikinatama mo biro bik\'omu, Hashiba hake, nyanishunga Yesu. Nendeba hale na maale moshe, Nendetamuka mwa minwe ya Yesu. :|: Kinsi kipfutsa kyendetabwa hale Mwa kyaka kyo Kirengitse retsuba. :|:'),
        VerseEntry(label: '4', text: 'Ndakilaire kwa minubo yani, Nendewibirirayo yoluulu. Ngetama biro bike kwa kihuo, Mu mbingu ndikyendepfa neri nuba. :|: Ne Ongo endetosa ndiro soshe, Endenetosa na maale moshe. :|:'),
      ],
    );
  }
}
class affichage118 extends StatelessWidget {
  //final Animal info;
  const affichage118({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 119,
      verses: const [
        VerseEntry(label: '1', text: 'ANSHONDEYA mu mbingu mwa kihuo kyani, Nahabwagakyo mira ne Tata Ongo. Na bandu boko baneremoa kushe, Kinsi wayako nyatashonde\'fuluka.'),
        VerseEntry(label: 'R', text: 'Tata we Ongo uniendye, Niwanioya mwa shigama ya Yesu. Ninatukula nga lubula, Unirubike mwa mutima\'komire.'),
        VerseEntry(label: '2', text: 'Ongo \'tuhere mwana uwe Yesu Kristu, Luhembo lunene lulengitsa byoshe. Abula mbu buholo kwimwe mwe boshe, Mo muli hale, nemwe muli hofi.'),
        VerseEntry(label: '3', text: 'Twaherwe nsiyi nyingi ku bwishi bwa Yesu, Na njira ya rehika mwa Ongo. Itwe  tutakiri bageni mwa mwawe, Twekukolera mu mutima wa nsiyi.'),
        VerseEntry(label: '4', text: 'Luhembo kwimwe na mwinihiro munene, Kwa reketsibwa ne Ongo \'lotangapfa. Na binwa biwe byo biryo bya bakotsi, Na kandi wo mwandu wa kalamo kale.'),
      ],
    );
  }
}
class affichage119 extends StatelessWidget {
  //final Animal info;
  const affichage119({super.key, });

  @override
  Widget build(BuildContext context) {
    return const ChantPage(
      pageIndex: 120,
      verses: const [
        VerseEntry(label: '1', text: 'TWENDESHUNGANA ne Yesu Mulamya, Twendemwimbira nyimbo sikwirire. Twe boshe twendeba twahike\'ramwe, Mu mbingu kukendeba nyimbo nyingi. We munyakyetu, mbe ni aulindaki? Uhike chuba, nge twawimitsanya. Ne Yesu Mulamya endeba bawe, Wendewikala naye biro byoshe.'),
        VerseEntry(label: '2', text: 'Sa ndiro setu sa kuno kihuo Sendehwa ali yo twamulolako. Itwe tuli bageni kwa kihuo, Tuwete kihuo kyetu ni mbingu. Ongo Tata \'tulangira kihuo, Kitemo bubi, kite na mikonsi. Ali yo twahikako nitwamoa, Lumoo lunene lwa biro byoshe.'),
        VerseEntry(label: '3', text: 'Alwichi lwako lute kwa kihuo, Ne lwichi ulo lo lwichi lwa kalamo, Alulangula nga kuno kiyoa. Netwe twendebinduka twahikako, Twendeshushana ne Yesu Mulamya. Twendewambikwa ngimba sitakwire, Ne Yesu niawikere kwa kipfumbi, Twendemushunga Yesu Mutongotsi.'),
        VerseEntry(label: '4', text: 'Mu mbingu muli kipfumbi kya Mungu, Kinene, kikomire kitendere. Kitsingwirweko na bo malayika, Baremuamba a Mwana wa ndama. Uko kuli na muti wa kalamo, Ku kinsi mwetsi ni kuli kipfuma. Na masani wa muti wa kalamo Bo bushake bwelamya bandu boshe. '),
      ],
    );
  }
}