import 'package:flutter_bloc/flutter_bloc.dart';
import 'google_maps_task_state.dart';

class GoogleMapsTaskCubit extends Cubit<GoogleMapsTaskState> {
  GoogleMapsTaskCubit()
    : super(
        GoogleMapsTaskState(pinLat: 30.0444, pinLng: 31.2357),
      ); // Default to Cairo coordinates

  void toggleAvailability() {
    final newStatus = state.status == AvailabilityStatus.available
        ? AvailabilityStatus.unavailable
        : AvailabilityStatus.available;
    emit(state.copyWith(status: newStatus));
  }

  void movePin(double lat, double lng) {
    emit(state.copyWith(isMoving: true));
    // Simulate a slight delay or just emit the new position
    // In a real app, this might come from a stream of locations
    emit(state.copyWith(pinLat: lat, pinLng: lng, isMoving: false));
  }

  void moveToRandomLocation() {
    // Just for demonstration
    final randomLat = 30.0444 + (0.01 * (DateTime.now().millisecond % 10));
    final randomLng = 31.2357 + (0.01 * (DateTime.now().microsecond % 10));
    movePin(randomLat, randomLng);
  }
}
