/// 14 основных аллергенов ЕС. [tag] — код аллергена в Open Food Facts.
///
/// [pattern] ищет аллерген прямо в тексте состава (ru, kk, en): в базе бывает
/// заполнен состав, но не проставлены теги аллергенов.
/// shortcut: «без глютена» тоже считается находкой, ошибка в безопасную сторону.
enum Allergen {
  milk('en:milk',
      r'молок|молоч|сливк|сливоч|сыворот|казеин|лактоз|сүт|milk|lactose|whey|casein|cream|(?<!cocoa |peanut |shea )butter'),
  nuts('en:nuts',
      r'орех|миндал|фундук|кешью|фисташ|жаңғақ|бадам|nuts?(?!\p{L})|hazelnut|almond|walnut|cashew|pistachio|pecan'),
  peanuts('en:peanuts', r'арахис|жержаңғақ|peanut'),
  gluten('en:gluten',
      r'пшени|глютен|клейковин|ячмен|ржан|ржи|рожь|овс|овёс|солод|бидай|арпа|wheat|gluten|barley|rye(?!\p{L})|oats?(?!\p{L})|malt(?!o)'),
  eggs('en:eggs', r'яйц|яич|жұмыртқа|eggs?(?!\p{L})|albumin'),
  soybeans('en:soybeans', r'соя|сои|соев|soy'),
  fish('en:fish', r'рыб|балық|fish|salmon|tuna|лосос|тунец'),
  crustaceans('en:crustaceans', r'кревет|краб|ракообраз|shrimp|prawn|crab|lobster'),
  molluscs('en:molluscs', r'моллюск|мидии|кальмар|устриц|mollus|mussel|squid|oyster'),
  sesame('en:sesame-seeds', r'кунжут|күнжіт|sesame|tahini'),
  mustard('en:mustard', r'горчи|қыша|mustard'),
  celery('en:celery', r'сельдере|балдыркөк|celery|celeriac'),
  lupin('en:lupin', r'люпин|lupin'),
  sulphites('en:sulphur-dioxide-and-sulphites', r'сульфит|диоксид серы|sulphite|sulfite|sulphur dioxide|[eе]22[0-8]');

  const Allergen(this.tag, this.pattern);

  final String tag;
  final String pattern;

  /// Перед словом не должно быть буквы: «жаңғақ» не находится в «жержаңғақ».
  bool isIn(String text) =>
      RegExp('(?<!\\p{L})(?:$pattern)', caseSensitive: false, unicode: true)
          .hasMatch(text);

  static Set<Allergen> fromTags(Iterable<Object?> tags) =>
      values.where((a) => tags.contains(a.tag)).toSet();

  static Set<Allergen> fromNames(Iterable<Object?> names) =>
      values.where((a) => names.contains(a.name)).toSet();
}
