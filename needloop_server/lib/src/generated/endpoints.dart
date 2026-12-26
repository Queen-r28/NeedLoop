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
import 'package:needloop_server/src/generated/help_request_category.dart'
    as _ip1xp6xp;
import 'package:needloop_server/src/generated/help_request_urgency.dart'
    as _i0bcl5n5;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
import '../auth/email_idp_endpoint.dart' as _iuc1hd5t;
import '../auth/jwt_refresh_endpoint.dart' as _inwq3ztq;
import '../endpoints/borrow_endpoint.dart' as _ir54xpcz;
import '../endpoints/help_request_endpoint.dart' as _iemba7uc;
import '../endpoints/room_endpoint.dart' as _io7erjyw;
import '../greetings/greeting_endpoint.dart' as _il624ik7;

class Endpoints extends _is.EndpointDispatch {
  @override
  void initializeEndpoints(_is.Server server) {
    initializeOwnEndpoints(server);
    modules['serverpod_auth_idp'] = _iais.Endpoints()
      ..initializeOwnEndpoints(server);
    modules['serverpod_auth_core'] = _iacs.Endpoints()
      ..initializeOwnEndpoints(server);
  }

  @override
  void initializeOwnEndpoints(_is.Server server) {
    var endpoints = <String, _is.Endpoint>{
      'emailIdp': _iuc1hd5t.EmailIdpEndpoint()
        ..initialize(
          server,
          'emailIdp',
          null,
        ),
      'jwtRefresh': _inwq3ztq.JwtRefreshEndpoint()
        ..initialize(
          server,
          'jwtRefresh',
          null,
        ),
      'borrow': _ir54xpcz.BorrowEndpoint()
        ..initialize(
          server,
          'borrow',
          null,
        ),
      'helpRequest': _iemba7uc.HelpRequestEndpoint()
        ..initialize(
          server,
          'helpRequest',
          null,
        ),
      'room': _io7erjyw.RoomEndpoint()
        ..initialize(
          server,
          'room',
          null,
        ),
      'greeting': _il624ik7.GreetingEndpoint()
        ..initialize(
          server,
          'greeting',
          null,
        ),
    };
    connectors['emailIdp'] = _is.EndpointConnector(
      name: 'emailIdp',
      endpoint: endpoints['emailIdp']!,
      methodConnectors: {
        'startOtpLogin': _is.MethodConnector(
          name: 'startOtpLogin',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .startOtpLogin(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyOtpLoginCode': _is.MethodConnector(
          name: 'verifyOtpLoginCode',
          params: {
            'otpLoginRequestId': _is.ParameterDescription(
              name: 'otpLoginRequestId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _is.ParameterDescription(
              name: 'verificationCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .verifyOtpLoginCode(
                    session,
                    otpLoginRequestId: params['otpLoginRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishOtpLogin': _is.MethodConnector(
          name: 'finishOtpLogin',
          params: {
            'otpLoginToken': _is.ParameterDescription(
              name: 'otpLoginToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishOtpLogin(
                    session,
                    otpLoginToken: params['otpLoginToken'],
                  ),
        ),
        'finishOtpRegistration': _is.MethodConnector(
          name: 'finishOtpRegistration',
          params: {
            'otpLoginToken': _is.ParameterDescription(
              name: 'otpLoginToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(
              name: 'password',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishOtpRegistration(
                    session,
                    otpLoginToken: params['otpLoginToken'],
                    password: params['password'],
                  ),
        ),
        'login': _is.MethodConnector(
          name: 'login',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(
              name: 'password',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint).login(
                    session,
                    email: params['email'],
                    password: params['password'],
                  ),
        ),
        'startRegistration': _is.MethodConnector(
          name: 'startRegistration',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .startRegistration(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyRegistrationCode': _is.MethodConnector(
          name: 'verifyRegistrationCode',
          params: {
            'accountRequestId': _is.ParameterDescription(
              name: 'accountRequestId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _is.ParameterDescription(
              name: 'verificationCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .verifyRegistrationCode(
                    session,
                    accountRequestId: params['accountRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishRegistration': _is.MethodConnector(
          name: 'finishRegistration',
          params: {
            'registrationToken': _is.ParameterDescription(
              name: 'registrationToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(
              name: 'password',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishRegistration(
                    session,
                    registrationToken: params['registrationToken'],
                    password: params['password'],
                  ),
        ),
        'startPasswordReset': _is.MethodConnector(
          name: 'startPasswordReset',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .startPasswordReset(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyPasswordResetCode': _is.MethodConnector(
          name: 'verifyPasswordResetCode',
          params: {
            'passwordResetRequestId': _is.ParameterDescription(
              name: 'passwordResetRequestId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _is.ParameterDescription(
              name: 'verificationCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .verifyPasswordResetCode(
                    session,
                    passwordResetRequestId: params['passwordResetRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishPasswordReset': _is.MethodConnector(
          name: 'finishPasswordReset',
          params: {
            'finishPasswordResetToken': _is.ParameterDescription(
              name: 'finishPasswordResetToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'newPassword': _is.ParameterDescription(
              name: 'newPassword',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishPasswordReset(
                    session,
                    finishPasswordResetToken:
                        params['finishPasswordResetToken'],
                    newPassword: params['newPassword'],
                  ),
        ),
        'hasAccount': _is.MethodConnector(
          name: 'hasAccount',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .hasAccount(session),
        ),
      },
    );
    connectors['jwtRefresh'] = _is.EndpointConnector(
      name: 'jwtRefresh',
      endpoint: endpoints['jwtRefresh']!,
      methodConnectors: {
        'refreshAccessToken': _is.MethodConnector(
          name: 'refreshAccessToken',
          params: {
            'refreshToken': _is.ParameterDescription(
              name: 'refreshToken',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['jwtRefresh'] as _inwq3ztq.JwtRefreshEndpoint)
                      .refreshAccessToken(
                        session,
                        refreshToken: params['refreshToken'],
                      ),
        ),
      },
    );
    connectors['borrow'] = _is.EndpointConnector(
      name: 'borrow',
      endpoint: endpoints['borrow']!,
      methodConnectors: {
        'recordBorrow': _is.MethodConnector(
          name: 'recordBorrow',
          params: {
            'itemName': _is.ParameterDescription(
              name: 'itemName',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'borrowerName': _is.ParameterDescription(
              name: 'borrowerName',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'borrowerEmail': _is.ParameterDescription(
              name: 'borrowerEmail',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'costRupees': _is.ParameterDescription(
              name: 'costRupees',
              type: _is.getType<double>(),
              nullable: false,
            ),
            'notes': _is.ParameterDescription(
              name: 'notes',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'roomId': _is.ParameterDescription(
              name: 'roomId',
              type: _is.getType<int?>(),
              nullable: true,
            ),
            'returnWindowDays': _is.ParameterDescription(
              name: 'returnWindowDays',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'returnWindowHours': _is.ParameterDescription(
              name: 'returnWindowHours',
              type: _is.getType<int?>(),
              nullable: true,
            ),
            'isReturnable': _is.ParameterDescription(
              name: 'isReturnable',
              type: _is.getType<bool?>(),
              nullable: true,
            ),
            'nonReturnableConfirmed': _is.ParameterDescription(
              name: 'nonReturnableConfirmed',
              type: _is.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['borrow'] as _ir54xpcz.BorrowEndpoint)
                  .recordBorrow(
                    session,
                    itemName: params['itemName'],
                    borrowerName: params['borrowerName'],
                    borrowerEmail: params['borrowerEmail'],
                    costRupees: params['costRupees'],
                    notes: params['notes'],
                    roomId: params['roomId'],
                    returnWindowDays: params['returnWindowDays'],
                    returnWindowHours: params['returnWindowHours'],
                    isReturnable: params['isReturnable'],
                    nonReturnableConfirmed: params['nonReturnableConfirmed'],
                  ),
        ),
        'markReturned': _is.MethodConnector(
          name: 'markReturned',
          params: {
            'borrowItemId': _is.ParameterDescription(
              name: 'borrowItemId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['borrow'] as _ir54xpcz.BorrowEndpoint)
                  .markReturned(
                    session,
                    borrowItemId: params['borrowItemId'],
                  ),
        ),
        'requestReturn': _is.MethodConnector(
          name: 'requestReturn',
          params: {
            'borrowItemId': _is.ParameterDescription(
              name: 'borrowItemId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['borrow'] as _ir54xpcz.BorrowEndpoint)
                  .requestReturn(
                    session,
                    borrowItemId: params['borrowItemId'],
                  ),
        ),
        'chargeUnreturnedItem': _is.MethodConnector(
          name: 'chargeUnreturnedItem',
          params: {
            'borrowItemId': _is.ParameterDescription(
              name: 'borrowItemId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'reason': _is.ParameterDescription(
              name: 'reason',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['borrow'] as _ir54xpcz.BorrowEndpoint)
                  .chargeUnreturnedItem(
                    session,
                    borrowItemId: params['borrowItemId'],
                    reason: params['reason'],
                  ),
        ),
        'markChargeSettled': _is.MethodConnector(
          name: 'markChargeSettled',
          params: {
            'borrowItemId': _is.ParameterDescription(
              name: 'borrowItemId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['borrow'] as _ir54xpcz.BorrowEndpoint)
                  .markChargeSettled(
                    session,
                    borrowItemId: params['borrowItemId'],
                  ),
        ),
        'processOverdueCharges': _is.MethodConnector(
          name: 'processOverdueCharges',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['borrow'] as _ir54xpcz.BorrowEndpoint)
                  .processOverdueCharges(session),
        ),
        'listMyActivity': _is.MethodConnector(
          name: 'listMyActivity',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['borrow'] as _ir54xpcz.BorrowEndpoint)
                  .listMyActivity(session),
        ),
        'getAccountSummary': _is.MethodConnector(
          name: 'getAccountSummary',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['borrow'] as _ir54xpcz.BorrowEndpoint)
                  .getAccountSummary(session),
        ),
        'deleteRecord': _is.MethodConnector(
          name: 'deleteRecord',
          params: {
            'borrowItemId': _is.ParameterDescription(
              name: 'borrowItemId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['borrow'] as _ir54xpcz.BorrowEndpoint)
                  .deleteRecord(
                    session,
                    borrowItemId: params['borrowItemId'],
                  ),
        ),
      },
    );
    connectors['helpRequest'] = _is.EndpointConnector(
      name: 'helpRequest',
      endpoint: endpoints['helpRequest']!,
      methodConnectors: {
        'createRequest': _is.MethodConnector(
          name: 'createRequest',
          params: {
            'roomId': _is.ParameterDescription(
              name: 'roomId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'sessionToken': _is.ParameterDescription(
              name: 'sessionToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'title': _is.ParameterDescription(
              name: 'title',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'locationHint': _is.ParameterDescription(
              name: 'locationHint',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'category': _is.ParameterDescription(
              name: 'category',
              type: _is.getType<_ip1xp6xp.HelpRequestCategory>(),
              nullable: false,
            ),
            'urgency': _is.ParameterDescription(
              name: 'urgency',
              type: _is.getType<_i0bcl5n5.HelpRequestUrgency>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['helpRequest'] as _iemba7uc.HelpRequestEndpoint)
                      .createRequest(
                        session,
                        roomId: params['roomId'],
                        sessionToken: params['sessionToken'],
                        title: params['title'],
                        locationHint: params['locationHint'],
                        category: params['category'],
                        urgency: params['urgency'],
                      ),
        ),
        'claimRequest': _is.MethodConnector(
          name: 'claimRequest',
          params: {
            'requestId': _is.ParameterDescription(
              name: 'requestId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'sessionToken': _is.ParameterDescription(
              name: 'sessionToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['helpRequest'] as _iemba7uc.HelpRequestEndpoint)
                      .claimRequest(
                        session,
                        requestId: params['requestId'],
                        sessionToken: params['sessionToken'],
                      ),
        ),
        'resolveRequest': _is.MethodConnector(
          name: 'resolveRequest',
          params: {
            'requestId': _is.ParameterDescription(
              name: 'requestId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'sessionToken': _is.ParameterDescription(
              name: 'sessionToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['helpRequest'] as _iemba7uc.HelpRequestEndpoint)
                      .resolveRequest(
                        session,
                        requestId: params['requestId'],
                        sessionToken: params['sessionToken'],
                      ),
        ),
        'listRequests': _is.MethodConnector(
          name: 'listRequests',
          params: {
            'roomId': _is.ParameterDescription(
              name: 'roomId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'sessionToken': _is.ParameterDescription(
              name: 'sessionToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['helpRequest'] as _iemba7uc.HelpRequestEndpoint)
                      .listRequests(
                        session,
                        roomId: params['roomId'],
                        sessionToken: params['sessionToken'],
                      ),
        ),
        'watchRequests': _is.MethodStreamConnector(
          name: 'watchRequests',
          params: {
            'roomId': _is.ParameterDescription(
              name: 'roomId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'sessionToken': _is.ParameterDescription(
              name: 'sessionToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          streamParams: {},
          returnType: _is.MethodStreamReturnType.streamType,
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
                Map<String, Stream> streamParams,
              ) => (endpoints['helpRequest'] as _iemba7uc.HelpRequestEndpoint)
                  .watchRequests(
                    session,
                    roomId: params['roomId'],
                    sessionToken: params['sessionToken'],
                  ),
        ),
      },
    );
    connectors['room'] = _is.EndpointConnector(
      name: 'room',
      endpoint: endpoints['room']!,
      methodConnectors: {
        'createRoom': _is.MethodConnector(
          name: 'createRoom',
          params: {
            'title': _is.ParameterDescription(
              name: 'title',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'nickname': _is.ParameterDescription(
              name: 'nickname',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['room'] as _io7erjyw.RoomEndpoint).createRoom(
                    session,
                    title: params['title'],
                    nickname: params['nickname'],
                  ),
        ),
        'joinRoom': _is.MethodConnector(
          name: 'joinRoom',
          params: {
            'code': _is.ParameterDescription(
              name: 'code',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'nickname': _is.ParameterDescription(
              name: 'nickname',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['room'] as _io7erjyw.RoomEndpoint).joinRoom(
                session,
                code: params['code'],
                nickname: params['nickname'],
              ),
        ),
        'startRoom': _is.MethodConnector(
          name: 'startRoom',
          params: {
            'roomId': _is.ParameterDescription(
              name: 'roomId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'sessionToken': _is.ParameterDescription(
              name: 'sessionToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['room'] as _io7erjyw.RoomEndpoint).startRoom(
                    session,
                    roomId: params['roomId'],
                    sessionToken: params['sessionToken'],
                  ),
        ),
        'endRoom': _is.MethodConnector(
          name: 'endRoom',
          params: {
            'roomId': _is.ParameterDescription(
              name: 'roomId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'sessionToken': _is.ParameterDescription(
              name: 'sessionToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['room'] as _io7erjyw.RoomEndpoint).endRoom(
                session,
                roomId: params['roomId'],
                sessionToken: params['sessionToken'],
              ),
        ),
        'deleteEndedRoom': _is.MethodConnector(
          name: 'deleteEndedRoom',
          params: {
            'roomId': _is.ParameterDescription(
              name: 'roomId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'sessionToken': _is.ParameterDescription(
              name: 'sessionToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['room'] as _io7erjyw.RoomEndpoint).deleteEndedRoom(
                    session,
                    roomId: params['roomId'],
                    sessionToken: params['sessionToken'],
                  ),
        ),
        'watchRoom': _is.MethodStreamConnector(
          name: 'watchRoom',
          params: {
            'roomId': _is.ParameterDescription(
              name: 'roomId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'sessionToken': _is.ParameterDescription(
              name: 'sessionToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          streamParams: {},
          returnType: _is.MethodStreamReturnType.streamType,
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
                Map<String, Stream> streamParams,
              ) => (endpoints['room'] as _io7erjyw.RoomEndpoint).watchRoom(
                session,
                roomId: params['roomId'],
                sessionToken: params['sessionToken'],
              ),
        ),
      },
    );
    connectors['greeting'] = _is.EndpointConnector(
      name: 'greeting',
      endpoint: endpoints['greeting']!,
      methodConnectors: {
        'hello': _is.MethodConnector(
          name: 'hello',
          params: {
            'name': _is.ParameterDescription(
              name: 'name',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['greeting'] as _il624ik7.GreetingEndpoint).hello(
                    session,
                    params['name'],
                  ),
        ),
      },
    );
  }
}
