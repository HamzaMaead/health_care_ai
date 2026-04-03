abstract class Failure {
  final String message;
  Failure(this.message);
}

class ServerFailure extends Failure {
  ServerFailure([super.message = 'حدث خطأ في الخادم']);
}

class NetworkFailure extends Failure {
  NetworkFailure([super.message = 'يرجى التحقق من اتصال الإنترنت الخاص بك']);
}

class CacheFailure extends Failure {
  CacheFailure([super.message = 'حدث خطأ أثناء تحميل البيانات المحلية']);
}

class ValidationFailure extends Failure {
  ValidationFailure(super.message);
}

class UnknownFailure extends Failure {
  UnknownFailure([super.message = 'حدث خطأ غير متوقع']);
}
