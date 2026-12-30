import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';

import 'package:my_lib/services/api_service.dart';
import 'package:my_lib/services/secure_storage_service.dart';

void main() {
  late ApiService apiService;

  setUp(() {
    apiService = ApiService(secureStorage: SecureStorageService());
  });

  test('shows Laravel validation messages to the user', () {
    final requestOptions = RequestOptions(path: '/register');
    final error = DioException(
      requestOptions: requestOptions,
      response: Response(
        requestOptions: requestOptions,
        statusCode: 422,
        data: {
          'message': 'The given data was invalid.',
          'errors': {
            'phone': ['The phone number has already been taken.'],
          },
        },
      ),
      type: DioExceptionType.badResponse,
    );

    expect(
      apiService.getErrorMessage(error),
      'The phone number has already been taken.',
    );
  });

  test('does not expose internal server response details', () {
    final requestOptions = RequestOptions(path: '/orders');
    final error = DioException(
      requestOptions: requestOptions,
      response: Response(
        requestOptions: requestOptions,
        statusCode: 500,
        data: {'message': 'SQLSTATE[secret internal details]'},
      ),
      type: DioExceptionType.badResponse,
    );

    expect(
      apiService.getErrorMessage(error),
      'A server error occurred. Please try again later.',
    );
  });

  test('explains connection failures without exposing exception details', () {
    final error = DioException(
      requestOptions: RequestOptions(path: '/books'),
      type: DioExceptionType.connectionError,
      message: 'low-level socket details',
    );

    expect(
      apiService.getErrorMessage(error),
      'Could not connect to the server. Check your internet connection.',
    );
  });
}
