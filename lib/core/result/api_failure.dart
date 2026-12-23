/// A short, clear reason that something did not work.
class ApiFailure {
  final String message;
  const ApiFailure(this.message);

  @override
  String toString() => message;
}
