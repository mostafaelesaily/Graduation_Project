import 'package:medlink/Features/ProviderProfile/Domain/Entites/provider_details.dart';
import 'package:medlink/Features/ProviderProfile/Domain/Entites/provider_profile.dart';

abstract class ProviderRepository {
  Future<List<ProviderProfile>> getProviders({int pageSize = 10});

  Future<ProviderDetails> getDetails(String providerId);

  Future<bool> isSlotAvailable(String providerId, DateTime slot);

  /// Returns the id of the new booking.
  Future<String> book(String providerId, DateTime slot);
}
