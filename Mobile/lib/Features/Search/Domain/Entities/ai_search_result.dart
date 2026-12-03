import 'package:medlink/Features/ProviderProfile/Domain/Entites/provider_profile.dart';
import 'package:medlink/Features/Search/Domain/Entities/search_item_entity.dart';

class AiSearchResult {
  /// Verified MedLink providers, which can be opened and booked.
  final List<ProviderProfile> providers;

  /// Places outside MedLink, suggested by the AI and not verified.
  final List<SearchItemEntity> externalPlaces;

  const AiSearchResult({
    this.providers = const [],
    this.externalPlaces = const [],
  });

  bool get isEmpty => providers.isEmpty && externalPlaces.isEmpty;
}
