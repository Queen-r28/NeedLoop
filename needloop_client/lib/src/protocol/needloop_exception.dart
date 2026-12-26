/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// Structured, client-safe exception thrown by needloop endpoints.
abstract class NeedloopException
    implements
        _isc.SerializableException,
        _isc.SerializableModel,
        _isc.ProtocolSerialization {
  NeedloopException._({
    required this.message,
    required this.code,
  });

  factory NeedloopException({
    required String message,
    required String code,
  }) = _NeedloopExceptionImpl;

  factory NeedloopException.fromJson(Map<String, dynamic> jsonSerialization) {
    return NeedloopException(
      message: jsonSerialization['message'] as String,
      code: jsonSerialization['code'] as String,
    );
  }

  /// Human-readable explanation suitable for display.
  String message;

  /// Stable machine-readable error code.
  String code;

  /// Returns a shallow copy of this [NeedloopException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  NeedloopException copyWith({
    String? message,
    String? code,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'NeedloopException',
      'message': message,
      'code': code,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'NeedloopException',
      'message': message,
      'code': code,
    };
  }

  @override
  String toString() {
    return 'NeedloopException(message: $message, code: $code)';
  }
}

class _NeedloopExceptionImpl extends NeedloopException {
  _NeedloopExceptionImpl({
    required String message,
    required String code,
  }) : super._(
         message: message,
         code: code,
       );

  /// Returns a shallow copy of this [NeedloopException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  NeedloopException copyWith({
    String? message,
    String? code,
  }) {
    return NeedloopException(
      message: message ?? this.message,
      code: code ?? this.code,
    );
  }
}
