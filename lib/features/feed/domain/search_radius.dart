/// Rayon de recherche proposé sur la vue carte (1, 5 ou 20 km).
enum SearchRadius {
  km1(1),
  km5(5),
  km20(20);

  const SearchRadius(this.kilometers);

  final double kilometers;
}
