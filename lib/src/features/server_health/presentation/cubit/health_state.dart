part of 'health_cubit.dart';

enum HealthStatus { initial, checking, healthy, unhealthy }

@immutable
class HealthState {
  const HealthState({this.status = HealthStatus.initial, this.errorMessage});

  final HealthStatus status;
  final String? errorMessage;

  HealthState copyWith({
    HealthStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return HealthState(
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HealthState &&
        other.status == status &&
        other.errorMessage == errorMessage;
  }

  @override
  int get hashCode => Object.hash(status, errorMessage);
}
