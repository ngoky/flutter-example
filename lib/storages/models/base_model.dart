abstract class BaseModel {
  Map<String, dynamic> toJson();

  /// Generic parser with builder
  static T fromJson<T extends BaseModel>(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) builder,
  ) {
    return builder(json);
  }

  /// Optional for dynamic registration (if needed in future)
  static final Map<String, BaseModel Function(Map<String, dynamic>)> _registry =
      {};

  static void register<T extends BaseModel>(
      BaseModel Function(Map<String, dynamic>) builder) {
    _registry[T.toString()] = builder;
  }

  static T? parse<T extends BaseModel>(Map<String, dynamic> json) {
    final builder = _registry[T.toString()];
    return builder != null ? builder(json) as T : null;
  }
}
