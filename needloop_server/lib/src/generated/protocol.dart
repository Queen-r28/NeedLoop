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
import 'package:needloop_server/src/generated/borrow_item.dart' as _icd69t2l;
import 'package:needloop_server/src/generated/help_request.dart' as _id3xrpy7;
import 'package:needloop_server/src/generated/user_account_charge.dart'
    as _i7e9wd3w;
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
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

class Protocol extends _is.DatabaseSerializationManager
    implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _is.ProtocolDeserialization get deserializationMetadata =>
      _is.ProtocolDeserialization.cached(
        this,
        types: const [
          _is.getType<_ijqg2bdm.AccountSummary>,
          _is.getType<_is0ktlrt.BorrowItem>,
          _is.getType<_i02oesee.BorrowStatus>,
          _is.getType<_izw8z7ou.Greeting>,
          _is.getType<_izljmke6.HelpRequest>,
          _is.getType<_iznyzasn.HelpRequestCategory>,
          _is.getType<_i5wnq83m.HelpRequestStatus>,
          _is.getType<_iha74dap.HelpRequestUrgency>,
          _is.getType<_irdkvnmr.JoinResult>,
          _is.getType<_ip1kv796.NeedloopException>,
          _is.getType<_ih83ei55.Participant>,
          _is.getType<_ieflxecy.Room>,
          _is.getType<_iruib8ha.RoomEvent>,
          _is.getType<_ixznicrg.RoomEventType>,
          _is.getType<_idho5v64.RoomSnapshot>,
          _is.getType<_ilj1at52.RoomStatus>,
          _is.getType<_ia6v0hy3.RoomSummary>,
          _is.getType<_itc05gxg.UserAccountCharge>,
          _is.getType<_ijqg2bdm.AccountSummary?>,
          _is.getType<_is0ktlrt.BorrowItem?>,
          _is.getType<_i02oesee.BorrowStatus?>,
          _is.getType<_izw8z7ou.Greeting?>,
          _is.getType<_izljmke6.HelpRequest?>,
          _is.getType<_iznyzasn.HelpRequestCategory?>,
          _is.getType<_i5wnq83m.HelpRequestStatus?>,
          _is.getType<_iha74dap.HelpRequestUrgency?>,
          _is.getType<_irdkvnmr.JoinResult?>,
          _is.getType<_ip1kv796.NeedloopException?>,
          _is.getType<_ih83ei55.Participant?>,
          _is.getType<_ieflxecy.Room?>,
          _is.getType<_iruib8ha.RoomEvent?>,
          _is.getType<_ixznicrg.RoomEventType?>,
          _is.getType<_idho5v64.RoomSnapshot?>,
          _is.getType<_ilj1at52.RoomStatus?>,
          _is.getType<_ia6v0hy3.RoomSummary?>,
          _is.getType<_itc05gxg.UserAccountCharge?>,
          _is.getType<List<_itc05gxg.UserAccountCharge>>,
          _is.getType<List<_ih83ei55.Participant>>,
          _is.getType<List<_izljmke6.HelpRequest>>,
          _is.getType<List<_i7e9wd3w.UserAccountCharge>>,
          _is.getType<List<_icd69t2l.BorrowItem>>,
          _is.getType<List<_id3xrpy7.HelpRequest>>,
        ],
        modules: const [
          _iais.Protocol.new,
          _iacs.Protocol.new,
          _isp.Protocol.new,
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

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._iais.Protocol().getOwnTableDefinitions(),
    ..._iacs.Protocol().getOwnTableDefinitions(),
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'borrow_item',
      dartName: 'BorrowItem',
      schema: 'public',
      module: 'needloop',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'ownerUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'ownerName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'borrowerName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'borrowerUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'borrowerEmail',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'itemName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'costRupees',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'isReturnable',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
        _isp.ColumnDefinition(
          name: 'nonReturnableConfirmedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'requiresReturn',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:BorrowStatus',
          columnDefault: '\'borrowed\'',
        ),
        _isp.ColumnDefinition(
          name: 'notes',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'roomId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'borrowedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'dueAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'returnRequestedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'returnedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'chargedAmountRupees',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _isp.ColumnDefinition(
          name: 'chargedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'settledAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'borrow_item_fk_0',
          columns: ['roomId'],
          referenceTable: 'room',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.setNull,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'borrow_item_owner_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'ownerUserId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'borrowedAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'borrow_item_borrower_user_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'borrowerUserId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'borrow_item_borrower_email_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'borrowerEmail',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'borrow_item_room_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'roomId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'borrow_item_due_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'status',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'dueAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'help_request',
      dartName: 'HelpRequest',
      schema: 'public',
      module: 'needloop',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'roomId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'authorId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'authorName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'title',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'locationHint',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'category',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:HelpRequestCategory',
          columnDefault: '\'other\'',
        ),
        _isp.ColumnDefinition(
          name: 'urgency',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:HelpRequestUrgency',
          columnDefault: '\'normal\'',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:HelpRequestStatus',
          columnDefault: '\'open\'',
        ),
        _isp.ColumnDefinition(
          name: 'claimedByParticipantId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'claimedByNickname',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'claimedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'resolvedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'help_request_fk_0',
          columns: ['roomId'],
          referenceTable: 'room',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'help_request_fk_1',
          columns: ['authorId'],
          referenceTable: 'participant',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'help_request_fk_2',
          columns: ['claimedByParticipantId'],
          referenceTable: 'participant',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.setNull,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'help_request_room_created_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'roomId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'createdAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'participant',
      dartName: 'Participant',
      schema: 'public',
      module: 'needloop',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'roomId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'nickname',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'token',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'isHost',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'joinedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'participant_fk_0',
          columns: ['roomId'],
          referenceTable: 'room',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'participant_room_id_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'roomId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'room',
      dartName: 'Room',
      schema: 'public',
      module: 'needloop',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'code',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'title',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:RoomStatus',
          columnDefault: '\'waiting\'',
        ),
        _isp.ColumnDefinition(
          name: 'hostToken',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'startedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'endedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'room__code__unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'code',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'user_account_charge',
      dartName: 'UserAccountCharge',
      schema: 'public',
      module: 'needloop',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'borrowItemId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'debtorUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'debtorEmail',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'debtorName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'ownerUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'ownerName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'itemName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'amountRupees',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'reason',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'isSettled',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'settledAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'user_account_charge_fk_0',
          columns: ['borrowItemId'],
          referenceTable: 'borrow_item',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'charge_borrow_item_unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'borrowItemId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'charge_debtor_user_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'debtorUserId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'charge_debtor_email_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'debtorEmail',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'charge_owner_user_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'ownerUserId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
  ];

  static String? getClassNameFromObjectJson(dynamic data) =>
      _is.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _is.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _is.DeserializationClassNameNotFoundException catch (_) {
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
    if (t == _is.getType<_ijqg2bdm.AccountSummary?>()) {
      return (data != null ? _ijqg2bdm.AccountSummary.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_is0ktlrt.BorrowItem?>()) {
      return (data != null ? _is0ktlrt.BorrowItem.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i02oesee.BorrowStatus?>()) {
      return (data != null ? _i02oesee.BorrowStatus.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_izljmke6.HelpRequest?>()) {
      return (data != null ? _izljmke6.HelpRequest.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iznyzasn.HelpRequestCategory?>()) {
      return (data != null
              ? _iznyzasn.HelpRequestCategory.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_i5wnq83m.HelpRequestStatus?>()) {
      return (data != null ? _i5wnq83m.HelpRequestStatus.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iha74dap.HelpRequestUrgency?>()) {
      return (data != null ? _iha74dap.HelpRequestUrgency.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_irdkvnmr.JoinResult?>()) {
      return (data != null ? _irdkvnmr.JoinResult.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ip1kv796.NeedloopException?>()) {
      return (data != null ? _ip1kv796.NeedloopException.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ih83ei55.Participant?>()) {
      return (data != null ? _ih83ei55.Participant.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ieflxecy.Room?>()) {
      return (data != null ? _ieflxecy.Room.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iruib8ha.RoomEvent?>()) {
      return (data != null ? _iruib8ha.RoomEvent.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ixznicrg.RoomEventType?>()) {
      return (data != null ? _ixznicrg.RoomEventType.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_idho5v64.RoomSnapshot?>()) {
      return (data != null ? _idho5v64.RoomSnapshot.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ilj1at52.RoomStatus?>()) {
      return (data != null ? _ilj1at52.RoomStatus.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ia6v0hy3.RoomSummary?>()) {
      return (data != null ? _ia6v0hy3.RoomSummary.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_itc05gxg.UserAccountCharge?>()) {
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
    if (t == List<_i7e9wd3w.UserAccountCharge>) {
      return (data as List)
              .map((e) => deserialize<_i7e9wd3w.UserAccountCharge>(e))
              .toList()
          as T;
    }
    if (t == List<_icd69t2l.BorrowItem>) {
      return (data as List)
              .map((e) => deserialize<_icd69t2l.BorrowItem>(e))
              .toList()
          as T;
    }
    if (t == List<_id3xrpy7.HelpRequest>) {
      return (data as List)
              .map((e) => deserialize<_id3xrpy7.HelpRequest>(e))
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
      } on _is.DeserializationTypeNotFoundException catch (_) {}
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
    className = _iais.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacs.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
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
      return _iais.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacs.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(10),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iais.Protocol().registerHostProtocol('needloop', this);
    _iacs.Protocol().registerHostProtocol('needloop', this);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _iais.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _iacs.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _is0ktlrt.BorrowItem:
        return _is0ktlrt.BorrowItem.t;
      case _izljmke6.HelpRequest:
        return _izljmke6.HelpRequest.t;
      case _ih83ei55.Participant:
        return _ih83ei55.Participant.t;
      case _ieflxecy.Room:
        return _ieflxecy.Room.t;
      case _itc05gxg.UserAccountCharge:
        return _itc05gxg.UserAccountCharge.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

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
      return _iais.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacs.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
