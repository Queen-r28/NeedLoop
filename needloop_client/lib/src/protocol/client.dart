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
import 'dart:async' as _ida;
import 'package:http/http.dart' as _i85jenna;
import 'package:needloop_client/src/protocol/account_summary.dart' as _ii2wa9mv;
import 'package:needloop_client/src/protocol/borrow_item.dart' as _ifix4yil;
import 'package:needloop_client/src/protocol/greetings/greeting.dart'
    as _im0kpjw2;
import 'package:needloop_client/src/protocol/help_request.dart' as _imj2tfpz;
import 'package:needloop_client/src/protocol/help_request_category.dart'
    as _io9ez0s1;
import 'package:needloop_client/src/protocol/help_request_urgency.dart'
    as _i317uclr;
import 'package:needloop_client/src/protocol/join_result.dart' as _ihxivnrz;
import 'package:needloop_client/src/protocol/room.dart' as _i2y0baga;
import 'package:needloop_client/src/protocol/room_event.dart' as _i6j4lgjh;
import 'package:needloop_client/src/protocol/room_summary.dart' as _i3ula12g;
import 'package:needloop_client/src/protocol/user_account_charge.dart'
    as _iujb5aa3;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'protocol.dart' as _il2as5qe;

/// By extending [EmailOtpIdpBaseEndpoint], the email identity provider
/// endpoints, including the passwordless sign-in with one-time passwords, are
/// made available on the server and enable the corresponding sign-in widget on
/// the client.
///
/// Extend [EmailIdpBaseEndpoint] instead for the password based sign-in only.
/// {@category Endpoint}
class EndpointEmailIdp extends _iaic.EndpointEmailOtpIdpBase {
  EndpointEmailIdp(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'emailIdp';

  /// Starts a passwordless login by sending a one-time password to [email].
  ///
  /// The code is sent whether or not an account is registered for the email.
  /// If none is, verifying the code lets the user create a new account.
  ///
  /// Always returns a login request ID, which must be passed to
  /// [verifyOtpLoginCode] together with the one-time password.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the email is
  ///   not valid.
  /// - [EmailAccountRequestExceptionReason.tooManyAttempts] if too many
  ///   one-time passwords have been requested for the email.
  @override
  _ida.Future<_isc.UuidValue> startOtpLogin({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startOtpLogin',
        {'email': email},
      );

  /// Verifies a one-time password and returns a token to complete the login.
  ///
  /// If [EmailAccountOtpVerificationResult.accountExists] is `true`, pass the
  /// token to [finishOtpLogin] to sign in. Otherwise, have the user accept the
  /// terms (and optionally set a password if
  /// [EmailAccountOtpVerificationResult.allowPassword] is `true`) and pass it
  /// to [finishOtpRegistration] to create the account.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts to verify the code.
  /// - [EmailAccountRequestExceptionReason.invalid] if no request exists for
  ///   the given [otpLoginRequestId] or [verificationCode] is invalid.
  @override
  _ida.Future<_iaic.EmailAccountOtpVerificationResult> verifyOtpLoginCode({
    required _isc.UuidValue otpLoginRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<_iaic.EmailAccountOtpVerificationResult>(
    'emailIdp',
    'verifyOtpLoginCode',
    {
      'otpLoginRequestId': otpLoginRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a passwordless login for an existing account and returns a new
  /// session.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [otpLoginToken] is
  ///   invalid or no account exists for the email.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<_iacc.AuthSuccess> finishOtpLogin({
    required String otpLoginToken,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishOtpLogin',
    {'otpLoginToken': otpLoginToken},
  );

  /// Completes a passwordless login for an email without an account, by
  /// creating a new auth user with a profile and attaching the verified email
  /// to it.
  ///
  /// Must only be called after the user accepted the terms. The [password] is
  /// optional, and may only be set if
  /// [EmailAccountOtpVerificationResult.allowPassword] was `true`.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if a password is
  ///   given but not allowed, or it does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [otpLoginToken] is
  ///   invalid or an account already exists for the email.
  ///
  /// Returns a session for the newly created user.
  @override
  _ida.Future<_iacc.AuthSuccess> finishOtpRegistration({
    required String otpLoginToken,
    String? password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishOtpRegistration',
    {
      'otpLoginToken': otpLoginToken,
      'password': password,
    },
  );

  /// Logs in the user and returns a new session.
  ///
  /// Throws an [EmailAccountLoginException] in case of errors, with reason:
  /// - [EmailAccountLoginExceptionReason.invalidCredentials] if the email or
  ///   password is incorrect.
  /// - [EmailAccountLoginExceptionReason.tooManyAttempts] if there have been
  ///   too many failed login attempts.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<_iacc.AuthSuccess> login({
    required String email,
    required String password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'login',
    {
      'email': email,
      'password': password,
    },
  );

  /// Starts the registration for a new user account with an email-based login
  /// associated to it.
  ///
  /// Upon successful completion of this method, an email will have been
  /// sent to [email] with a verification link, which the user must open to
  /// complete the registration.
  ///
  /// Returns an account request ID, which can be used to complete the
  /// registration. If the email is already registered, the returned ID will not
  /// be valid.
  ///
  /// Throws an [EmailAccountRequestException] with reason
  /// [EmailAccountRequestExceptionReason.tooManyAttempts] if too many
  /// registrations have been started for [email] within the configured
  /// timeframe.
  @override
  _ida.Future<_isc.UuidValue> startRegistration({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startRegistration',
        {'email': email},
      );

  /// Verifies an account request code and returns a token
  /// that can be used to complete the account creation.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if no request exists
  ///   for the given [accountRequestId] or [verificationCode] is invalid.
  @override
  _ida.Future<String> verifyRegistrationCode({
    required _isc.UuidValue accountRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyRegistrationCode',
    {
      'accountRequestId': accountRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a new account registration, creating a new auth user with a
  /// profile and attaching the given email account to it.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [registrationToken]
  ///   is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  ///
  /// Returns a session for the newly created user.
  @override
  _ida.Future<_iacc.AuthSuccess> finishRegistration({
    required String registrationToken,
    required String password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishRegistration',
    {
      'registrationToken': registrationToken,
      'password': password,
    },
  );

  /// Requests a password reset for [email].
  ///
  /// If the email address is registered, an email with reset instructions will
  /// be send out. If the email is unknown, this method will have no effect.
  ///
  /// Always returns a password reset request ID, which can be used to complete
  /// the reset. If the email is not registered, the returned ID will not be
  /// valid.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to request a password reset.
  ///
  @override
  _ida.Future<_isc.UuidValue> startPasswordReset({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startPasswordReset',
        {'email': email},
      );

  /// Verifies a password reset code and returns a finishPasswordResetToken
  /// that can be used to finish the password reset.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to verify the password reset.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// If multiple steps are required to complete the password reset, this endpoint
  /// should be overridden to return credentials for the next step instead
  /// of the credentials for setting the password.
  @override
  _ida.Future<String> verifyPasswordResetCode({
    required _isc.UuidValue passwordResetRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyPasswordResetCode',
    {
      'passwordResetRequestId': passwordResetRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a password reset request by setting a new password.
  ///
  /// The [verificationCode] returned from [verifyPasswordResetCode] is used to
  /// validate the password reset request.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.policyViolation] if the new
  ///   password does not comply with the password policy.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<void> finishPasswordReset({
    required String finishPasswordResetToken,
    required String newPassword,
  }) => caller.callServerEndpoint<void>(
    'emailIdp',
    'finishPasswordReset',
    {
      'finishPasswordResetToken': finishPasswordResetToken,
      'newPassword': newPassword,
    },
  );

  @override
  _ida.Future<bool> hasAccount() => caller.callServerEndpoint<bool>(
    'emailIdp',
    'hasAccount',
    {},
  );
}

/// By extending [RefreshJwtTokensEndpoint], the JWT token refresh endpoint
/// is made available on the server and enables automatic token refresh on the client.
/// {@category Endpoint}
class EndpointJwtRefresh extends _iacc.EndpointRefreshJwtTokens {
  EndpointJwtRefresh(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'jwtRefresh';

  /// Creates a new token pair for the given [refreshToken].
  ///
  /// If [refreshToken] is omitted, cookie-mode web clients fall back to the
  /// configured HttpOnly refresh cookie. When neither source is present this
  /// throws [RefreshTokenNotFoundException], the same public "no usable refresh
  /// credential" exception used for unknown refresh tokens.
  ///
  /// Can throw the following exceptions:
  /// -[RefreshTokenMalformedException]: refresh token is malformed and could
  ///   not be parsed. Not expected to happen for tokens issued by the server.
  /// -[RefreshTokenNotFoundException]: refresh token is unknown to the server.
  ///   Either the token was deleted or generated by a different server.
  /// -[RefreshTokenExpiredException]: refresh token has expired. Will happen
  ///   only if it has not been used within configured `refreshTokenLifetime`.
  /// -[RefreshTokenInvalidSecretException]: refresh token is incorrect, meaning
  ///   it does not refer to the current secret refresh token. This indicates
  ///   either a malfunctioning client or a malicious attempt by someone who has
  ///   obtained the refresh token. In this case the underlying refresh token
  ///   will be deleted, and access to it will expire fully when the last access
  ///   token is elapsed.
  ///
  /// This endpoint is unauthenticated, meaning the client won't include any
  /// authentication information with the call.
  @override
  _ida.Future<_iacc.AuthSuccess> refreshAccessToken({String? refreshToken}) =>
      caller.callServerEndpoint<_iacc.AuthSuccess>(
        'jwtRefresh',
        'refreshAccessToken',
        {'refreshToken': refreshToken},
        authenticated: false,
      );
}

/// Tracks items lent between friends with cost-based return rules and automatic
/// account charging.
///
/// Requires authentication so all borrow/return activity and due balances are
/// securely tied to user accounts and persisted in PostgreSQL.
/// - Items costing strictly above ₹5 (`costRupees > 5`) require return.
/// - If unreturned past `dueAt` or marked unable to return, the **exact**
///   `costRupees` is automatically appended to the friend's account charge
///   ledger (never a random amount, and protected against double-charging by a
///   row lock + unique database index).
/// {@category Endpoint}
class EndpointBorrow extends _isc.EndpointRef {
  EndpointBorrow(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'borrow';

  /// Records a borrowed item for the signed-in owner.
  ///
  /// - If [isReturnable] is omitted, defaults to `costRupees > 5`.
  /// - If explicitly marked non-returnable (`isReturnable == false`),
  ///   [nonReturnableConfirmed] must be `true` so approval is validated on the
  ///   server; no time limit or payment request is activated.
  /// - If returnable (`true`), the time limit (`returnWindowHours` /
  ///   `returnWindowDays`) and 5-hour return-request payment flow are activated.
  _ida.Future<_ifix4yil.BorrowItem> recordBorrow({
    required String itemName,
    required String borrowerName,
    String? borrowerEmail,
    required double costRupees,
    String? notes,
    int? roomId,
    required int returnWindowDays,
    int? returnWindowHours,
    bool? isReturnable,
    required bool nonReturnableConfirmed,
  }) => caller.callServerEndpoint<_ifix4yil.BorrowItem>(
    'borrow',
    'recordBorrow',
    {
      'itemName': itemName,
      'borrowerName': borrowerName,
      'borrowerEmail': borrowerEmail,
      'costRupees': costRupees,
      'notes': notes,
      'roomId': roomId,
      'returnWindowDays': returnWindowDays,
      'returnWindowHours': returnWindowHours,
      'isReturnable': isReturnable,
      'nonReturnableConfirmed': nonReturnableConfirmed,
    },
  );

  /// Marks a borrowed item as returned (owner-only, locked, idempotent).
  _ida.Future<_ifix4yil.BorrowItem> markReturned({required int borrowItemId}) =>
      caller.callServerEndpoint<_ifix4yil.BorrowItem>(
        'borrow',
        'markReturned',
        {'borrowItemId': borrowItemId},
      );

  /// Owner requests the borrowed `> ₹5` item back, starting the 5-hour grace
  /// period before payment/charging activates.
  _ida.Future<_ifix4yil.BorrowItem> requestReturn({
    required int borrowItemId,
  }) => caller.callServerEndpoint<_ifix4yil.BorrowItem>(
    'borrow',
    'requestReturn',
    {'borrowItemId': borrowItemId},
  );

  /// Marks an unreturned `> ₹5` item as unable to return and automatically
  /// appends the **exact product cost** (`costRupees`) to the friend's account.
  ///
  /// Enforces the activation rule: payment activates ONLY when at least 5 hours
  /// have passed since [requestReturn] OR the item's return time limit (`dueAt`)
  /// has expired.
  _ida.Future<_iujb5aa3.UserAccountCharge> chargeUnreturnedItem({
    required int borrowItemId,
    String? reason,
  }) => caller.callServerEndpoint<_iujb5aa3.UserAccountCharge>(
    'borrow',
    'chargeUnreturnedItem',
    {
      'borrowItemId': borrowItemId,
      'reason': reason,
    },
  );

  /// Owner confirms the friend has paid/settled an automatically charged item.
  _ida.Future<_iujb5aa3.UserAccountCharge> markChargeSettled({
    required int borrowItemId,
  }) => caller.callServerEndpoint<_iujb5aa3.UserAccountCharge>(
    'borrow',
    'markChargeSettled',
    {'borrowItemId': borrowItemId},
  );

  /// Automatically sweeps any overdue unreturned `> ₹5` items involving the
  /// signed-in user, appends their exact cost to the friend's account, and
  /// returns the list of newly created charges.
  _ida.Future<List<_iujb5aa3.UserAccountCharge>> processOverdueCharges() =>
      caller.callServerEndpoint<List<_iujb5aa3.UserAccountCharge>>(
        'borrow',
        'processOverdueCharges',
        {},
      );

  /// Lists all borrow activity involving the signed-in user after automatically
  /// linking email-matched records and charging any overdue `> ₹5` items.
  _ida.Future<List<_ifix4yil.BorrowItem>> listMyActivity() =>
      caller.callServerEndpoint<List<_ifix4yil.BorrowItem>>(
        'borrow',
        'listMyActivity',
        {},
      );

  /// Returns the caller's live account due balance and itemized charge ledger.
  ///
  /// Automatically processes any overdue unreturned `> ₹5` items first so the
  /// account balance is always up to date.
  _ida.Future<_ii2wa9mv.AccountSummary> getAccountSummary() =>
      caller.callServerEndpoint<_ii2wa9mv.AccountSummary>(
        'borrow',
        'getAccountSummary',
        {},
      );

  /// Deletes a borrow record owned by the signed-in user (cascades any charge).
  _ida.Future<bool> deleteRecord({required int borrowItemId}) =>
      caller.callServerEndpoint<bool>(
        'borrow',
        'deleteRecord',
        {'borrowItemId': borrowItemId},
      );
}

/// Handles posting, listing, claiming, resolving, and real-time streaming of
/// room help requests.
/// {@category Endpoint}
class EndpointHelpRequest extends _isc.EndpointRef {
  EndpointHelpRequest(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'helpRequest';

  /// Persists a new help request in PostgreSQL and broadcasts it live to the room.
  ///
  /// Only active participants of [roomId] may post, and only while the room is
  /// in [RoomStatus.live].
  _ida.Future<_imj2tfpz.HelpRequest> createRequest({
    required int roomId,
    required String sessionToken,
    required String title,
    String? locationHint,
    required _io9ez0s1.HelpRequestCategory category,
    required _i317uclr.HelpRequestUrgency urgency,
  }) => caller.callServerEndpoint<_imj2tfpz.HelpRequest>(
    'helpRequest',
    'createRequest',
    {
      'roomId': roomId,
      'sessionToken': sessionToken,
      'title': title,
      'locationHint': locationHint,
      'category': category,
      'urgency': urgency,
    },
  );

  /// Atomically claims an [HelpRequestStatus.open] request for the caller.
  ///
  /// Uses a row-level lock (`FOR UPDATE`) inside a transaction to prevent two
  /// participants from double-claiming the same request simultaneously.
  _ida.Future<_imj2tfpz.HelpRequest> claimRequest({
    required int requestId,
    required String sessionToken,
  }) => caller.callServerEndpoint<_imj2tfpz.HelpRequest>(
    'helpRequest',
    'claimRequest',
    {
      'requestId': requestId,
      'sessionToken': sessionToken,
    },
  );

  /// Resolves a help request if the caller is the requester, claimer, or host.
  ///
  /// Uses a row-level lock inside a transaction so concurrent resolves stay
  /// consistent and idempotent.
  _ida.Future<_imj2tfpz.HelpRequest> resolveRequest({
    required int requestId,
    required String sessionToken,
  }) => caller.callServerEndpoint<_imj2tfpz.HelpRequest>(
    'helpRequest',
    'resolveRequest',
    {
      'requestId': requestId,
      'sessionToken': sessionToken,
    },
  );

  /// Returns all persisted help requests for [roomId] (newest first).
  ///
  /// Only active participants of [roomId] may list requests.
  _ida.Future<List<_imj2tfpz.HelpRequest>> listRequests({
    required int roomId,
    required String sessionToken,
  }) => caller.callServerEndpoint<List<_imj2tfpz.HelpRequest>>(
    'helpRequest',
    'listRequests',
    {
      'roomId': roomId,
      'sessionToken': sessionToken,
    },
  );

  /// Streams persisted and newly created/updated help requests for [roomId].
  ///
  /// Subscribes before querying PostgreSQL so updates emitted mid-read are not
  /// missed, yields existing requests for late joiners, then forwards live events.
  _ida.Stream<_imj2tfpz.HelpRequest> watchRequests({
    required int roomId,
    required String sessionToken,
  }) =>
      caller.callStreamingServerEndpoint<
        _ida.Stream<_imj2tfpz.HelpRequest>,
        _imj2tfpz.HelpRequest
      >(
        'helpRequest',
        'watchRequests',
        {
          'roomId': roomId,
          'sessionToken': sessionToken,
        },
        {},
      );
}

/// Manages room creation, anonymous joining, lifecycle start, and live sync.
/// {@category Endpoint}
class EndpointRoom extends _isc.EndpointRef {
  EndpointRoom(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'room';

  /// Creates a new room in [RoomStatus.waiting] and registers the caller as host.
  _ida.Future<_ihxivnrz.JoinResult> createRoom({
    required String title,
    required String nickname,
  }) => caller.callServerEndpoint<_ihxivnrz.JoinResult>(
    'room',
    'createRoom',
    {
      'title': title,
      'nickname': nickname,
    },
  );

  /// Joins an existing non-ended room using its 6-character [code] and an anonymous [nickname].
  _ida.Future<_ihxivnrz.JoinResult> joinRoom({
    required String code,
    required String nickname,
  }) => caller.callServerEndpoint<_ihxivnrz.JoinResult>(
    'room',
    'joinRoom',
    {
      'code': code,
      'nickname': nickname,
    },
  );

  /// Host-only action transitioning a room from [RoomStatus.waiting] to [RoomStatus.live].
  _ida.Future<_i2y0baga.Room> startRoom({
    required int roomId,
    required String sessionToken,
  }) => caller.callServerEndpoint<_i2y0baga.Room>(
    'room',
    'startRoom',
    {
      'roomId': roomId,
      'sessionToken': sessionToken,
    },
  );

  /// Host-only action ending a room and broadcasting the final summary live.
  ///
  /// Marks the room as [RoomStatus.ended] in PostgreSQL (blocking new joins,
  /// posts, and claims) and emits [RoomEventType.roomEnded] with session stats
  /// so every connected device switches immediately to the Session Ended view.
  _ida.Future<_i3ula12g.RoomSummary> endRoom({
    required int roomId,
    required String sessionToken,
  }) => caller.callServerEndpoint<_i3ula12g.RoomSummary>(
    'room',
    'endRoom',
    {
      'roomId': roomId,
      'sessionToken': sessionToken,
    },
  );

  /// Host-only cleanup deleting an already-ended room from PostgreSQL.
  ///
  /// Foreign keys on `participant` and `help_request` use `ON DELETE CASCADE`,
  /// so deleting the room removes all temporary session rows atomically.
  _ida.Future<bool> deleteEndedRoom({
    required int roomId,
    required String sessionToken,
  }) => caller.callServerEndpoint<bool>(
    'room',
    'deleteEndedRoom',
    {
      'roomId': roomId,
      'sessionToken': sessionToken,
    },
  );

  /// Subscribes an authorized participant to a room's real-time updates.
  ///
  /// Yields an initial [RoomEventType.snapshot] event loaded from PostgreSQL so
  /// late joiners and reconnects immediately see the full current room state.
  _ida.Stream<_i6j4lgjh.RoomEvent> watchRoom({
    required int roomId,
    required String sessionToken,
  }) =>
      caller.callStreamingServerEndpoint<
        _ida.Stream<_i6j4lgjh.RoomEvent>,
        _i6j4lgjh.RoomEvent
      >(
        'room',
        'watchRoom',
        {
          'roomId': roomId,
          'sessionToken': sessionToken,
        },
        {},
      );
}

/// This is an example endpoint that returns a greeting message through
/// its [hello] method.
/// {@category Endpoint}
class EndpointGreeting extends _isc.EndpointRef {
  EndpointGreeting(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'greeting';

  /// Returns a personalized greeting message: "Hello {name}".
  _ida.Future<_im0kpjw2.Greeting> hello(String name) =>
      caller.callServerEndpoint<_im0kpjw2.Greeting>(
        'greeting',
        'hello',
        {'name': name},
      );
}

class Modules {
  Modules(Client client) : _client = client;

  final Client _client;

  late final _iaic.Caller serverpod_auth_idp = _iaic.Caller(_client);

  late final _iacc.Caller serverpod_auth_core = _iacc.Caller(_client);
}

class Client extends _isc.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _isc.MethodCallContext,
      Object,
      StackTrace,
    )?
    onFailedCall,
    Function(_isc.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
    _i85jenna.Client? httpClientOverride,
  }) : super(
         host,
         _il2as5qe.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
         httpClientOverride: httpClientOverride,
       );

  late final EndpointEmailIdp emailIdp = EndpointEmailIdp(this);

  late final EndpointJwtRefresh jwtRefresh = EndpointJwtRefresh(this);

  late final EndpointBorrow borrow = EndpointBorrow(this);

  late final EndpointHelpRequest helpRequest = EndpointHelpRequest(this);

  late final EndpointRoom room = EndpointRoom(this);

  late final EndpointGreeting greeting = EndpointGreeting(this);

  late final Modules modules = Modules(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {
    'emailIdp': emailIdp,
    'jwtRefresh': jwtRefresh,
    'borrow': borrow,
    'helpRequest': helpRequest,
    'room': room,
    'greeting': greeting,
  };

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {
    'serverpod_auth_idp': modules.serverpod_auth_idp,
    'serverpod_auth_core': modules.serverpod_auth_core,
  };
}
