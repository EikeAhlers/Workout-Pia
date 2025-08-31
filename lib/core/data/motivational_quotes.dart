class MotivationalQuotes {
  static const List<String> quotes = [
    "Das einzige schlechte Training ist das, das nicht stattgefunden hat.",
    "Dein Körper kann es schaffen. Du musst nur deinen Geist überzeugen.",
    "Fitness bedeutet nicht, besser als andere zu sein. Es bedeutet, besser zu werden als du warst.",
    "Die Grundlage für alles Glück ist gute Gesundheit.",
    "Kümmere dich um deinen Körper. Es ist der einzige Ort, den du zum Leben hast.",
    "Ein gesundes Äußeres beginnt von innen.",
    "Sport ist eine Feier dessen, was dein Körper kann, keine Bestrafung für das, was du gegessen hast.",
    "Der erste Reichtum ist Gesundheit.",
    "Fitness ist wie eine Beziehung. Du kannst nicht schummeln und erwarten, dass es funktioniert.",
    "Deine Gesundheit ist eine Investition, keine Ausgabe.",
    "Stark ist das neue Schön.",
    "Fortschritt, nicht Perfektion.",
    "Jedes Training ist Fortschritt.",
    "Glaube an dich und alles, was du bist.",
    "Der Schmerz, den du heute fühlst, wird die Stärke sein, die du morgen fühlst.",
    "Wünsche es dir nicht, arbeite dafür.",
    "Deine einzige Grenze ist dein Geist.",
    "Fordere dich heraus, denn niemand sonst wird es für dich tun.",
    "Großartige Dinge entstehen nie in der Komfortzone.",
    "Erfolg beginnt mit Selbstdisziplin.",
    "Jeder Tag ist eine neue Chance, stärker zu werden.",
    "Dein Körper ist dein Tempel. Halte ihn rein und stark.",
    "Kleine Schritte führen zu großen Veränderungen.",
    "Gesundheit ist nicht alles, aber ohne Gesundheit ist alles nichts.",
    "Trainiere nicht, weil du deinen Körper hasst, sondern weil du ihn liebst.",
  ];

  static String getRandomQuote() {
    final now = DateTime.now();
    final index = now.day % quotes.length;
    return quotes[index];
  }

  static String getDailyQuote() {
    // Use the day of year to ensure same quote for the whole day
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
    final index = dayOfYear % quotes.length;
    return quotes[index];
  }
}
