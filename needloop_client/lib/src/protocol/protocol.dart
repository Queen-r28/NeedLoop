/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:needloop_client/src/protocol/borrow_item.dart' as _ifix4yil;
import 'package:needloop_client/src/protocol/help_request.dart' as _imj2tfpz;
import 'package:needloop_client/src/protocol/user_account_charge.dart'
    as _iujb5aa3;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'account_summary.dart' as _ijqg2bdm;
import 'borrow_item.dart' as _is0ktlrt;
import 'borrow_status.dart' as _i02oesee;
import 'greetings/greeting.dart' as _izw8z7ou;
import 'help_request.dart' as _izljmke6;
import 'help_request_category.dart' as _iznyzasn;
import 'help_request_status.dart' as _i5wnq83m;
import 'help_request_urgency.dart' as _iha74dap;
import 'join_result.dart' as _irdkvnmr;
import 'needloop_exception.dart' as _ip1kv796;
import 'participant.dart' as _ih83ei55;
import 'room.dart' as _ieflxecy;
import 'room_event.dart' as _iruib8ha;
import 'room_event_type.dart' as _ixznicrg;
import 'room_snapshot.dart' as _idho5v64;
import 'room_status.dart' as _ilj1at52;
import 'room_summary.dart' as _ia6v0hy3;
import 'user_account_charge.dart' as _itc05gxg;
export 'account_summary.dart';
export 'borrow_item.dart';
export 'borrow_status.dart';
export 'greetings/greeting.dart';
export 'help_request.dart';
export 'help_request_category.dart';
export 'help_request_status.dart';
export 'help_request_urgency.dart';
export 'join_result.dart';
export 'needloop_exception.dart';
export 'participant.dart';
export 'room.dart';
export 'room_event.dart';
export 'room_event_type.dart';
export 'room_snapshot.dart';
export 'room_status.dart';
export 'room_summary.dart';
export 'user_account_charge.dart';
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_ijqg2bdm.AccountSummary>,
          _isc.getType<_is0ktlrt.BorrowItem>,
          _isc.getType<_i02oesee.BorrowStatus>,
          _isc.getType<_izw8z7ou.Greeting>,
          _isc.getType<_izljmke6.HelpRequest>,
          _isc.getType<_iznyzasn.HelpRequestCategory>,
          _isc.getType<_i5wnq83m.HelpRequestStatus>,
          _isc.getType<_iha74dap.HelpRequestUrgency>,
          _isc.getType<_irdkvnmr.JoinResult>,
          _isc.getType<_ip1kv796.NeedloopException>,
          _isc.getType<_ih83ei55.Participant>,
          _isc.getType<_ieflxecy.Room>,
          _isc.getType<_iruib8ha.RoomEvent>,
          _isc.getType<_ixznicrg.RoomEventType>,
          _isc.getType<_idho5v64.RoomSnapshot>,
          _isc.getType<_ilj1at52.RoomStatus>,
          _isc.getType<_ia6v0hy3.RoomSummary>,
          _isc.getType<_itc05gxg.UserAccountCharge>,
          _isc.getType<_ijqg2bdm.AccountSummary?>,
          _isc.getType<_is0ktlrt.BorrowItem?>,
          _isc.getType<_i02oesee.BorrowStatus?>,
          _isc.getType<_izw8z7ou.Greeting?>,
          _isc.getType<_izljmke6.HelpRequest?>,
          _isc.getType<_iznyzasn.HelpRequestCategory?>,
          _isc.getType<_i5wnq83m.HelpRequestStatus?>,
          _isc.getType<_iha74dap.HelpRequestUrgency?>,
          _isc.getType<_irdkvnmr.JoinResult?>,
          _isc.getType<_ip1kv796.NeedloopException?>,
          _isc.getType<_ih83ei55.Participant?>,
          _isc.getType<_ieflxecy.Room?>,
          _isc.getType<_iruib8ha.RoomEvent?>,
          _isc.getType<_ixznicrg.RoomEventType?>,
          _isc.getType<_idho5v64.RoomSnapshot?>,
          _isc.getType<_ilj1at52.RoomStatus?>,
          _isc.getType<_ia6v0hy3.RoomSummary?>,
          _isc.getType<_itc05gxg.UserAccountCharge?>,
          _isc.getType<List<_itc05gxg.UserAccountCharge>>,
          _isc.getType<List<_ih83ei55.Participant>>,
          _isc.getType<List<_izljmke6.HelpRequest>>,
          _isc.getType<List<_iujb5aa3.UserAccountCharge>>,
          _isc.getType<List<_ifix4yil.BorrowItem>>,
          _isc.getType<List<_imj2tfpz.HelpRequest>>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
        ],
        classNames: const [
          'AccountSummary',
          'BorrowItem',
          'BorrowStatus',
          'Greeting',
          'HelpRequest',
          'HelpRequestCategory',
          'HelpRequestStatus',
          'HelpRequestUrgency',
          'JoinResult',
          'NeedloopException',
          'Participant',
          'Room',
          'RoomEvent',
          'RoomEventType',
          'RoomSnapshot',
          'RoomStatus',
          'RoomSummary',
          'UserAccountCharge',
        ],
      );

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _ijqg2bdm.AccountSummary) {
      return _ijqg2bdm.AccountSummary.fromJson(data) as T;
    }
    if (t == _is0ktlrt.BorrowItem) {
      return _is0ktlrt.BorrowItem.fromJson(data) as T;
    }
    if (t == _i02oesee.BorrowStatus) {
      return _i02oesee.BorrowStatus.fromJson(data) as T;
    }
    if (t == _izw8z7ou.Greeting) {
      return _izw8z7ou.Greeting.fromJson(data) as T;
    }
    if (t == _izljmke6.HelpRequest) {
      return _izljmke6.HelpRequest.fromJson(data) as T;
    }
    if (t == _iznyzasn.HelpRequestCategory) {
      return _iznyzasn.HelpRequestCategory.fromJson(data) as T;
    }
    if (t == _i5wnq83m.HelpRequestStatus) {
      return _i5wnq83m.HelpRequestStatus.fromJson(data) as T;
    }
    if (t == _iha74dap.HelpRequestUrgency) {
      return _iha74dap.HelpRequestUrgency.fromJson(data) as T;
    }
    if (t == _irdkvnmr.JoinResult) {
      return _irdkvnmr.JoinResult.fromJson(data) as T;
    }
    if (t == _ip1kv796.NeedloopException) {
      return _ip1kv796.NeedloopException.fromJson(data) as T;
    }
    if (t == _ih83ei55.Participant) {
      return _ih83ei55.Participant.fromJson(data) as T;
    }
    if (t == _ieflxecy.Room) {
      return _ieflxecy.Room.fromJson(data) as T;
    }
    if (t == _iruib8ha.RoomEvent) {
      return _iruib8ha.RoomEvent.fromJson(data) as T;
    }
    if (t == _ixznicrg.RoomEventType) {
      return _ixznicrg.RoomEventType.fromJson(data) as T;
    }
    if (t == _idho5v64.RoomSnapshot) {
      return _idho5v64.RoomSnapshot.fromJson(data) as T;
    }
    if (t == _ilj1at52.RoomStatus) {
      return _ilj1at52.RoomStatus.fromJson(data) as T;
    }
    if (t == _ia6v0hy3.RoomSummary) {
      return _ia6v0hy3.RoomSummary.fromJson(data) as T;
    }
    if (t == _itc05gxg.UserAccountCharge) {
      return _itc05gxg.UserAccountCharge.fromJson(data) as T;
    }
    if (t == _isc.getType<_ijqg2bdm.AccountSummary?>()) {
      return (data != null ? _ijqg2bdm.AccountSummary.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_is0ktlrt.BorrowItem?>()) {
      return (data != null ? _is0ktlrt.BorrowItem.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i02oesee.BorrowStatus?>()) {
      return (data != null ? _i02oesee.BorrowStatus.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_izljmke6.HelpRequest?>()) {
      return (data != null ? _izljmke6.HelpRequest.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iznyzasn.HelpRequestCategory?>()) {
      return (data != null
              ? _iznyzasn.HelpRequestCategory.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i5wnq83m.HelpRequestStatus?>()) {
      return (data != null ? _i5wnq83m.HelpRequestStatus.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iha74dap.HelpRequestUrgency?>()) {
      return (data != null ? _iha74dap.HelpRequestUrgency.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_irdkvnmr.JoinResult?>()) {
      return (data != null ? _irdkvnmr.JoinResult.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ip1kv796.NeedloopException?>()) {
      return (data != null ? _ip1kv796.NeedloopException.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ih83ei55.Participant?>()) {
      return (data != null ? _ih83ei55.Participant.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ieflxecy.Room?>()) {
      return (data != null ? _ieflxecy.Room.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iruib8ha.RoomEvent?>()) {
      return (data != null ? _iruib8ha.RoomEvent.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ixznicrg.RoomEventType?>()) {
      return (data != null ? _ixznicrg.RoomEventType.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_idho5v64.RoomSnapshot?>()) {
      return (data != null ? _idho5v64.RoomSnapshot.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ilj1at52.RoomStatus?>()) {
      return (data != null ? _ilj1at52.RoomStatus.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ia6v0hy3.RoomSummary?>()) {
      return (data != null ? _ia6v0hy3.RoomSummary.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_itc05gxg.UserAccountCharge?>()) {
      return (data != null ? _itc05gxg.UserAccountCharge.fromJson(data) : null)
          as T;
    }
    if (t == List<_itc05gxg.UserAccountCharge>) {
      return (data as List)
              .map((e) => deserialize<_itc05gxg.UserAccountCharge>(e))
              .toList()
          as T;
    }
    if (t == List<_ih83ei55.Participant>) {
      return (data as List)
              .map((e) => deserialize<_ih83ei55.Participant>(e))
              .toList()
          as T;
    }
    if (t == List<_izljmke6.HelpRequest>) {
      return (data as List)
              .map((e) => deserialize<_izljmke6.HelpRequest>(e))
              .toList()
          as T;
    }
    if (t == List<_iujb5aa3.UserAccountCharge>) {
      return (data as List)
              .map((e) => deserialize<_iujb5aa3.UserAccountCharge>(e))
              .toList()
          as T;
    }
    if (t == List<_ifix4yil.BorrowItem>) {
      return (data as List)
              .map((e) => deserialize<_ifix4yil.BorrowItem>(e))
              .toList()
          as T;
    }
    if (t == List<_imj2tfpz.HelpRequest>) {
      return (data as List)
              .map((e) => deserialize<_imj2tfpz.HelpRequest>(e))
              .toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _isc.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _ijqg2bdm.AccountSummary => 'AccountSummary',
      _is0ktlrt.BorrowItem => 'BorrowItem',
      _i02oesee.BorrowStatus => 'BorrowStatus',
      _izw8z7ou.Greeting => 'Greeting',
      _izljmke6.HelpRequest => 'HelpRequest',
      _iznyzasn.HelpRequestCategory => 'HelpRequestCategory',
      _i5wnq83m.HelpRequestStatus => 'HelpRequestStatus',
      _iha74dap.HelpRequestUrgency => 'HelpRequestUrgency',
      _irdkvnmr.JoinResult => 'JoinResult',
      _ip1kv796.NeedloopException => 'NeedloopException',
      _ih83ei55.Participant => 'Participant',
      _ieflxecy.Room => 'Room',
      _iruib8ha.RoomEvent => 'RoomEvent',
      _ixznicrg.RoomEventType => 'RoomEventType',
      _idho5v64.RoomSnapshot => 'RoomSnapshot',
      _ilj1at52.RoomStatus => 'RoomStatus',
      _ia6v0hy3.RoomSummary => 'RoomSummary',
      _itc05gxg.UserAccountCharge => 'UserAccountCharge',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('needloop.', '');
    }

    switch (data) {
      case _ijqg2bdm.AccountSummary():
        return 'AccountSummary';
      case _is0ktlrt.BorrowItem():
        return 'BorrowItem';
      case _i02oesee.BorrowStatus():
        return 'BorrowStatus';
      case _izw8z7ou.Greeting():
        return 'Greeting';
      case _izljmke6.HelpRequest():
        return 'HelpRequest';
      case _iznyzasn.HelpRequestCategory():
        return 'HelpRequestCategory';
      case _i5wnq83m.HelpRequestStatus():
        return 'HelpRequestStatus';
      case _iha74dap.HelpRequestUrgency():
        return 'HelpRequestUrgency';
      case _irdkvnmr.JoinResult():
        return 'JoinResult';
      case _ip1kv796.NeedloopException():
        return 'NeedloopException';
      case _ih83ei55.Participant():
        return 'Participant';
      case _ieflxecy.Room():
        return 'Room';
      case _iruib8ha.RoomEvent():
        return 'RoomEvent';
      case _ixznicrg.RoomEventType():
        return 'RoomEventType';
      case _idho5v64.RoomSnapshot():
        return 'RoomSnapshot';
      case _ilj1at52.RoomStatus():
        return 'RoomStatus';
      case _ia6v0hy3.RoomSummary():
        return 'RoomSummary';
      case _itc05gxg.UserAccountCharge():
        return 'UserAccountCharge';
    }
    className = _iaic.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacc.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'AccountSummary') {
      return deserialize<_ijqg2bdm.AccountSummary>(data['data']);
    }
    if (dataClassName == 'BorrowItem') {
      return deserialize<_is0ktlrt.BorrowItem>(data['data']);
    }
    if (dataClassName == 'BorrowStatus') {
      return deserialize<_i02oesee.BorrowStatus>(data['data']);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_izw8z7ou.Greeting>(data['data']);
    }
    if (dataClassName == 'HelpRequest') {
      return deserialize<_izljmke6.HelpRequest>(data['data']);
    }
    if (dataClassName == 'HelpRequestCategory') {
      return deserialize<_iznyzasn.HelpRequestCategory>(data['data']);
    }
    if (dataClassName == 'HelpRequestStatus') {
      return deserialize<_i5wnq83m.HelpRequestStatus>(data['data']);
    }
    if (dataClassName == 'HelpRequestUrgency') {
      return deserialize<_iha74dap.HelpRequestUrgency>(data['data']);
    }
    if (dataClassName == 'JoinResult') {
      return deserialize<_irdkvnmr.JoinResult>(data['data']);
    }
    if (dataClassName == 'NeedloopException') {
      return deserialize<_ip1kv796.NeedloopException>(data['data']);
    }
    if (dataClassName == 'Participant') {
      return deserialize<_ih83ei55.Participant>(data['data']);
    }
    if (dataClassName == 'Room') {
      return deserialize<_ieflxecy.Room>(data['data']);
    }
    if (dataClassName == 'RoomEvent') {
      return deserialize<_iruib8ha.RoomEvent>(data['data']);
    }
    if (dataClassName == 'RoomEventType') {
      return deserialize<_ixznicrg.RoomEventType>(data['data']);
    }
    if (dataClassName == 'RoomSnapshot') {
      return deserialize<_idho5v64.RoomSnapshot>(data['data']);
    }
    if (dataClassName == 'RoomStatus') {
      return deserialize<_ilj1at52.RoomStatus>(data['data']);
    }
    if (dataClassName == 'RoomSummary') {
      return deserialize<_ia6v0hy3.RoomSummary>(data['data']);
    }
    if (dataClassName == 'UserAccountCharge') {
      return deserialize<_itc05gxg.UserAccountCharge>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iaic.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacc.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iaic.Protocol().registerHostProtocol('needloop', this);
    _iacc.Protocol().registerHostProtocol('needloop', this);
  }

  @override
  String getModuleName() => 'needloop';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iaic.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacc.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
