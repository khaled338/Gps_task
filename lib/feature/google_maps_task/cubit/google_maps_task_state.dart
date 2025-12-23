enum AvailabilityStatus { available, unavailable }

class GoogleMapsTaskState {
  final AvailabilityStatus status;
  final double pinLat;
  final double pinLng;
  final bool isMoving;

  GoogleMapsTaskState({
    this.status = AvailabilityStatus.available,
    this.pinLat = 0.0,
    this.pinLng = 0.0,
    this.isMoving = false,
  });

  GoogleMapsTaskState copyWith({
    AvailabilityStatus? status,
    double? pinLat,
    double? pinLng,
    bool? isMoving,
  }) {
    return GoogleMapsTaskState(
      status: status ?? this.status,
      pinLat: pinLat ?? this.pinLat,
      pinLng: pinLng ?? this.pinLng,
      isMoving: isMoving ?? this.isMoving,
    );
  }
}
