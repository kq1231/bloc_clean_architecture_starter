import '../../domain/entities/counter.dart';

/// Data Transfer Object (DTO) for the Counter entity.
///
/// Extends the domain entity and adds serialization logic.
/// This keeps the entity pure (no fromJson/toJson) while the model
/// handles the conversion between raw data and domain objects.
///
/// The repository implementation uses this class to convert
/// between the data source's raw data and the domain's entity.
class CounterModel extends Counter {
  const CounterModel([super.value = 0]);

  /// Create from raw JSON/Map (e.g., from SharedPreferences or API)
  factory CounterModel.fromJson(Map<String, dynamic> json) {
    return CounterModel(json['value'] as int? ?? 0);
  }

  /// Convert to JSON/Map for persistence
  Map<String, dynamic> toJson() => {'value': value};
}
