import "package:http/http.dart" as http;
import "dart:convert";
import "dart:math";

class Surah {
  String surahName;
  String surahNameArabic;
  String surahNameArabicLong;
  String surahNameTranslation;
  String revelationPlace;
  int totalAyah;
  int surahNo;

  Surah([
    this.surahName = "",
    this.surahNameArabic = "",
    this.surahNameArabicLong = "",
    this.surahNameTranslation = "",
    this.revelationPlace = "",
    this.totalAyah = 0,
    this.surahNo = 0,
  ]);

  static Surah fromJson(Map<String, dynamic> decoded) {
    return Surah(
      decoded["surahName"] ?? "",
      decoded["surahNameArabic"] ?? "",
      decoded["surahNameArabicLong"] ?? "",
      decoded["surahNameTranslation"] ?? "",
      decoded["revelationPlace"] ?? "",
      decoded["totalAyah"] ?? 0,
      decoded["surahNo"] ?? 0,
    );
  }

  static Future<List<Surah>> fetchSurahs() async {
    final url = Uri.parse("https://quranapi.pages.dev/api/surah.json");
    final response = await http.get(url);
    if (response.statusCode == 200) {
      String data = response.body;
      List<dynamic> decodedList = jsonDecode(data);
      dynamic new_surahs = decodedList
          .map((item) => Surah.fromJson(item))
          .toList();
      int l = new_surahs.length;
      for (int i = 0; i < l; i++) {
        Surah surah = new_surahs[i];
        String name = surah.surahNameArabic;
        surah.surahNo = i + 1;
      }
      return new_surahs;
    }
    return [];
  }

  static Future<List<String>> fetchChapter(Surah surah, [opt = "arabic1"]) async {
    String option = (opt == "arabic1" ? "arabic1" : "english");
    int number = surah.surahNo ?? 1;
    final url = Uri.parse("https://quranapi.pages.dev/api/$number.json");
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final List<dynamic> ayahsDynamic = data["arabic1"] ?? [];
      return ayahsDynamic.cast<String>();
    }
    return [];
  }

  static Surah getRandomSurah(List<Surah> surahs) {
    Random random = Random();
    int index = random.nextInt(surahs.length);
    return surahs[index];
  }
}
