enum FishingMethod {
  trap('통발', '🪤', '게·새우·낙지류에 효과적'),
  gillNet('자망', '🕸️', '어군 회유로 이동성 어종에 효과적'),
  longLine('연승', '🎣', '참치·갈치·넙치류에 효과적');

  final String label;
  final String emoji;
  final String description;
  const FishingMethod(this.label, this.emoji, this.description);
}
