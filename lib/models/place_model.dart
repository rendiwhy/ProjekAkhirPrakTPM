class PlaceModel {
  final String title;
  final String era;
  final double lat;
  final double lng;
  final String desc;
  final String fullDesc;
  final String image;
  final String imageOld;
  final String personaName;
  final String systemPrompt;
  final String mapUrl;
  double distanceInMeters;

  PlaceModel({
    required this.title,
    required this.era,
    required this.lat,
    required this.lng,
    required this.desc,
    required this.fullDesc,
    required this.image,
    required this.imageOld,
    required this.personaName,
    required this.systemPrompt,
    required this.mapUrl,
    this.distanceInMeters = 0.0,
  });
}
