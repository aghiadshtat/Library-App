import '../generated/l10n.dart';
import '../models/app_exception.dart';

String authErrorMessage(S localizations, AppException error) {
  return switch (error.type) {
    AppExceptionType.validation ||
    AppExceptionType.unauthorized => localizations.invalidCredentials,
    AppExceptionType.sessionExpired => localizations.sessionExpired,
    AppExceptionType.forbidden => localizations.adminAccessDenied,
    AppExceptionType.conflict => localizations.loginFailed,
    AppExceptionType.network => localizations.networkError,
    AppExceptionType.timeout => localizations.timeoutError,
    AppExceptionType.server => localizations.serverError,
    // AppExceptionType.unknown => localizations.loginFailed,
    AppExceptionType.unknown => error.message ,

  };
}
