abstract class Failure {
  final String message;
  const Failure(this.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

class ApiFailure extends Failure {
  final int? statusCode;
  const ApiFailure(super.message, {this.statusCode});
}

class StorageFailure extends Failure {
  const StorageFailure(super.message);
}

class CancelledFailure extends Failure {
  const CancelledFailure() : super('Request cancelled');
}
