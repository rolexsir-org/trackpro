import 'package:flutter/foundation.dart';

import 'search_normalization.dart';

@immutable
class QuranVerse {
  const QuranVerse({required this.reference, required this.topic, required this.arabic, required this.sourceUrl});

  final String reference;
  final String topic;

  /// Verbatim text captured from the linked official Tanzil Navigator page,
  /// including visible marks and bidi controls. Do not normalize, re-space,
  /// transliterate or edit; see the exact-source audit fixture.
  final String arabic;
  final String sourceUrl;

  String get searchableText => normalizeSearchText('$reference $topic $arabic');
}

/// A small, source-verified selection for the introductory learning material;
/// this is not a complete Quran text or a standalone Quran reader.
const quranVerses = <QuranVerse>[
  QuranVerse(
    reference: 'Qur’an 2:177',
    topic: 'Belief, giving, worship, keeping promises and patience',
    sourceUrl: 'https://tanzil.net/#2:177',
    arabic: '۞ لَّيْسَ الْبِرَّ أَن تُوَلُّوا وُجُوهَكُمْ قِبَلَ الْمَشْرِقِ وَالْمَغْرِبِ وَلَٰكِنَّ الْبِرَّ مَنْ آمَنَ بِاللَّهِ وَالْيَوْمِ الْآخِرِ وَالْمَلَائِكَةِ وَالْكِتَابِ وَالنَّبِيِّينَ وَآتَى الْمَالَ عَلَىٰ حُبِّهِ ذَوِي الْقُرْبَىٰ وَالْيَتَامَىٰ وَالْمَسَاكِينَ وَابْنَ السَّبِيلِ وَالسَّائِلِينَ وَفِي الرِّقَابِ وَأَقَامَ الصَّلَاةَ وَآتَى الزَّكَاةَ وَالْمُوفُونَ بِعَهْدِهِمْ إِذَا عَاهَدُوا ۖ وَالصَّابِرِينَ فِي الْبَأْسَاءِ وَالضَّرَّاءِ وَحِينَ الْبَأْسِ ۗ أُولَٰئِكَ الَّذِينَ صَدَقُوا ۖ وَأُولَٰئِكَ هُمُ الْمُتَّقُونَ ‎﴿١٧٧﴾‏',
  ),
  QuranVerse(
    reference: 'Qur’an 49:13',
    topic: 'Human diversity and piety',
    sourceUrl: 'https://tanzil.net/#49:13',
    arabic: 'يَا أَيُّهَا النَّاسُ إِنَّا خَلَقْنَاكُم مِّن ذَكَرٍ وَأُنثَىٰ وَجَعَلْنَاكُمْ شُعُوبًا وَقَبَائِلَ لِتَعَارَفُوا ۚ إِنَّ أَكْرَمَكُمْ عِندَ اللَّهِ أَتْقَاكُمْ ۚ إِنَّ اللَّهَ عَلِيمٌ خَبِيرٌ ‎﴿١٣﴾‏',
  ),
  QuranVerse(
    reference: 'Qur’an 16:90',
    topic: 'Justice, excellence and giving',
    sourceUrl: 'https://tanzil.net/#16:90',
    arabic: '۞ إِنَّ اللَّهَ يَأْمُرُ بِالْعَدْلِ وَالْإِحْسَانِ وَإِيتَاءِ ذِي الْقُرْبَىٰ وَيَنْهَىٰ عَنِ الْفَحْشَاءِ وَالْمُنكَرِ وَالْبَغْيِ ۚ يَعِظُكُمْ لَعَلَّكُمْ تَذَكَّرُونَ ‎﴿٩٠﴾‏',
  ),
  QuranVerse(
    reference: 'Qur’an 5:6',
    topic: 'Purification in connection with prayer',
    sourceUrl: 'https://tanzil.net/#5:6',
    arabic: 'يَا أَيُّهَا الَّذِينَ آمَنُوا إِذَا قُمْتُمْ إِلَى الصَّلَاةِ فَاغْسِلُوا وُجُوهَكُمْ وَأَيْدِيَكُمْ إِلَى الْمَرَافِقِ وَامْسَحُوا بِرُءُوسِكُمْ وَأَرْجُلَكُمْ إِلَى الْكَعْبَيْنِ ۚ وَإِن كُنتُمْ جُنُبًا فَاطَّهَّرُوا ۚ وَإِن كُنتُم مَّرْضَىٰ أَوْ عَلَىٰ سَفَرٍ أَوْ جَاءَ أَحَدٌ مِّنكُم مِّنَ الْغَائِطِ أَوْ لَامَسْتُمُ النِّسَاءَ فَلَمْ تَجِدُوا مَاءً فَتَيَمَّمُوا صَعِيدًا طَيِّبًا فَامْسَحُوا بِوُجُوهِكُمْ وَأَيْدِيكُمْ مِّنْهُ ۚ مَا يُرِيدُ اللَّهُ لِيَجْعَلَ عَلَيْكُم مِّنْ حَرَجٍ وَلَٰكِن يُرِيدُ لِيُطَهِّرَكُمْ وَلِيُتِمَّ نِعْمَتَهُ عَلَيْكُمْ لَعَلَّكُمْ تَشْكُرُونَ ‎﴿٦﴾‏',
  ),
  QuranVerse(
    reference: 'Qur’an 4:103',
    topic: 'Prayer at prescribed times',
    sourceUrl: 'https://tanzil.net/#4:103',
    arabic: 'فَإِذَا قَضَيْتُمُ الصَّلَاةَ فَاذْكُرُوا اللَّهَ قِيَامًا وَقُعُودًا وَعَلَىٰ جُنُوبِكُمْ ۚ فَإِذَا اطْمَأْنَنتُمْ فَأَقِيمُوا الصَّلَاةَ ۚ إِنَّ الصَّلَاةَ كَانَتْ عَلَى الْمُؤْمِنِينَ كِتَابًا مَّوْقُوتًا ‎﴿١٠٣﴾‏',
  ),
  QuranVerse(
    reference: 'Qur’an 2:43',
    topic: 'Prayer and zakat',
    sourceUrl: 'https://tanzil.net/#2:43',
    arabic: 'وَأَقِيمُوا الصَّلَاةَ وَآتُوا الزَّكَاةَ وَارْكَعُوا مَعَ الرَّاكِعِينَ ‎﴿٤٣﴾‏',
  ),
];
