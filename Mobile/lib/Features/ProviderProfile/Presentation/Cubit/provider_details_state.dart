import 'package:medlink/Features/ProviderProfile/Domain/Entites/provider_details.dart';

enum ProviderDetailsStatus { loading, success, failure }

class ProviderDetailsState {
  final ProviderDetailsStatus status;
  final ProviderDetails? details;
  final double? distanceInKm;
  final DateTime? nextSlot;

  const ProviderDetailsState({
    this.status = ProviderDetailsStatus.loading,
    this.details,
    this.distanceInKm,
    this.nextSlot,
  });
}
