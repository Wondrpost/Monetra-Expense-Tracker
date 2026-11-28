/// Parses a JSON number that may arrive as `num` or as a `String`
/// (FastAPI/Pydantic v2 serializes `Decimal` as a string, e.g. "35000.00").
double parseDouble(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.parse(value);
  throw FormatException('Cannot parse number from: $value');
}
