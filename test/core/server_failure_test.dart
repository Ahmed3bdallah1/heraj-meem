import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:heraj_meem/core/errors/failure.dart';

Response<dynamic> _res(int status, dynamic data) => Response(
      requestOptions: RequestOptions(path: 'auth/google'),
      statusCode: status,
      data: data,
    );

void main() {
  group('ServerFailure.fromResponse', () {
    test('reads code and message from the new error envelope', () {
      final f = ServerFailure.fromResponse(_res(403, {
        'success': false,
        'error': {
          'message': 'A verified phone number is required.',
          'code': 'PHONE_VERIFICATION_REQUIRED',
        },
      }));
      expect(f.code, 'PHONE_VERIFICATION_REQUIRED');
      expect(f.message, 'A verified phone number is required.');
      expect(f.statusCode, 403);
    });

    test('envelope without a code still gives the message', () {
      final f = ServerFailure.fromResponse(_res(400, {
        'success': false,
        'error': {'message': 'Validation failed'},
      }));
      expect(f.code, isNull);
      expect(f.message, 'Validation failed');
    });

    test('falls back to legacy message field', () {
      final f = ServerFailure.fromResponse(_res(400, {'message': 'Nope'}));
      expect(f.message, 'Nope');
      expect(f.code, isNull);
    });

    test('does not throw on a non-JSON body', () {
      final f = ServerFailure.fromResponse(_res(502, '<html>Bad gateway</html>'));
      expect(f.statusCode, 502);
      expect(f.message, isNotEmpty);
    });

    test('does not throw on a null body', () {
      final f = ServerFailure.fromResponse(_res(503, null));
      expect(f.message, 'Service is unavailable');
    });
  });
}
