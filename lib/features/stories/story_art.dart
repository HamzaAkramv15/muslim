/// Which vignette from the design grids (assets/images/vignettes, cropped by
/// tool/crop_vignettes.py) goes with which chapter. A picture is matched only
/// where it shows the chapter's own subject (the camel for Salih, the night
/// lantern street for Umar, the handmill for Fatima); every other chapter gets
/// a neutral landscape or still life from [_pool], which says nothing about the
/// story. No picture shows a prophet or a Companion.
const _own = <String, String>{
  // prophets (Ibn Kathir)
  'prophets/nuh': 'p1_08',
  'prophets/salih': 'p1_03',
  'prophets/shuaib': 'p1_01',
  'prophets/sulaiman': 'p1_04',
  'prophets/yusuf': 'p1_07',
  'prophets/ibrahim': 'p2_05',
  'prophets/ismail': 'p2_07',
  'prophets/musa': 'p2_02',
  'prophets/yunus': 'p2_03',
  'prophets/isa': 'p2_08',
  'prophets/muhammad': 'p3_03',
  'prophets/dawud': 'p1_29',
  'prophets/ayyub': 'p4_03',
  // Companions (Khalid)
  'sahaba/light': 'p4_32',
  'sahaba/c1': 'p2_24',
  'sahaba/c4': 'p1_20',
  'sahaba/c27': 'p2_21',
  'sahaba/c35': 'p2_22',
  // the four caliphs
  'caliphs/abubakr': 'p1_22',
  'caliphs/umar': 'p1_23',
  'caliphs/ali': 'p2_19',
  // women (Qutb)
  'women/khadeejah': 'p1_10',
  'women/sawdahaisha': 'p1_11',
  'women/faatimah': 'p1_12',
  'women/ummsalamah': 'p2_10',
  'women/ummsulaym': 'p2_11',
  'women/rufaydah': 'p2_13',
  'women/ummmabad': 'p2_14',
  'women/safiyyahm': 'p2_15',
  'women/ummammarah': 'p1_16',
  'women/khansaa': 'p1_30',
};

const _pool = [
  'p5_01',
  'p5_04',
  'p5_09',
  'p5_16',
  'p5_17',
  'p5_21',
  'p5_22',
  'p5_08',
  'p5_13',
  'p5_27',
  'p5_32',
  'p5_03',
];

/// Asset path of the vignette for a chapter. [kind] is the book (prophets,
/// sahaba, caliphs, women); [index] is the chapter's place, used to spread the
/// neutral pictures out.
String storyArt(String kind, String chapterId, int index) {
  final v = _own['$kind/$chapterId'] ?? _pool[index % _pool.length];
  return 'assets/images/vignettes/$v.webp';
}

/// True when the picture is the chapter's own subject rather than a neutral one.
bool storyArtIsOwn(String kind, String chapterId) =>
    _own.containsKey('$kind/$chapterId');
