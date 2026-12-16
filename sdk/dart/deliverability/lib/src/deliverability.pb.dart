// This is a generated file - do not edit.
//
// Generated from deliverability.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;
import 'package:protobuf/well_known_types/google/protobuf/struct.pb.dart' as $1;
import 'package:protobuf/well_known_types/google/protobuf/timestamp.pb.dart'
    as $0;

import 'deliverability.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'deliverability.pbenum.dart';

class SendingDomain extends $pb.GeneratedMessage {
  factory SendingDomain({
    $core.String? id,
    $core.String? tenantId,
    $core.String? domain,
    DomainState? state,
    $core.String? spfRecord,
    $core.int? spfLookupCount,
    $core.bool? spfVerified,
    $core.String? dmarcPolicy,
    $core.int? dmarcPct,
    $core.String? dmarcRua,
    $core.bool? dmarcVerified,
    $core.bool? dkimVerified,
    $core.double? healthScore,
    ReputationBand? reputationBand,
    $0.Timestamp? createdAt,
    $0.Timestamp? modifiedAt,
    $1.Struct? extras,
  }) {
    final result = SendingDomain._();
    if (id != null) result.id = id;
    if (tenantId != null) result.tenantId = tenantId;
    if (domain != null) result.domain = domain;
    if (state != null) result.state = state;
    if (spfRecord != null) result.spfRecord = spfRecord;
    if (spfLookupCount != null) result.spfLookupCount = spfLookupCount;
    if (spfVerified != null) result.spfVerified = spfVerified;
    if (dmarcPolicy != null) result.dmarcPolicy = dmarcPolicy;
    if (dmarcPct != null) result.dmarcPct = dmarcPct;
    if (dmarcRua != null) result.dmarcRua = dmarcRua;
    if (dmarcVerified != null) result.dmarcVerified = dmarcVerified;
    if (dkimVerified != null) result.dkimVerified = dkimVerified;
    if (healthScore != null) result.healthScore = healthScore;
    if (reputationBand != null) result.reputationBand = reputationBand;
    if (createdAt != null) result.createdAt = createdAt;
    if (modifiedAt != null) result.modifiedAt = modifiedAt;
    if (extras != null) result.extras = extras;
    return result;
  }

  SendingDomain._();

  factory SendingDomain.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendingDomain()..mergeFromBuffer(data, registry);
  factory SendingDomain.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendingDomain()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SendingDomain',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: SendingDomain.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'tenantId')
    ..aOS(3, _omitFieldNames ? '' : 'domain')
    ..aE<DomainState>(4, _omitFieldNames ? '' : 'state',
        enumValues: DomainState.values)
    ..aOS(10, _omitFieldNames ? '' : 'spfRecord')
    ..aI(11, _omitFieldNames ? '' : 'spfLookupCount')
    ..aOB(12, _omitFieldNames ? '' : 'spfVerified')
    ..aOS(20, _omitFieldNames ? '' : 'dmarcPolicy')
    ..aI(21, _omitFieldNames ? '' : 'dmarcPct')
    ..aOS(22, _omitFieldNames ? '' : 'dmarcRua')
    ..aOB(23, _omitFieldNames ? '' : 'dmarcVerified')
    ..aOB(30, _omitFieldNames ? '' : 'dkimVerified')
    ..aD(40, _omitFieldNames ? '' : 'healthScore',
        fieldType: $pb.PbFieldType.OF)
    ..aE<ReputationBand>(41, _omitFieldNames ? '' : 'reputationBand',
        enumValues: ReputationBand.values)
    ..aOM<$0.Timestamp>(90, _omitFieldNames ? '' : 'createdAt',
        subBuilder: $0.Timestamp.$_createMessage)
    ..aOM<$0.Timestamp>(91, _omitFieldNames ? '' : 'modifiedAt',
        subBuilder: $0.Timestamp.$_createMessage)
    ..aOM<$1.Struct>(100, _omitFieldNames ? '' : 'extras',
        subBuilder: $1.Struct.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendingDomain clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendingDomain copyWith(void Function(SendingDomain) updates) =>
      super.copyWith((message) => updates(message as SendingDomain))
          as SendingDomain;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SendingDomain() / SendingDomain.new instead')
  static SendingDomain create() => SendingDomain._();
  static $pb.GeneratedMessage $_createMessage() => SendingDomain._();
  @$core.override
  SendingDomain createEmptyInstance() => SendingDomain._();
  @$core.pragma('dart2js:noInline')
  static SendingDomain getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SendingDomain>(
          SendingDomain.$_createMessage);
  static SendingDomain? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get tenantId => $_getSZ(1);
  @$pb.TagNumber(2)
  set tenantId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTenantId() => $_has(1);
  @$pb.TagNumber(2)
  void clearTenantId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get domain => $_getSZ(2);
  @$pb.TagNumber(3)
  set domain($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDomain() => $_has(2);
  @$pb.TagNumber(3)
  void clearDomain() => $_clearField(3);

  @$pb.TagNumber(4)
  DomainState get state => $_getN(3);
  @$pb.TagNumber(4)
  set state(DomainState value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasState() => $_has(3);
  @$pb.TagNumber(4)
  void clearState() => $_clearField(4);

  /// SPF
  @$pb.TagNumber(10)
  $core.String get spfRecord => $_getSZ(4);
  @$pb.TagNumber(10)
  set spfRecord($core.String value) => $_setString(4, value);
  @$pb.TagNumber(10)
  $core.bool hasSpfRecord() => $_has(4);
  @$pb.TagNumber(10)
  void clearSpfRecord() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.int get spfLookupCount => $_getIZ(5);
  @$pb.TagNumber(11)
  set spfLookupCount($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(11)
  $core.bool hasSpfLookupCount() => $_has(5);
  @$pb.TagNumber(11)
  void clearSpfLookupCount() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.bool get spfVerified => $_getBF(6);
  @$pb.TagNumber(12)
  set spfVerified($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(12)
  $core.bool hasSpfVerified() => $_has(6);
  @$pb.TagNumber(12)
  void clearSpfVerified() => $_clearField(12);

  /// DMARC
  @$pb.TagNumber(20)
  $core.String get dmarcPolicy => $_getSZ(7);
  @$pb.TagNumber(20)
  set dmarcPolicy($core.String value) => $_setString(7, value);
  @$pb.TagNumber(20)
  $core.bool hasDmarcPolicy() => $_has(7);
  @$pb.TagNumber(20)
  void clearDmarcPolicy() => $_clearField(20);

  @$pb.TagNumber(21)
  $core.int get dmarcPct => $_getIZ(8);
  @$pb.TagNumber(21)
  set dmarcPct($core.int value) => $_setSignedInt32(8, value);
  @$pb.TagNumber(21)
  $core.bool hasDmarcPct() => $_has(8);
  @$pb.TagNumber(21)
  void clearDmarcPct() => $_clearField(21);

  @$pb.TagNumber(22)
  $core.String get dmarcRua => $_getSZ(9);
  @$pb.TagNumber(22)
  set dmarcRua($core.String value) => $_setString(9, value);
  @$pb.TagNumber(22)
  $core.bool hasDmarcRua() => $_has(9);
  @$pb.TagNumber(22)
  void clearDmarcRua() => $_clearField(22);

  @$pb.TagNumber(23)
  $core.bool get dmarcVerified => $_getBF(10);
  @$pb.TagNumber(23)
  set dmarcVerified($core.bool value) => $_setBool(10, value);
  @$pb.TagNumber(23)
  $core.bool hasDmarcVerified() => $_has(10);
  @$pb.TagNumber(23)
  void clearDmarcVerified() => $_clearField(23);

  /// DKIM
  @$pb.TagNumber(30)
  $core.bool get dkimVerified => $_getBF(11);
  @$pb.TagNumber(30)
  set dkimVerified($core.bool value) => $_setBool(11, value);
  @$pb.TagNumber(30)
  $core.bool hasDkimVerified() => $_has(11);
  @$pb.TagNumber(30)
  void clearDkimVerified() => $_clearField(30);

  /// Health
  @$pb.TagNumber(40)
  $core.double get healthScore => $_getN(12);
  @$pb.TagNumber(40)
  set healthScore($core.double value) => $_setFloat(12, value);
  @$pb.TagNumber(40)
  $core.bool hasHealthScore() => $_has(12);
  @$pb.TagNumber(40)
  void clearHealthScore() => $_clearField(40);

  @$pb.TagNumber(41)
  ReputationBand get reputationBand => $_getN(13);
  @$pb.TagNumber(41)
  set reputationBand(ReputationBand value) => $_setField(41, value);
  @$pb.TagNumber(41)
  $core.bool hasReputationBand() => $_has(13);
  @$pb.TagNumber(41)
  void clearReputationBand() => $_clearField(41);

  @$pb.TagNumber(90)
  $0.Timestamp get createdAt => $_getN(14);
  @$pb.TagNumber(90)
  set createdAt($0.Timestamp value) => $_setField(90, value);
  @$pb.TagNumber(90)
  $core.bool hasCreatedAt() => $_has(14);
  @$pb.TagNumber(90)
  void clearCreatedAt() => $_clearField(90);
  @$pb.TagNumber(90)
  $0.Timestamp ensureCreatedAt() => $_ensure(14);

  @$pb.TagNumber(91)
  $0.Timestamp get modifiedAt => $_getN(15);
  @$pb.TagNumber(91)
  set modifiedAt($0.Timestamp value) => $_setField(91, value);
  @$pb.TagNumber(91)
  $core.bool hasModifiedAt() => $_has(15);
  @$pb.TagNumber(91)
  void clearModifiedAt() => $_clearField(91);
  @$pb.TagNumber(91)
  $0.Timestamp ensureModifiedAt() => $_ensure(15);

  @$pb.TagNumber(100)
  $1.Struct get extras => $_getN(16);
  @$pb.TagNumber(100)
  set extras($1.Struct value) => $_setField(100, value);
  @$pb.TagNumber(100)
  $core.bool hasExtras() => $_has(16);
  @$pb.TagNumber(100)
  void clearExtras() => $_clearField(100);
  @$pb.TagNumber(100)
  $1.Struct ensureExtras() => $_ensure(16);
}

class DKIMKey extends $pb.GeneratedMessage {
  factory DKIMKey({
    $core.String? id,
    $core.String? domainId,
    $core.String? selector,
    $core.String? algorithm,
    DKIMKeyState? state,
    $core.String? publicKey,
    $0.Timestamp? activatedAt,
    $0.Timestamp? retiredAt,
    $0.Timestamp? createdAt,
  }) {
    final result = DKIMKey._();
    if (id != null) result.id = id;
    if (domainId != null) result.domainId = domainId;
    if (selector != null) result.selector = selector;
    if (algorithm != null) result.algorithm = algorithm;
    if (state != null) result.state = state;
    if (publicKey != null) result.publicKey = publicKey;
    if (activatedAt != null) result.activatedAt = activatedAt;
    if (retiredAt != null) result.retiredAt = retiredAt;
    if (createdAt != null) result.createdAt = createdAt;
    return result;
  }

  DKIMKey._();

  factory DKIMKey.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DKIMKey()..mergeFromBuffer(data, registry);
  factory DKIMKey.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DKIMKey()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DKIMKey',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: DKIMKey.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'domainId')
    ..aOS(3, _omitFieldNames ? '' : 'selector')
    ..aOS(4, _omitFieldNames ? '' : 'algorithm')
    ..aE<DKIMKeyState>(5, _omitFieldNames ? '' : 'state',
        enumValues: DKIMKeyState.values)
    ..aOS(6, _omitFieldNames ? '' : 'publicKey')
    ..aOM<$0.Timestamp>(10, _omitFieldNames ? '' : 'activatedAt',
        subBuilder: $0.Timestamp.$_createMessage)
    ..aOM<$0.Timestamp>(11, _omitFieldNames ? '' : 'retiredAt',
        subBuilder: $0.Timestamp.$_createMessage)
    ..aOM<$0.Timestamp>(90, _omitFieldNames ? '' : 'createdAt',
        subBuilder: $0.Timestamp.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DKIMKey clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DKIMKey copyWith(void Function(DKIMKey) updates) =>
      super.copyWith((message) => updates(message as DKIMKey)) as DKIMKey;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DKIMKey() / DKIMKey.new instead')
  static DKIMKey create() => DKIMKey._();
  static $pb.GeneratedMessage $_createMessage() => DKIMKey._();
  @$core.override
  DKIMKey createEmptyInstance() => DKIMKey._();
  @$core.pragma('dart2js:noInline')
  static DKIMKey getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DKIMKey>(DKIMKey.$_createMessage);
  static DKIMKey? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get domainId => $_getSZ(1);
  @$pb.TagNumber(2)
  set domainId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDomainId() => $_has(1);
  @$pb.TagNumber(2)
  void clearDomainId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get selector => $_getSZ(2);
  @$pb.TagNumber(3)
  set selector($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSelector() => $_has(2);
  @$pb.TagNumber(3)
  void clearSelector() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get algorithm => $_getSZ(3);
  @$pb.TagNumber(4)
  set algorithm($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasAlgorithm() => $_has(3);
  @$pb.TagNumber(4)
  void clearAlgorithm() => $_clearField(4);

  @$pb.TagNumber(5)
  DKIMKeyState get state => $_getN(4);
  @$pb.TagNumber(5)
  set state(DKIMKeyState value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasState() => $_has(4);
  @$pb.TagNumber(5)
  void clearState() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get publicKey => $_getSZ(5);
  @$pb.TagNumber(6)
  set publicKey($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasPublicKey() => $_has(5);
  @$pb.TagNumber(6)
  void clearPublicKey() => $_clearField(6);

  @$pb.TagNumber(10)
  $0.Timestamp get activatedAt => $_getN(6);
  @$pb.TagNumber(10)
  set activatedAt($0.Timestamp value) => $_setField(10, value);
  @$pb.TagNumber(10)
  $core.bool hasActivatedAt() => $_has(6);
  @$pb.TagNumber(10)
  void clearActivatedAt() => $_clearField(10);
  @$pb.TagNumber(10)
  $0.Timestamp ensureActivatedAt() => $_ensure(6);

  @$pb.TagNumber(11)
  $0.Timestamp get retiredAt => $_getN(7);
  @$pb.TagNumber(11)
  set retiredAt($0.Timestamp value) => $_setField(11, value);
  @$pb.TagNumber(11)
  $core.bool hasRetiredAt() => $_has(7);
  @$pb.TagNumber(11)
  void clearRetiredAt() => $_clearField(11);
  @$pb.TagNumber(11)
  $0.Timestamp ensureRetiredAt() => $_ensure(7);

  @$pb.TagNumber(90)
  $0.Timestamp get createdAt => $_getN(8);
  @$pb.TagNumber(90)
  set createdAt($0.Timestamp value) => $_setField(90, value);
  @$pb.TagNumber(90)
  $core.bool hasCreatedAt() => $_has(8);
  @$pb.TagNumber(90)
  void clearCreatedAt() => $_clearField(90);
  @$pb.TagNumber(90)
  $0.Timestamp ensureCreatedAt() => $_ensure(8);
}

class IPPool extends $pb.GeneratedMessage {
  factory IPPool({
    $core.String? id,
    $core.String? tenantId,
    $core.String? name,
    $core.String? purpose,
    $core.String? state,
    $core.Iterable<IPAddress>? addresses,
    $0.Timestamp? createdAt,
    $1.Struct? extras,
  }) {
    final result = IPPool._();
    if (id != null) result.id = id;
    if (tenantId != null) result.tenantId = tenantId;
    if (name != null) result.name = name;
    if (purpose != null) result.purpose = purpose;
    if (state != null) result.state = state;
    if (addresses != null) result.addresses.addAll(addresses);
    if (createdAt != null) result.createdAt = createdAt;
    if (extras != null) result.extras = extras;
    return result;
  }

  IPPool._();

  factory IPPool.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      IPPool()..mergeFromBuffer(data, registry);
  factory IPPool.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      IPPool()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'IPPool',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: IPPool.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'tenantId')
    ..aOS(3, _omitFieldNames ? '' : 'name')
    ..aOS(4, _omitFieldNames ? '' : 'purpose')
    ..aOS(5, _omitFieldNames ? '' : 'state')
    ..pPM<IPAddress>(10, _omitFieldNames ? '' : 'addresses',
        subBuilder: IPAddress.$_createMessage)
    ..aOM<$0.Timestamp>(90, _omitFieldNames ? '' : 'createdAt',
        subBuilder: $0.Timestamp.$_createMessage)
    ..aOM<$1.Struct>(100, _omitFieldNames ? '' : 'extras',
        subBuilder: $1.Struct.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  IPPool clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  IPPool copyWith(void Function(IPPool) updates) =>
      super.copyWith((message) => updates(message as IPPool)) as IPPool;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use IPPool() / IPPool.new instead')
  static IPPool create() => IPPool._();
  static $pb.GeneratedMessage $_createMessage() => IPPool._();
  @$core.override
  IPPool createEmptyInstance() => IPPool._();
  @$core.pragma('dart2js:noInline')
  static IPPool getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<IPPool>(IPPool.$_createMessage);
  static IPPool? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get tenantId => $_getSZ(1);
  @$pb.TagNumber(2)
  set tenantId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTenantId() => $_has(1);
  @$pb.TagNumber(2)
  void clearTenantId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get name => $_getSZ(2);
  @$pb.TagNumber(3)
  set name($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasName() => $_has(2);
  @$pb.TagNumber(3)
  void clearName() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get purpose => $_getSZ(3);
  @$pb.TagNumber(4)
  set purpose($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPurpose() => $_has(3);
  @$pb.TagNumber(4)
  void clearPurpose() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get state => $_getSZ(4);
  @$pb.TagNumber(5)
  set state($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasState() => $_has(4);
  @$pb.TagNumber(5)
  void clearState() => $_clearField(5);

  @$pb.TagNumber(10)
  $pb.PbList<IPAddress> get addresses => $_getList(5);

  @$pb.TagNumber(90)
  $0.Timestamp get createdAt => $_getN(6);
  @$pb.TagNumber(90)
  set createdAt($0.Timestamp value) => $_setField(90, value);
  @$pb.TagNumber(90)
  $core.bool hasCreatedAt() => $_has(6);
  @$pb.TagNumber(90)
  void clearCreatedAt() => $_clearField(90);
  @$pb.TagNumber(90)
  $0.Timestamp ensureCreatedAt() => $_ensure(6);

  @$pb.TagNumber(100)
  $1.Struct get extras => $_getN(7);
  @$pb.TagNumber(100)
  set extras($1.Struct value) => $_setField(100, value);
  @$pb.TagNumber(100)
  $core.bool hasExtras() => $_has(7);
  @$pb.TagNumber(100)
  void clearExtras() => $_clearField(100);
  @$pb.TagNumber(100)
  $1.Struct ensureExtras() => $_ensure(7);
}

class IPAddress extends $pb.GeneratedMessage {
  factory IPAddress({
    $core.String? id,
    $core.String? poolId,
    $core.String? ip,
    $core.String? ptrRecord,
    WarmupState? warmupState,
    $core.int? warmupDay,
    $0.Timestamp? lastUsed,
    $0.Timestamp? createdAt,
  }) {
    final result = IPAddress._();
    if (id != null) result.id = id;
    if (poolId != null) result.poolId = poolId;
    if (ip != null) result.ip = ip;
    if (ptrRecord != null) result.ptrRecord = ptrRecord;
    if (warmupState != null) result.warmupState = warmupState;
    if (warmupDay != null) result.warmupDay = warmupDay;
    if (lastUsed != null) result.lastUsed = lastUsed;
    if (createdAt != null) result.createdAt = createdAt;
    return result;
  }

  IPAddress._();

  factory IPAddress.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      IPAddress()..mergeFromBuffer(data, registry);
  factory IPAddress.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      IPAddress()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'IPAddress',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: IPAddress.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'poolId')
    ..aOS(3, _omitFieldNames ? '' : 'ip')
    ..aOS(4, _omitFieldNames ? '' : 'ptrRecord')
    ..aE<WarmupState>(5, _omitFieldNames ? '' : 'warmupState',
        enumValues: WarmupState.values)
    ..aI(6, _omitFieldNames ? '' : 'warmupDay')
    ..aOM<$0.Timestamp>(10, _omitFieldNames ? '' : 'lastUsed',
        subBuilder: $0.Timestamp.$_createMessage)
    ..aOM<$0.Timestamp>(90, _omitFieldNames ? '' : 'createdAt',
        subBuilder: $0.Timestamp.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  IPAddress clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  IPAddress copyWith(void Function(IPAddress) updates) =>
      super.copyWith((message) => updates(message as IPAddress)) as IPAddress;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use IPAddress() / IPAddress.new instead')
  static IPAddress create() => IPAddress._();
  static $pb.GeneratedMessage $_createMessage() => IPAddress._();
  @$core.override
  IPAddress createEmptyInstance() => IPAddress._();
  @$core.pragma('dart2js:noInline')
  static IPAddress getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<IPAddress>(IPAddress.$_createMessage);
  static IPAddress? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get poolId => $_getSZ(1);
  @$pb.TagNumber(2)
  set poolId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPoolId() => $_has(1);
  @$pb.TagNumber(2)
  void clearPoolId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get ip => $_getSZ(2);
  @$pb.TagNumber(3)
  set ip($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasIp() => $_has(2);
  @$pb.TagNumber(3)
  void clearIp() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get ptrRecord => $_getSZ(3);
  @$pb.TagNumber(4)
  set ptrRecord($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPtrRecord() => $_has(3);
  @$pb.TagNumber(4)
  void clearPtrRecord() => $_clearField(4);

  @$pb.TagNumber(5)
  WarmupState get warmupState => $_getN(4);
  @$pb.TagNumber(5)
  set warmupState(WarmupState value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasWarmupState() => $_has(4);
  @$pb.TagNumber(5)
  void clearWarmupState() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get warmupDay => $_getIZ(5);
  @$pb.TagNumber(6)
  set warmupDay($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasWarmupDay() => $_has(5);
  @$pb.TagNumber(6)
  void clearWarmupDay() => $_clearField(6);

  @$pb.TagNumber(10)
  $0.Timestamp get lastUsed => $_getN(6);
  @$pb.TagNumber(10)
  set lastUsed($0.Timestamp value) => $_setField(10, value);
  @$pb.TagNumber(10)
  $core.bool hasLastUsed() => $_has(6);
  @$pb.TagNumber(10)
  void clearLastUsed() => $_clearField(10);
  @$pb.TagNumber(10)
  $0.Timestamp ensureLastUsed() => $_ensure(6);

  @$pb.TagNumber(90)
  $0.Timestamp get createdAt => $_getN(7);
  @$pb.TagNumber(90)
  set createdAt($0.Timestamp value) => $_setField(90, value);
  @$pb.TagNumber(90)
  $core.bool hasCreatedAt() => $_has(7);
  @$pb.TagNumber(90)
  void clearCreatedAt() => $_clearField(90);
  @$pb.TagNumber(90)
  $0.Timestamp ensureCreatedAt() => $_ensure(7);
}

class Policy extends $pb.GeneratedMessage {
  factory Policy({
    $core.String? id,
    $core.String? tenantId,
    $core.String? name,
    $core.String? description,
    $core.int? priority,
    $core.bool? enabled,
    $1.Struct? conditions,
    $1.Struct? actions,
    $core.int? cooldownSeconds,
    $0.Timestamp? lastFired,
    $0.Timestamp? createdAt,
    $1.Struct? extras,
  }) {
    final result = Policy._();
    if (id != null) result.id = id;
    if (tenantId != null) result.tenantId = tenantId;
    if (name != null) result.name = name;
    if (description != null) result.description = description;
    if (priority != null) result.priority = priority;
    if (enabled != null) result.enabled = enabled;
    if (conditions != null) result.conditions = conditions;
    if (actions != null) result.actions = actions;
    if (cooldownSeconds != null) result.cooldownSeconds = cooldownSeconds;
    if (lastFired != null) result.lastFired = lastFired;
    if (createdAt != null) result.createdAt = createdAt;
    if (extras != null) result.extras = extras;
    return result;
  }

  Policy._();

  factory Policy.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Policy()..mergeFromBuffer(data, registry);
  factory Policy.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Policy()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Policy',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: Policy.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'tenantId')
    ..aOS(3, _omitFieldNames ? '' : 'name')
    ..aOS(4, _omitFieldNames ? '' : 'description')
    ..aI(5, _omitFieldNames ? '' : 'priority')
    ..aOB(6, _omitFieldNames ? '' : 'enabled')
    ..aOM<$1.Struct>(10, _omitFieldNames ? '' : 'conditions',
        subBuilder: $1.Struct.$_createMessage)
    ..aOM<$1.Struct>(11, _omitFieldNames ? '' : 'actions',
        subBuilder: $1.Struct.$_createMessage)
    ..aI(12, _omitFieldNames ? '' : 'cooldownSeconds')
    ..aOM<$0.Timestamp>(13, _omitFieldNames ? '' : 'lastFired',
        subBuilder: $0.Timestamp.$_createMessage)
    ..aOM<$0.Timestamp>(90, _omitFieldNames ? '' : 'createdAt',
        subBuilder: $0.Timestamp.$_createMessage)
    ..aOM<$1.Struct>(100, _omitFieldNames ? '' : 'extras',
        subBuilder: $1.Struct.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Policy clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Policy copyWith(void Function(Policy) updates) =>
      super.copyWith((message) => updates(message as Policy)) as Policy;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Policy() / Policy.new instead')
  static Policy create() => Policy._();
  static $pb.GeneratedMessage $_createMessage() => Policy._();
  @$core.override
  Policy createEmptyInstance() => Policy._();
  @$core.pragma('dart2js:noInline')
  static Policy getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Policy>(Policy.$_createMessage);
  static Policy? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get tenantId => $_getSZ(1);
  @$pb.TagNumber(2)
  set tenantId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTenantId() => $_has(1);
  @$pb.TagNumber(2)
  void clearTenantId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get name => $_getSZ(2);
  @$pb.TagNumber(3)
  set name($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasName() => $_has(2);
  @$pb.TagNumber(3)
  void clearName() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get description => $_getSZ(3);
  @$pb.TagNumber(4)
  set description($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasDescription() => $_has(3);
  @$pb.TagNumber(4)
  void clearDescription() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get priority => $_getIZ(4);
  @$pb.TagNumber(5)
  set priority($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasPriority() => $_has(4);
  @$pb.TagNumber(5)
  void clearPriority() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.bool get enabled => $_getBF(5);
  @$pb.TagNumber(6)
  set enabled($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasEnabled() => $_has(5);
  @$pb.TagNumber(6)
  void clearEnabled() => $_clearField(6);

  @$pb.TagNumber(10)
  $1.Struct get conditions => $_getN(6);
  @$pb.TagNumber(10)
  set conditions($1.Struct value) => $_setField(10, value);
  @$pb.TagNumber(10)
  $core.bool hasConditions() => $_has(6);
  @$pb.TagNumber(10)
  void clearConditions() => $_clearField(10);
  @$pb.TagNumber(10)
  $1.Struct ensureConditions() => $_ensure(6);

  @$pb.TagNumber(11)
  $1.Struct get actions => $_getN(7);
  @$pb.TagNumber(11)
  set actions($1.Struct value) => $_setField(11, value);
  @$pb.TagNumber(11)
  $core.bool hasActions() => $_has(7);
  @$pb.TagNumber(11)
  void clearActions() => $_clearField(11);
  @$pb.TagNumber(11)
  $1.Struct ensureActions() => $_ensure(7);

  @$pb.TagNumber(12)
  $core.int get cooldownSeconds => $_getIZ(8);
  @$pb.TagNumber(12)
  set cooldownSeconds($core.int value) => $_setSignedInt32(8, value);
  @$pb.TagNumber(12)
  $core.bool hasCooldownSeconds() => $_has(8);
  @$pb.TagNumber(12)
  void clearCooldownSeconds() => $_clearField(12);

  @$pb.TagNumber(13)
  $0.Timestamp get lastFired => $_getN(9);
  @$pb.TagNumber(13)
  set lastFired($0.Timestamp value) => $_setField(13, value);
  @$pb.TagNumber(13)
  $core.bool hasLastFired() => $_has(9);
  @$pb.TagNumber(13)
  void clearLastFired() => $_clearField(13);
  @$pb.TagNumber(13)
  $0.Timestamp ensureLastFired() => $_ensure(9);

  @$pb.TagNumber(90)
  $0.Timestamp get createdAt => $_getN(10);
  @$pb.TagNumber(90)
  set createdAt($0.Timestamp value) => $_setField(90, value);
  @$pb.TagNumber(90)
  $core.bool hasCreatedAt() => $_has(10);
  @$pb.TagNumber(90)
  void clearCreatedAt() => $_clearField(90);
  @$pb.TagNumber(90)
  $0.Timestamp ensureCreatedAt() => $_ensure(10);

  @$pb.TagNumber(100)
  $1.Struct get extras => $_getN(11);
  @$pb.TagNumber(100)
  set extras($1.Struct value) => $_setField(100, value);
  @$pb.TagNumber(100)
  $core.bool hasExtras() => $_has(11);
  @$pb.TagNumber(100)
  void clearExtras() => $_clearField(100);
  @$pb.TagNumber(100)
  $1.Struct ensureExtras() => $_ensure(11);
}

class ReputationSnapshot extends $pb.GeneratedMessage {
  factory ReputationSnapshot({
    $core.String? domain,
    $core.String? ip,
    $core.String? isp,
    $core.double? score,
    ReputationBand? band,
    $core.double? bounceRate,
    $core.double? deferralRate,
    $core.double? complaintRate,
    $core.double? dkimPassRate,
    $core.double? spfPassRate,
    $core.int? blocklistCount,
    $0.Timestamp? computedAt,
  }) {
    final result = ReputationSnapshot._();
    if (domain != null) result.domain = domain;
    if (ip != null) result.ip = ip;
    if (isp != null) result.isp = isp;
    if (score != null) result.score = score;
    if (band != null) result.band = band;
    if (bounceRate != null) result.bounceRate = bounceRate;
    if (deferralRate != null) result.deferralRate = deferralRate;
    if (complaintRate != null) result.complaintRate = complaintRate;
    if (dkimPassRate != null) result.dkimPassRate = dkimPassRate;
    if (spfPassRate != null) result.spfPassRate = spfPassRate;
    if (blocklistCount != null) result.blocklistCount = blocklistCount;
    if (computedAt != null) result.computedAt = computedAt;
    return result;
  }

  ReputationSnapshot._();

  factory ReputationSnapshot.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReputationSnapshot()..mergeFromBuffer(data, registry);
  factory ReputationSnapshot.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReputationSnapshot()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReputationSnapshot',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: ReputationSnapshot.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'domain')
    ..aOS(2, _omitFieldNames ? '' : 'ip')
    ..aOS(3, _omitFieldNames ? '' : 'isp')
    ..aD(4, _omitFieldNames ? '' : 'score', fieldType: $pb.PbFieldType.OF)
    ..aE<ReputationBand>(5, _omitFieldNames ? '' : 'band',
        enumValues: ReputationBand.values)
    ..aD(10, _omitFieldNames ? '' : 'bounceRate', fieldType: $pb.PbFieldType.OF)
    ..aD(11, _omitFieldNames ? '' : 'deferralRate',
        fieldType: $pb.PbFieldType.OF)
    ..aD(12, _omitFieldNames ? '' : 'complaintRate',
        fieldType: $pb.PbFieldType.OF)
    ..aD(13, _omitFieldNames ? '' : 'dkimPassRate',
        fieldType: $pb.PbFieldType.OF)
    ..aD(14, _omitFieldNames ? '' : 'spfPassRate',
        fieldType: $pb.PbFieldType.OF)
    ..aI(15, _omitFieldNames ? '' : 'blocklistCount')
    ..aOM<$0.Timestamp>(20, _omitFieldNames ? '' : 'computedAt',
        subBuilder: $0.Timestamp.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReputationSnapshot clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReputationSnapshot copyWith(void Function(ReputationSnapshot) updates) =>
      super.copyWith((message) => updates(message as ReputationSnapshot))
          as ReputationSnapshot;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ReputationSnapshot() / ReputationSnapshot.new instead')
  static ReputationSnapshot create() => ReputationSnapshot._();
  static $pb.GeneratedMessage $_createMessage() => ReputationSnapshot._();
  @$core.override
  ReputationSnapshot createEmptyInstance() => ReputationSnapshot._();
  @$core.pragma('dart2js:noInline')
  static ReputationSnapshot getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ReputationSnapshot>(
          ReputationSnapshot.$_createMessage);
  static ReputationSnapshot? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get domain => $_getSZ(0);
  @$pb.TagNumber(1)
  set domain($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDomain() => $_has(0);
  @$pb.TagNumber(1)
  void clearDomain() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get ip => $_getSZ(1);
  @$pb.TagNumber(2)
  set ip($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasIp() => $_has(1);
  @$pb.TagNumber(2)
  void clearIp() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get isp => $_getSZ(2);
  @$pb.TagNumber(3)
  set isp($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasIsp() => $_has(2);
  @$pb.TagNumber(3)
  void clearIsp() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.double get score => $_getN(3);
  @$pb.TagNumber(4)
  set score($core.double value) => $_setFloat(3, value);
  @$pb.TagNumber(4)
  $core.bool hasScore() => $_has(3);
  @$pb.TagNumber(4)
  void clearScore() => $_clearField(4);

  @$pb.TagNumber(5)
  ReputationBand get band => $_getN(4);
  @$pb.TagNumber(5)
  set band(ReputationBand value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasBand() => $_has(4);
  @$pb.TagNumber(5)
  void clearBand() => $_clearField(5);

  @$pb.TagNumber(10)
  $core.double get bounceRate => $_getN(5);
  @$pb.TagNumber(10)
  set bounceRate($core.double value) => $_setFloat(5, value);
  @$pb.TagNumber(10)
  $core.bool hasBounceRate() => $_has(5);
  @$pb.TagNumber(10)
  void clearBounceRate() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.double get deferralRate => $_getN(6);
  @$pb.TagNumber(11)
  set deferralRate($core.double value) => $_setFloat(6, value);
  @$pb.TagNumber(11)
  $core.bool hasDeferralRate() => $_has(6);
  @$pb.TagNumber(11)
  void clearDeferralRate() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.double get complaintRate => $_getN(7);
  @$pb.TagNumber(12)
  set complaintRate($core.double value) => $_setFloat(7, value);
  @$pb.TagNumber(12)
  $core.bool hasComplaintRate() => $_has(7);
  @$pb.TagNumber(12)
  void clearComplaintRate() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.double get dkimPassRate => $_getN(8);
  @$pb.TagNumber(13)
  set dkimPassRate($core.double value) => $_setFloat(8, value);
  @$pb.TagNumber(13)
  $core.bool hasDkimPassRate() => $_has(8);
  @$pb.TagNumber(13)
  void clearDkimPassRate() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.double get spfPassRate => $_getN(9);
  @$pb.TagNumber(14)
  set spfPassRate($core.double value) => $_setFloat(9, value);
  @$pb.TagNumber(14)
  $core.bool hasSpfPassRate() => $_has(9);
  @$pb.TagNumber(14)
  void clearSpfPassRate() => $_clearField(14);

  @$pb.TagNumber(15)
  $core.int get blocklistCount => $_getIZ(10);
  @$pb.TagNumber(15)
  set blocklistCount($core.int value) => $_setSignedInt32(10, value);
  @$pb.TagNumber(15)
  $core.bool hasBlocklistCount() => $_has(10);
  @$pb.TagNumber(15)
  void clearBlocklistCount() => $_clearField(15);

  @$pb.TagNumber(20)
  $0.Timestamp get computedAt => $_getN(11);
  @$pb.TagNumber(20)
  set computedAt($0.Timestamp value) => $_setField(20, value);
  @$pb.TagNumber(20)
  $core.bool hasComputedAt() => $_has(11);
  @$pb.TagNumber(20)
  void clearComputedAt() => $_clearField(20);
  @$pb.TagNumber(20)
  $0.Timestamp ensureComputedAt() => $_ensure(11);
}

class WarmupPlan extends $pb.GeneratedMessage {
  factory WarmupPlan({
    $core.String? id,
    $core.String? poolId,
    $core.String? domainId,
    WarmupState? state,
    $core.int? currentDay,
    $1.Struct? schedule,
    $0.Timestamp? startedAt,
    $0.Timestamp? createdAt,
  }) {
    final result = WarmupPlan._();
    if (id != null) result.id = id;
    if (poolId != null) result.poolId = poolId;
    if (domainId != null) result.domainId = domainId;
    if (state != null) result.state = state;
    if (currentDay != null) result.currentDay = currentDay;
    if (schedule != null) result.schedule = schedule;
    if (startedAt != null) result.startedAt = startedAt;
    if (createdAt != null) result.createdAt = createdAt;
    return result;
  }

  WarmupPlan._();

  factory WarmupPlan.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WarmupPlan()..mergeFromBuffer(data, registry);
  factory WarmupPlan.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WarmupPlan()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WarmupPlan',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: WarmupPlan.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'poolId')
    ..aOS(3, _omitFieldNames ? '' : 'domainId')
    ..aE<WarmupState>(4, _omitFieldNames ? '' : 'state',
        enumValues: WarmupState.values)
    ..aI(5, _omitFieldNames ? '' : 'currentDay')
    ..aOM<$1.Struct>(10, _omitFieldNames ? '' : 'schedule',
        subBuilder: $1.Struct.$_createMessage)
    ..aOM<$0.Timestamp>(11, _omitFieldNames ? '' : 'startedAt',
        subBuilder: $0.Timestamp.$_createMessage)
    ..aOM<$0.Timestamp>(90, _omitFieldNames ? '' : 'createdAt',
        subBuilder: $0.Timestamp.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WarmupPlan clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WarmupPlan copyWith(void Function(WarmupPlan) updates) =>
      super.copyWith((message) => updates(message as WarmupPlan)) as WarmupPlan;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use WarmupPlan() / WarmupPlan.new instead')
  static WarmupPlan create() => WarmupPlan._();
  static $pb.GeneratedMessage $_createMessage() => WarmupPlan._();
  @$core.override
  WarmupPlan createEmptyInstance() => WarmupPlan._();
  @$core.pragma('dart2js:noInline')
  static WarmupPlan getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<WarmupPlan>(WarmupPlan.$_createMessage);
  static WarmupPlan? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get poolId => $_getSZ(1);
  @$pb.TagNumber(2)
  set poolId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPoolId() => $_has(1);
  @$pb.TagNumber(2)
  void clearPoolId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get domainId => $_getSZ(2);
  @$pb.TagNumber(3)
  set domainId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDomainId() => $_has(2);
  @$pb.TagNumber(3)
  void clearDomainId() => $_clearField(3);

  @$pb.TagNumber(4)
  WarmupState get state => $_getN(3);
  @$pb.TagNumber(4)
  set state(WarmupState value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasState() => $_has(3);
  @$pb.TagNumber(4)
  void clearState() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get currentDay => $_getIZ(4);
  @$pb.TagNumber(5)
  set currentDay($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasCurrentDay() => $_has(4);
  @$pb.TagNumber(5)
  void clearCurrentDay() => $_clearField(5);

  @$pb.TagNumber(10)
  $1.Struct get schedule => $_getN(5);
  @$pb.TagNumber(10)
  set schedule($1.Struct value) => $_setField(10, value);
  @$pb.TagNumber(10)
  $core.bool hasSchedule() => $_has(5);
  @$pb.TagNumber(10)
  void clearSchedule() => $_clearField(10);
  @$pb.TagNumber(10)
  $1.Struct ensureSchedule() => $_ensure(5);

  @$pb.TagNumber(11)
  $0.Timestamp get startedAt => $_getN(6);
  @$pb.TagNumber(11)
  set startedAt($0.Timestamp value) => $_setField(11, value);
  @$pb.TagNumber(11)
  $core.bool hasStartedAt() => $_has(6);
  @$pb.TagNumber(11)
  void clearStartedAt() => $_clearField(11);
  @$pb.TagNumber(11)
  $0.Timestamp ensureStartedAt() => $_ensure(6);

  @$pb.TagNumber(90)
  $0.Timestamp get createdAt => $_getN(7);
  @$pb.TagNumber(90)
  set createdAt($0.Timestamp value) => $_setField(90, value);
  @$pb.TagNumber(90)
  $core.bool hasCreatedAt() => $_has(7);
  @$pb.TagNumber(90)
  void clearCreatedAt() => $_clearField(90);
  @$pb.TagNumber(90)
  $0.Timestamp ensureCreatedAt() => $_ensure(7);
}

class MTANode extends $pb.GeneratedMessage {
  factory MTANode({
    $core.String? id,
    $core.String? tenantId,
    $core.String? nodeType,
    $core.String? hostname,
    $core.String? state,
    $0.Timestamp? lastSeen,
    $1.Struct? extras,
  }) {
    final result = MTANode._();
    if (id != null) result.id = id;
    if (tenantId != null) result.tenantId = tenantId;
    if (nodeType != null) result.nodeType = nodeType;
    if (hostname != null) result.hostname = hostname;
    if (state != null) result.state = state;
    if (lastSeen != null) result.lastSeen = lastSeen;
    if (extras != null) result.extras = extras;
    return result;
  }

  MTANode._();

  factory MTANode.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MTANode()..mergeFromBuffer(data, registry);
  factory MTANode.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MTANode()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MTANode',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: MTANode.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'tenantId')
    ..aOS(3, _omitFieldNames ? '' : 'nodeType')
    ..aOS(4, _omitFieldNames ? '' : 'hostname')
    ..aOS(5, _omitFieldNames ? '' : 'state')
    ..aOM<$0.Timestamp>(10, _omitFieldNames ? '' : 'lastSeen',
        subBuilder: $0.Timestamp.$_createMessage)
    ..aOM<$1.Struct>(100, _omitFieldNames ? '' : 'extras',
        subBuilder: $1.Struct.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MTANode clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MTANode copyWith(void Function(MTANode) updates) =>
      super.copyWith((message) => updates(message as MTANode)) as MTANode;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MTANode() / MTANode.new instead')
  static MTANode create() => MTANode._();
  static $pb.GeneratedMessage $_createMessage() => MTANode._();
  @$core.override
  MTANode createEmptyInstance() => MTANode._();
  @$core.pragma('dart2js:noInline')
  static MTANode getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MTANode>(MTANode.$_createMessage);
  static MTANode? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get tenantId => $_getSZ(1);
  @$pb.TagNumber(2)
  set tenantId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTenantId() => $_has(1);
  @$pb.TagNumber(2)
  void clearTenantId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get nodeType => $_getSZ(2);
  @$pb.TagNumber(3)
  set nodeType($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasNodeType() => $_has(2);
  @$pb.TagNumber(3)
  void clearNodeType() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get hostname => $_getSZ(3);
  @$pb.TagNumber(4)
  set hostname($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasHostname() => $_has(3);
  @$pb.TagNumber(4)
  void clearHostname() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get state => $_getSZ(4);
  @$pb.TagNumber(5)
  set state($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasState() => $_has(4);
  @$pb.TagNumber(5)
  void clearState() => $_clearField(5);

  @$pb.TagNumber(10)
  $0.Timestamp get lastSeen => $_getN(5);
  @$pb.TagNumber(10)
  set lastSeen($0.Timestamp value) => $_setField(10, value);
  @$pb.TagNumber(10)
  $core.bool hasLastSeen() => $_has(5);
  @$pb.TagNumber(10)
  void clearLastSeen() => $_clearField(10);
  @$pb.TagNumber(10)
  $0.Timestamp ensureLastSeen() => $_ensure(5);

  @$pb.TagNumber(100)
  $1.Struct get extras => $_getN(6);
  @$pb.TagNumber(100)
  set extras($1.Struct value) => $_setField(100, value);
  @$pb.TagNumber(100)
  $core.bool hasExtras() => $_has(6);
  @$pb.TagNumber(100)
  void clearExtras() => $_clearField(100);
  @$pb.TagNumber(100)
  $1.Struct ensureExtras() => $_ensure(6);
}

class DeliveryEvent extends $pb.GeneratedMessage {
  factory DeliveryEvent({
    $core.String? mtaNodeId,
    $core.String? queueId,
    $core.String? senderDomain,
    $core.String? recipientDomain,
    $core.String? ip,
    $core.String? poolId,
    $core.String? status,
    $core.String? dsnCode,
    $core.String? dsnClass,
    $core.String? responseText,
    $0.Timestamp? timestamp,
  }) {
    final result = DeliveryEvent._();
    if (mtaNodeId != null) result.mtaNodeId = mtaNodeId;
    if (queueId != null) result.queueId = queueId;
    if (senderDomain != null) result.senderDomain = senderDomain;
    if (recipientDomain != null) result.recipientDomain = recipientDomain;
    if (ip != null) result.ip = ip;
    if (poolId != null) result.poolId = poolId;
    if (status != null) result.status = status;
    if (dsnCode != null) result.dsnCode = dsnCode;
    if (dsnClass != null) result.dsnClass = dsnClass;
    if (responseText != null) result.responseText = responseText;
    if (timestamp != null) result.timestamp = timestamp;
    return result;
  }

  DeliveryEvent._();

  factory DeliveryEvent.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeliveryEvent()..mergeFromBuffer(data, registry);
  factory DeliveryEvent.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeliveryEvent()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeliveryEvent',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: DeliveryEvent.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'mtaNodeId')
    ..aOS(2, _omitFieldNames ? '' : 'queueId')
    ..aOS(3, _omitFieldNames ? '' : 'senderDomain')
    ..aOS(4, _omitFieldNames ? '' : 'recipientDomain')
    ..aOS(5, _omitFieldNames ? '' : 'ip')
    ..aOS(6, _omitFieldNames ? '' : 'poolId')
    ..aOS(7, _omitFieldNames ? '' : 'status')
    ..aOS(8, _omitFieldNames ? '' : 'dsnCode')
    ..aOS(9, _omitFieldNames ? '' : 'dsnClass')
    ..aOS(10, _omitFieldNames ? '' : 'responseText')
    ..aOM<$0.Timestamp>(20, _omitFieldNames ? '' : 'timestamp',
        subBuilder: $0.Timestamp.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeliveryEvent clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeliveryEvent copyWith(void Function(DeliveryEvent) updates) =>
      super.copyWith((message) => updates(message as DeliveryEvent))
          as DeliveryEvent;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DeliveryEvent() / DeliveryEvent.new instead')
  static DeliveryEvent create() => DeliveryEvent._();
  static $pb.GeneratedMessage $_createMessage() => DeliveryEvent._();
  @$core.override
  DeliveryEvent createEmptyInstance() => DeliveryEvent._();
  @$core.pragma('dart2js:noInline')
  static DeliveryEvent getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DeliveryEvent>(
          DeliveryEvent.$_createMessage);
  static DeliveryEvent? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get mtaNodeId => $_getSZ(0);
  @$pb.TagNumber(1)
  set mtaNodeId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMtaNodeId() => $_has(0);
  @$pb.TagNumber(1)
  void clearMtaNodeId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get queueId => $_getSZ(1);
  @$pb.TagNumber(2)
  set queueId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasQueueId() => $_has(1);
  @$pb.TagNumber(2)
  void clearQueueId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get senderDomain => $_getSZ(2);
  @$pb.TagNumber(3)
  set senderDomain($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSenderDomain() => $_has(2);
  @$pb.TagNumber(3)
  void clearSenderDomain() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get recipientDomain => $_getSZ(3);
  @$pb.TagNumber(4)
  set recipientDomain($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasRecipientDomain() => $_has(3);
  @$pb.TagNumber(4)
  void clearRecipientDomain() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get ip => $_getSZ(4);
  @$pb.TagNumber(5)
  set ip($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasIp() => $_has(4);
  @$pb.TagNumber(5)
  void clearIp() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get poolId => $_getSZ(5);
  @$pb.TagNumber(6)
  set poolId($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasPoolId() => $_has(5);
  @$pb.TagNumber(6)
  void clearPoolId() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get status => $_getSZ(6);
  @$pb.TagNumber(7)
  set status($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasStatus() => $_has(6);
  @$pb.TagNumber(7)
  void clearStatus() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get dsnCode => $_getSZ(7);
  @$pb.TagNumber(8)
  set dsnCode($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasDsnCode() => $_has(7);
  @$pb.TagNumber(8)
  void clearDsnCode() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get dsnClass => $_getSZ(8);
  @$pb.TagNumber(9)
  set dsnClass($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasDsnClass() => $_has(8);
  @$pb.TagNumber(9)
  void clearDsnClass() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get responseText => $_getSZ(9);
  @$pb.TagNumber(10)
  set responseText($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasResponseText() => $_has(9);
  @$pb.TagNumber(10)
  void clearResponseText() => $_clearField(10);

  @$pb.TagNumber(20)
  $0.Timestamp get timestamp => $_getN(10);
  @$pb.TagNumber(20)
  set timestamp($0.Timestamp value) => $_setField(20, value);
  @$pb.TagNumber(20)
  $core.bool hasTimestamp() => $_has(10);
  @$pb.TagNumber(20)
  void clearTimestamp() => $_clearField(20);
  @$pb.TagNumber(20)
  $0.Timestamp ensureTimestamp() => $_ensure(10);
}

/// --- Domain ---
class CreateDomainRequest extends $pb.GeneratedMessage {
  factory CreateDomainRequest({
    $core.String? domain,
    $core.String? dnsProviderId,
    $1.Struct? extras,
  }) {
    final result = CreateDomainRequest._();
    if (domain != null) result.domain = domain;
    if (dnsProviderId != null) result.dnsProviderId = dnsProviderId;
    if (extras != null) result.extras = extras;
    return result;
  }

  CreateDomainRequest._();

  factory CreateDomainRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateDomainRequest()..mergeFromBuffer(data, registry);
  factory CreateDomainRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateDomainRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateDomainRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: CreateDomainRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'domain')
    ..aOS(2, _omitFieldNames ? '' : 'dnsProviderId')
    ..aOM<$1.Struct>(100, _omitFieldNames ? '' : 'extras',
        subBuilder: $1.Struct.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateDomainRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateDomainRequest copyWith(void Function(CreateDomainRequest) updates) =>
      super.copyWith((message) => updates(message as CreateDomainRequest))
          as CreateDomainRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use CreateDomainRequest() / CreateDomainRequest.new instead')
  static CreateDomainRequest create() => CreateDomainRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreateDomainRequest._();
  @$core.override
  CreateDomainRequest createEmptyInstance() => CreateDomainRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateDomainRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateDomainRequest>(
          CreateDomainRequest.$_createMessage);
  static CreateDomainRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get domain => $_getSZ(0);
  @$pb.TagNumber(1)
  set domain($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDomain() => $_has(0);
  @$pb.TagNumber(1)
  void clearDomain() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get dnsProviderId => $_getSZ(1);
  @$pb.TagNumber(2)
  set dnsProviderId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDnsProviderId() => $_has(1);
  @$pb.TagNumber(2)
  void clearDnsProviderId() => $_clearField(2);

  @$pb.TagNumber(100)
  $1.Struct get extras => $_getN(2);
  @$pb.TagNumber(100)
  set extras($1.Struct value) => $_setField(100, value);
  @$pb.TagNumber(100)
  $core.bool hasExtras() => $_has(2);
  @$pb.TagNumber(100)
  void clearExtras() => $_clearField(100);
  @$pb.TagNumber(100)
  $1.Struct ensureExtras() => $_ensure(2);
}

class CreateDomainResponse extends $pb.GeneratedMessage {
  factory CreateDomainResponse({
    SendingDomain? data,
  }) {
    final result = CreateDomainResponse._();
    if (data != null) result.data = data;
    return result;
  }

  CreateDomainResponse._();

  factory CreateDomainResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateDomainResponse()..mergeFromBuffer(data, registry);
  factory CreateDomainResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateDomainResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateDomainResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: CreateDomainResponse.$_createMessage)
    ..aOM<SendingDomain>(1, _omitFieldNames ? '' : 'data',
        subBuilder: SendingDomain.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateDomainResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateDomainResponse copyWith(void Function(CreateDomainResponse) updates) =>
      super.copyWith((message) => updates(message as CreateDomainResponse))
          as CreateDomainResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateDomainResponse() / CreateDomainResponse.new instead')
  static CreateDomainResponse create() => CreateDomainResponse._();
  static $pb.GeneratedMessage $_createMessage() => CreateDomainResponse._();
  @$core.override
  CreateDomainResponse createEmptyInstance() => CreateDomainResponse._();
  @$core.pragma('dart2js:noInline')
  static CreateDomainResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateDomainResponse>(
          CreateDomainResponse.$_createMessage);
  static CreateDomainResponse? _defaultInstance;

  @$pb.TagNumber(1)
  SendingDomain get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(SendingDomain value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => $_clearField(1);
  @$pb.TagNumber(1)
  SendingDomain ensureData() => $_ensure(0);
}

class GetDomainRequest extends $pb.GeneratedMessage {
  factory GetDomainRequest({
    $core.String? id,
  }) {
    final result = GetDomainRequest._();
    if (id != null) result.id = id;
    return result;
  }

  GetDomainRequest._();

  factory GetDomainRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDomainRequest()..mergeFromBuffer(data, registry);
  factory GetDomainRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDomainRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetDomainRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: GetDomainRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDomainRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDomainRequest copyWith(void Function(GetDomainRequest) updates) =>
      super.copyWith((message) => updates(message as GetDomainRequest))
          as GetDomainRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetDomainRequest() / GetDomainRequest.new instead')
  static GetDomainRequest create() => GetDomainRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetDomainRequest._();
  @$core.override
  GetDomainRequest createEmptyInstance() => GetDomainRequest._();
  @$core.pragma('dart2js:noInline')
  static GetDomainRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetDomainRequest>(
          GetDomainRequest.$_createMessage);
  static GetDomainRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class GetDomainResponse extends $pb.GeneratedMessage {
  factory GetDomainResponse({
    SendingDomain? data,
  }) {
    final result = GetDomainResponse._();
    if (data != null) result.data = data;
    return result;
  }

  GetDomainResponse._();

  factory GetDomainResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDomainResponse()..mergeFromBuffer(data, registry);
  factory GetDomainResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDomainResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetDomainResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: GetDomainResponse.$_createMessage)
    ..aOM<SendingDomain>(1, _omitFieldNames ? '' : 'data',
        subBuilder: SendingDomain.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDomainResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDomainResponse copyWith(void Function(GetDomainResponse) updates) =>
      super.copyWith((message) => updates(message as GetDomainResponse))
          as GetDomainResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetDomainResponse() / GetDomainResponse.new instead')
  static GetDomainResponse create() => GetDomainResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetDomainResponse._();
  @$core.override
  GetDomainResponse createEmptyInstance() => GetDomainResponse._();
  @$core.pragma('dart2js:noInline')
  static GetDomainResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetDomainResponse>(
          GetDomainResponse.$_createMessage);
  static GetDomainResponse? _defaultInstance;

  @$pb.TagNumber(1)
  SendingDomain get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(SendingDomain value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => $_clearField(1);
  @$pb.TagNumber(1)
  SendingDomain ensureData() => $_ensure(0);
}

class ListDomainsRequest extends $pb.GeneratedMessage {
  factory ListDomainsRequest({
    $core.String? query,
    $core.int? pageSize,
    $core.String? pageToken,
  }) {
    final result = ListDomainsRequest._();
    if (query != null) result.query = query;
    if (pageSize != null) result.pageSize = pageSize;
    if (pageToken != null) result.pageToken = pageToken;
    return result;
  }

  ListDomainsRequest._();

  factory ListDomainsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListDomainsRequest()..mergeFromBuffer(data, registry);
  factory ListDomainsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListDomainsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListDomainsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: ListDomainsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'query')
    ..aI(2, _omitFieldNames ? '' : 'pageSize')
    ..aOS(3, _omitFieldNames ? '' : 'pageToken')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListDomainsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListDomainsRequest copyWith(void Function(ListDomainsRequest) updates) =>
      super.copyWith((message) => updates(message as ListDomainsRequest))
          as ListDomainsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListDomainsRequest() / ListDomainsRequest.new instead')
  static ListDomainsRequest create() => ListDomainsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListDomainsRequest._();
  @$core.override
  ListDomainsRequest createEmptyInstance() => ListDomainsRequest._();
  @$core.pragma('dart2js:noInline')
  static ListDomainsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListDomainsRequest>(
          ListDomainsRequest.$_createMessage);
  static ListDomainsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get query => $_getSZ(0);
  @$pb.TagNumber(1)
  set query($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasQuery() => $_has(0);
  @$pb.TagNumber(1)
  void clearQuery() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get pageSize => $_getIZ(1);
  @$pb.TagNumber(2)
  set pageSize($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPageSize() => $_has(1);
  @$pb.TagNumber(2)
  void clearPageSize() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get pageToken => $_getSZ(2);
  @$pb.TagNumber(3)
  set pageToken($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPageToken() => $_has(2);
  @$pb.TagNumber(3)
  void clearPageToken() => $_clearField(3);
}

class ListDomainsResponse extends $pb.GeneratedMessage {
  factory ListDomainsResponse({
    $core.Iterable<SendingDomain>? data,
    $core.String? nextPageToken,
  }) {
    final result = ListDomainsResponse._();
    if (data != null) result.data.addAll(data);
    if (nextPageToken != null) result.nextPageToken = nextPageToken;
    return result;
  }

  ListDomainsResponse._();

  factory ListDomainsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListDomainsResponse()..mergeFromBuffer(data, registry);
  factory ListDomainsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListDomainsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListDomainsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: ListDomainsResponse.$_createMessage)
    ..pPM<SendingDomain>(1, _omitFieldNames ? '' : 'data',
        subBuilder: SendingDomain.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'nextPageToken')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListDomainsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListDomainsResponse copyWith(void Function(ListDomainsResponse) updates) =>
      super.copyWith((message) => updates(message as ListDomainsResponse))
          as ListDomainsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ListDomainsResponse() / ListDomainsResponse.new instead')
  static ListDomainsResponse create() => ListDomainsResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListDomainsResponse._();
  @$core.override
  ListDomainsResponse createEmptyInstance() => ListDomainsResponse._();
  @$core.pragma('dart2js:noInline')
  static ListDomainsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListDomainsResponse>(
          ListDomainsResponse.$_createMessage);
  static ListDomainsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<SendingDomain> get data => $_getList(0);

  @$pb.TagNumber(2)
  $core.String get nextPageToken => $_getSZ(1);
  @$pb.TagNumber(2)
  set nextPageToken($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNextPageToken() => $_has(1);
  @$pb.TagNumber(2)
  void clearNextPageToken() => $_clearField(2);
}

class VerifyDomainRequest extends $pb.GeneratedMessage {
  factory VerifyDomainRequest({
    $core.String? id,
  }) {
    final result = VerifyDomainRequest._();
    if (id != null) result.id = id;
    return result;
  }

  VerifyDomainRequest._();

  factory VerifyDomainRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VerifyDomainRequest()..mergeFromBuffer(data, registry);
  factory VerifyDomainRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VerifyDomainRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VerifyDomainRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: VerifyDomainRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifyDomainRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifyDomainRequest copyWith(void Function(VerifyDomainRequest) updates) =>
      super.copyWith((message) => updates(message as VerifyDomainRequest))
          as VerifyDomainRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use VerifyDomainRequest() / VerifyDomainRequest.new instead')
  static VerifyDomainRequest create() => VerifyDomainRequest._();
  static $pb.GeneratedMessage $_createMessage() => VerifyDomainRequest._();
  @$core.override
  VerifyDomainRequest createEmptyInstance() => VerifyDomainRequest._();
  @$core.pragma('dart2js:noInline')
  static VerifyDomainRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VerifyDomainRequest>(
          VerifyDomainRequest.$_createMessage);
  static VerifyDomainRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class VerifyDomainResponse extends $pb.GeneratedMessage {
  factory VerifyDomainResponse({
    SendingDomain? data,
    $core.bool? spfOk,
    $core.bool? dkimOk,
    $core.bool? dmarcOk,
    $core.Iterable<$core.String>? issues,
  }) {
    final result = VerifyDomainResponse._();
    if (data != null) result.data = data;
    if (spfOk != null) result.spfOk = spfOk;
    if (dkimOk != null) result.dkimOk = dkimOk;
    if (dmarcOk != null) result.dmarcOk = dmarcOk;
    if (issues != null) result.issues.addAll(issues);
    return result;
  }

  VerifyDomainResponse._();

  factory VerifyDomainResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VerifyDomainResponse()..mergeFromBuffer(data, registry);
  factory VerifyDomainResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VerifyDomainResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VerifyDomainResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: VerifyDomainResponse.$_createMessage)
    ..aOM<SendingDomain>(1, _omitFieldNames ? '' : 'data',
        subBuilder: SendingDomain.$_createMessage)
    ..aOB(2, _omitFieldNames ? '' : 'spfOk')
    ..aOB(3, _omitFieldNames ? '' : 'dkimOk')
    ..aOB(4, _omitFieldNames ? '' : 'dmarcOk')
    ..pPS(5, _omitFieldNames ? '' : 'issues')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifyDomainResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifyDomainResponse copyWith(void Function(VerifyDomainResponse) updates) =>
      super.copyWith((message) => updates(message as VerifyDomainResponse))
          as VerifyDomainResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use VerifyDomainResponse() / VerifyDomainResponse.new instead')
  static VerifyDomainResponse create() => VerifyDomainResponse._();
  static $pb.GeneratedMessage $_createMessage() => VerifyDomainResponse._();
  @$core.override
  VerifyDomainResponse createEmptyInstance() => VerifyDomainResponse._();
  @$core.pragma('dart2js:noInline')
  static VerifyDomainResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VerifyDomainResponse>(
          VerifyDomainResponse.$_createMessage);
  static VerifyDomainResponse? _defaultInstance;

  @$pb.TagNumber(1)
  SendingDomain get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(SendingDomain value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => $_clearField(1);
  @$pb.TagNumber(1)
  SendingDomain ensureData() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.bool get spfOk => $_getBF(1);
  @$pb.TagNumber(2)
  set spfOk($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSpfOk() => $_has(1);
  @$pb.TagNumber(2)
  void clearSpfOk() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get dkimOk => $_getBF(2);
  @$pb.TagNumber(3)
  set dkimOk($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDkimOk() => $_has(2);
  @$pb.TagNumber(3)
  void clearDkimOk() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get dmarcOk => $_getBF(3);
  @$pb.TagNumber(4)
  set dmarcOk($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasDmarcOk() => $_has(3);
  @$pb.TagNumber(4)
  void clearDmarcOk() => $_clearField(4);

  @$pb.TagNumber(5)
  $pb.PbList<$core.String> get issues => $_getList(4);
}

class DeleteDomainRequest extends $pb.GeneratedMessage {
  factory DeleteDomainRequest({
    $core.String? id,
  }) {
    final result = DeleteDomainRequest._();
    if (id != null) result.id = id;
    return result;
  }

  DeleteDomainRequest._();

  factory DeleteDomainRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteDomainRequest()..mergeFromBuffer(data, registry);
  factory DeleteDomainRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteDomainRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteDomainRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: DeleteDomainRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteDomainRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteDomainRequest copyWith(void Function(DeleteDomainRequest) updates) =>
      super.copyWith((message) => updates(message as DeleteDomainRequest))
          as DeleteDomainRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use DeleteDomainRequest() / DeleteDomainRequest.new instead')
  static DeleteDomainRequest create() => DeleteDomainRequest._();
  static $pb.GeneratedMessage $_createMessage() => DeleteDomainRequest._();
  @$core.override
  DeleteDomainRequest createEmptyInstance() => DeleteDomainRequest._();
  @$core.pragma('dart2js:noInline')
  static DeleteDomainRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteDomainRequest>(
          DeleteDomainRequest.$_createMessage);
  static DeleteDomainRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class DeleteDomainResponse extends $pb.GeneratedMessage {
  factory DeleteDomainResponse() => DeleteDomainResponse._();

  DeleteDomainResponse._();

  factory DeleteDomainResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteDomainResponse()..mergeFromBuffer(data, registry);
  factory DeleteDomainResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteDomainResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteDomainResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: DeleteDomainResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteDomainResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteDomainResponse copyWith(void Function(DeleteDomainResponse) updates) =>
      super.copyWith((message) => updates(message as DeleteDomainResponse))
          as DeleteDomainResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteDomainResponse() / DeleteDomainResponse.new instead')
  static DeleteDomainResponse create() => DeleteDomainResponse._();
  static $pb.GeneratedMessage $_createMessage() => DeleteDomainResponse._();
  @$core.override
  DeleteDomainResponse createEmptyInstance() => DeleteDomainResponse._();
  @$core.pragma('dart2js:noInline')
  static DeleteDomainResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteDomainResponse>(
          DeleteDomainResponse.$_createMessage);
  static DeleteDomainResponse? _defaultInstance;
}

/// --- DKIM ---
class RotateDKIMRequest extends $pb.GeneratedMessage {
  factory RotateDKIMRequest({
    $core.String? domainId,
    $core.String? algorithm,
  }) {
    final result = RotateDKIMRequest._();
    if (domainId != null) result.domainId = domainId;
    if (algorithm != null) result.algorithm = algorithm;
    return result;
  }

  RotateDKIMRequest._();

  factory RotateDKIMRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RotateDKIMRequest()..mergeFromBuffer(data, registry);
  factory RotateDKIMRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RotateDKIMRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RotateDKIMRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: RotateDKIMRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'domainId')
    ..aOS(2, _omitFieldNames ? '' : 'algorithm')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RotateDKIMRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RotateDKIMRequest copyWith(void Function(RotateDKIMRequest) updates) =>
      super.copyWith((message) => updates(message as RotateDKIMRequest))
          as RotateDKIMRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RotateDKIMRequest() / RotateDKIMRequest.new instead')
  static RotateDKIMRequest create() => RotateDKIMRequest._();
  static $pb.GeneratedMessage $_createMessage() => RotateDKIMRequest._();
  @$core.override
  RotateDKIMRequest createEmptyInstance() => RotateDKIMRequest._();
  @$core.pragma('dart2js:noInline')
  static RotateDKIMRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RotateDKIMRequest>(
          RotateDKIMRequest.$_createMessage);
  static RotateDKIMRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get domainId => $_getSZ(0);
  @$pb.TagNumber(1)
  set domainId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDomainId() => $_has(0);
  @$pb.TagNumber(1)
  void clearDomainId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get algorithm => $_getSZ(1);
  @$pb.TagNumber(2)
  set algorithm($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAlgorithm() => $_has(1);
  @$pb.TagNumber(2)
  void clearAlgorithm() => $_clearField(2);
}

class RotateDKIMResponse extends $pb.GeneratedMessage {
  factory RotateDKIMResponse({
    DKIMKey? data,
  }) {
    final result = RotateDKIMResponse._();
    if (data != null) result.data = data;
    return result;
  }

  RotateDKIMResponse._();

  factory RotateDKIMResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RotateDKIMResponse()..mergeFromBuffer(data, registry);
  factory RotateDKIMResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RotateDKIMResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RotateDKIMResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: RotateDKIMResponse.$_createMessage)
    ..aOM<DKIMKey>(1, _omitFieldNames ? '' : 'data',
        subBuilder: DKIMKey.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RotateDKIMResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RotateDKIMResponse copyWith(void Function(RotateDKIMResponse) updates) =>
      super.copyWith((message) => updates(message as RotateDKIMResponse))
          as RotateDKIMResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RotateDKIMResponse() / RotateDKIMResponse.new instead')
  static RotateDKIMResponse create() => RotateDKIMResponse._();
  static $pb.GeneratedMessage $_createMessage() => RotateDKIMResponse._();
  @$core.override
  RotateDKIMResponse createEmptyInstance() => RotateDKIMResponse._();
  @$core.pragma('dart2js:noInline')
  static RotateDKIMResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RotateDKIMResponse>(
          RotateDKIMResponse.$_createMessage);
  static RotateDKIMResponse? _defaultInstance;

  @$pb.TagNumber(1)
  DKIMKey get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(DKIMKey value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => $_clearField(1);
  @$pb.TagNumber(1)
  DKIMKey ensureData() => $_ensure(0);
}

class ListDKIMKeysRequest extends $pb.GeneratedMessage {
  factory ListDKIMKeysRequest({
    $core.String? domainId,
  }) {
    final result = ListDKIMKeysRequest._();
    if (domainId != null) result.domainId = domainId;
    return result;
  }

  ListDKIMKeysRequest._();

  factory ListDKIMKeysRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListDKIMKeysRequest()..mergeFromBuffer(data, registry);
  factory ListDKIMKeysRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListDKIMKeysRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListDKIMKeysRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: ListDKIMKeysRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'domainId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListDKIMKeysRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListDKIMKeysRequest copyWith(void Function(ListDKIMKeysRequest) updates) =>
      super.copyWith((message) => updates(message as ListDKIMKeysRequest))
          as ListDKIMKeysRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ListDKIMKeysRequest() / ListDKIMKeysRequest.new instead')
  static ListDKIMKeysRequest create() => ListDKIMKeysRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListDKIMKeysRequest._();
  @$core.override
  ListDKIMKeysRequest createEmptyInstance() => ListDKIMKeysRequest._();
  @$core.pragma('dart2js:noInline')
  static ListDKIMKeysRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListDKIMKeysRequest>(
          ListDKIMKeysRequest.$_createMessage);
  static ListDKIMKeysRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get domainId => $_getSZ(0);
  @$pb.TagNumber(1)
  set domainId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDomainId() => $_has(0);
  @$pb.TagNumber(1)
  void clearDomainId() => $_clearField(1);
}

class ListDKIMKeysResponse extends $pb.GeneratedMessage {
  factory ListDKIMKeysResponse({
    $core.Iterable<DKIMKey>? data,
  }) {
    final result = ListDKIMKeysResponse._();
    if (data != null) result.data.addAll(data);
    return result;
  }

  ListDKIMKeysResponse._();

  factory ListDKIMKeysResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListDKIMKeysResponse()..mergeFromBuffer(data, registry);
  factory ListDKIMKeysResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListDKIMKeysResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListDKIMKeysResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: ListDKIMKeysResponse.$_createMessage)
    ..pPM<DKIMKey>(1, _omitFieldNames ? '' : 'data',
        subBuilder: DKIMKey.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListDKIMKeysResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListDKIMKeysResponse copyWith(void Function(ListDKIMKeysResponse) updates) =>
      super.copyWith((message) => updates(message as ListDKIMKeysResponse))
          as ListDKIMKeysResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListDKIMKeysResponse() / ListDKIMKeysResponse.new instead')
  static ListDKIMKeysResponse create() => ListDKIMKeysResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListDKIMKeysResponse._();
  @$core.override
  ListDKIMKeysResponse createEmptyInstance() => ListDKIMKeysResponse._();
  @$core.pragma('dart2js:noInline')
  static ListDKIMKeysResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListDKIMKeysResponse>(
          ListDKIMKeysResponse.$_createMessage);
  static ListDKIMKeysResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<DKIMKey> get data => $_getList(0);
}

/// --- IP Pool ---
class CreateIPPoolRequest extends $pb.GeneratedMessage {
  factory CreateIPPoolRequest({
    $core.String? name,
    $core.String? purpose,
    $1.Struct? extras,
  }) {
    final result = CreateIPPoolRequest._();
    if (name != null) result.name = name;
    if (purpose != null) result.purpose = purpose;
    if (extras != null) result.extras = extras;
    return result;
  }

  CreateIPPoolRequest._();

  factory CreateIPPoolRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateIPPoolRequest()..mergeFromBuffer(data, registry);
  factory CreateIPPoolRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateIPPoolRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateIPPoolRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: CreateIPPoolRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aOS(2, _omitFieldNames ? '' : 'purpose')
    ..aOM<$1.Struct>(100, _omitFieldNames ? '' : 'extras',
        subBuilder: $1.Struct.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateIPPoolRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateIPPoolRequest copyWith(void Function(CreateIPPoolRequest) updates) =>
      super.copyWith((message) => updates(message as CreateIPPoolRequest))
          as CreateIPPoolRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use CreateIPPoolRequest() / CreateIPPoolRequest.new instead')
  static CreateIPPoolRequest create() => CreateIPPoolRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreateIPPoolRequest._();
  @$core.override
  CreateIPPoolRequest createEmptyInstance() => CreateIPPoolRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateIPPoolRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateIPPoolRequest>(
          CreateIPPoolRequest.$_createMessage);
  static CreateIPPoolRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get purpose => $_getSZ(1);
  @$pb.TagNumber(2)
  set purpose($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPurpose() => $_has(1);
  @$pb.TagNumber(2)
  void clearPurpose() => $_clearField(2);

  @$pb.TagNumber(100)
  $1.Struct get extras => $_getN(2);
  @$pb.TagNumber(100)
  set extras($1.Struct value) => $_setField(100, value);
  @$pb.TagNumber(100)
  $core.bool hasExtras() => $_has(2);
  @$pb.TagNumber(100)
  void clearExtras() => $_clearField(100);
  @$pb.TagNumber(100)
  $1.Struct ensureExtras() => $_ensure(2);
}

class CreateIPPoolResponse extends $pb.GeneratedMessage {
  factory CreateIPPoolResponse({
    IPPool? data,
  }) {
    final result = CreateIPPoolResponse._();
    if (data != null) result.data = data;
    return result;
  }

  CreateIPPoolResponse._();

  factory CreateIPPoolResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateIPPoolResponse()..mergeFromBuffer(data, registry);
  factory CreateIPPoolResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateIPPoolResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateIPPoolResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: CreateIPPoolResponse.$_createMessage)
    ..aOM<IPPool>(1, _omitFieldNames ? '' : 'data',
        subBuilder: IPPool.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateIPPoolResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateIPPoolResponse copyWith(void Function(CreateIPPoolResponse) updates) =>
      super.copyWith((message) => updates(message as CreateIPPoolResponse))
          as CreateIPPoolResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateIPPoolResponse() / CreateIPPoolResponse.new instead')
  static CreateIPPoolResponse create() => CreateIPPoolResponse._();
  static $pb.GeneratedMessage $_createMessage() => CreateIPPoolResponse._();
  @$core.override
  CreateIPPoolResponse createEmptyInstance() => CreateIPPoolResponse._();
  @$core.pragma('dart2js:noInline')
  static CreateIPPoolResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateIPPoolResponse>(
          CreateIPPoolResponse.$_createMessage);
  static CreateIPPoolResponse? _defaultInstance;

  @$pb.TagNumber(1)
  IPPool get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(IPPool value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => $_clearField(1);
  @$pb.TagNumber(1)
  IPPool ensureData() => $_ensure(0);
}

class GetIPPoolRequest extends $pb.GeneratedMessage {
  factory GetIPPoolRequest({
    $core.String? id,
  }) {
    final result = GetIPPoolRequest._();
    if (id != null) result.id = id;
    return result;
  }

  GetIPPoolRequest._();

  factory GetIPPoolRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetIPPoolRequest()..mergeFromBuffer(data, registry);
  factory GetIPPoolRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetIPPoolRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetIPPoolRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: GetIPPoolRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetIPPoolRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetIPPoolRequest copyWith(void Function(GetIPPoolRequest) updates) =>
      super.copyWith((message) => updates(message as GetIPPoolRequest))
          as GetIPPoolRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetIPPoolRequest() / GetIPPoolRequest.new instead')
  static GetIPPoolRequest create() => GetIPPoolRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetIPPoolRequest._();
  @$core.override
  GetIPPoolRequest createEmptyInstance() => GetIPPoolRequest._();
  @$core.pragma('dart2js:noInline')
  static GetIPPoolRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetIPPoolRequest>(
          GetIPPoolRequest.$_createMessage);
  static GetIPPoolRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class GetIPPoolResponse extends $pb.GeneratedMessage {
  factory GetIPPoolResponse({
    IPPool? data,
  }) {
    final result = GetIPPoolResponse._();
    if (data != null) result.data = data;
    return result;
  }

  GetIPPoolResponse._();

  factory GetIPPoolResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetIPPoolResponse()..mergeFromBuffer(data, registry);
  factory GetIPPoolResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetIPPoolResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetIPPoolResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: GetIPPoolResponse.$_createMessage)
    ..aOM<IPPool>(1, _omitFieldNames ? '' : 'data',
        subBuilder: IPPool.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetIPPoolResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetIPPoolResponse copyWith(void Function(GetIPPoolResponse) updates) =>
      super.copyWith((message) => updates(message as GetIPPoolResponse))
          as GetIPPoolResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetIPPoolResponse() / GetIPPoolResponse.new instead')
  static GetIPPoolResponse create() => GetIPPoolResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetIPPoolResponse._();
  @$core.override
  GetIPPoolResponse createEmptyInstance() => GetIPPoolResponse._();
  @$core.pragma('dart2js:noInline')
  static GetIPPoolResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetIPPoolResponse>(
          GetIPPoolResponse.$_createMessage);
  static GetIPPoolResponse? _defaultInstance;

  @$pb.TagNumber(1)
  IPPool get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(IPPool value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => $_clearField(1);
  @$pb.TagNumber(1)
  IPPool ensureData() => $_ensure(0);
}

class ListIPPoolsRequest extends $pb.GeneratedMessage {
  factory ListIPPoolsRequest({
    $core.String? query,
    $core.int? pageSize,
    $core.String? pageToken,
  }) {
    final result = ListIPPoolsRequest._();
    if (query != null) result.query = query;
    if (pageSize != null) result.pageSize = pageSize;
    if (pageToken != null) result.pageToken = pageToken;
    return result;
  }

  ListIPPoolsRequest._();

  factory ListIPPoolsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListIPPoolsRequest()..mergeFromBuffer(data, registry);
  factory ListIPPoolsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListIPPoolsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListIPPoolsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: ListIPPoolsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'query')
    ..aI(2, _omitFieldNames ? '' : 'pageSize')
    ..aOS(3, _omitFieldNames ? '' : 'pageToken')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListIPPoolsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListIPPoolsRequest copyWith(void Function(ListIPPoolsRequest) updates) =>
      super.copyWith((message) => updates(message as ListIPPoolsRequest))
          as ListIPPoolsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListIPPoolsRequest() / ListIPPoolsRequest.new instead')
  static ListIPPoolsRequest create() => ListIPPoolsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListIPPoolsRequest._();
  @$core.override
  ListIPPoolsRequest createEmptyInstance() => ListIPPoolsRequest._();
  @$core.pragma('dart2js:noInline')
  static ListIPPoolsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListIPPoolsRequest>(
          ListIPPoolsRequest.$_createMessage);
  static ListIPPoolsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get query => $_getSZ(0);
  @$pb.TagNumber(1)
  set query($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasQuery() => $_has(0);
  @$pb.TagNumber(1)
  void clearQuery() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get pageSize => $_getIZ(1);
  @$pb.TagNumber(2)
  set pageSize($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPageSize() => $_has(1);
  @$pb.TagNumber(2)
  void clearPageSize() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get pageToken => $_getSZ(2);
  @$pb.TagNumber(3)
  set pageToken($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPageToken() => $_has(2);
  @$pb.TagNumber(3)
  void clearPageToken() => $_clearField(3);
}

class ListIPPoolsResponse extends $pb.GeneratedMessage {
  factory ListIPPoolsResponse({
    $core.Iterable<IPPool>? data,
    $core.String? nextPageToken,
  }) {
    final result = ListIPPoolsResponse._();
    if (data != null) result.data.addAll(data);
    if (nextPageToken != null) result.nextPageToken = nextPageToken;
    return result;
  }

  ListIPPoolsResponse._();

  factory ListIPPoolsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListIPPoolsResponse()..mergeFromBuffer(data, registry);
  factory ListIPPoolsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListIPPoolsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListIPPoolsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: ListIPPoolsResponse.$_createMessage)
    ..pPM<IPPool>(1, _omitFieldNames ? '' : 'data',
        subBuilder: IPPool.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'nextPageToken')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListIPPoolsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListIPPoolsResponse copyWith(void Function(ListIPPoolsResponse) updates) =>
      super.copyWith((message) => updates(message as ListIPPoolsResponse))
          as ListIPPoolsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ListIPPoolsResponse() / ListIPPoolsResponse.new instead')
  static ListIPPoolsResponse create() => ListIPPoolsResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListIPPoolsResponse._();
  @$core.override
  ListIPPoolsResponse createEmptyInstance() => ListIPPoolsResponse._();
  @$core.pragma('dart2js:noInline')
  static ListIPPoolsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListIPPoolsResponse>(
          ListIPPoolsResponse.$_createMessage);
  static ListIPPoolsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<IPPool> get data => $_getList(0);

  @$pb.TagNumber(2)
  $core.String get nextPageToken => $_getSZ(1);
  @$pb.TagNumber(2)
  set nextPageToken($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNextPageToken() => $_has(1);
  @$pb.TagNumber(2)
  void clearNextPageToken() => $_clearField(2);
}

class AddIPToPoolRequest extends $pb.GeneratedMessage {
  factory AddIPToPoolRequest({
    $core.String? poolId,
    $core.String? ip,
    $core.String? ptrRecord,
  }) {
    final result = AddIPToPoolRequest._();
    if (poolId != null) result.poolId = poolId;
    if (ip != null) result.ip = ip;
    if (ptrRecord != null) result.ptrRecord = ptrRecord;
    return result;
  }

  AddIPToPoolRequest._();

  factory AddIPToPoolRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddIPToPoolRequest()..mergeFromBuffer(data, registry);
  factory AddIPToPoolRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddIPToPoolRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AddIPToPoolRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: AddIPToPoolRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'poolId')
    ..aOS(2, _omitFieldNames ? '' : 'ip')
    ..aOS(3, _omitFieldNames ? '' : 'ptrRecord')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddIPToPoolRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddIPToPoolRequest copyWith(void Function(AddIPToPoolRequest) updates) =>
      super.copyWith((message) => updates(message as AddIPToPoolRequest))
          as AddIPToPoolRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AddIPToPoolRequest() / AddIPToPoolRequest.new instead')
  static AddIPToPoolRequest create() => AddIPToPoolRequest._();
  static $pb.GeneratedMessage $_createMessage() => AddIPToPoolRequest._();
  @$core.override
  AddIPToPoolRequest createEmptyInstance() => AddIPToPoolRequest._();
  @$core.pragma('dart2js:noInline')
  static AddIPToPoolRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AddIPToPoolRequest>(
          AddIPToPoolRequest.$_createMessage);
  static AddIPToPoolRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get poolId => $_getSZ(0);
  @$pb.TagNumber(1)
  set poolId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPoolId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPoolId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get ip => $_getSZ(1);
  @$pb.TagNumber(2)
  set ip($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasIp() => $_has(1);
  @$pb.TagNumber(2)
  void clearIp() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get ptrRecord => $_getSZ(2);
  @$pb.TagNumber(3)
  set ptrRecord($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPtrRecord() => $_has(2);
  @$pb.TagNumber(3)
  void clearPtrRecord() => $_clearField(3);
}

class AddIPToPoolResponse extends $pb.GeneratedMessage {
  factory AddIPToPoolResponse({
    IPAddress? data,
  }) {
    final result = AddIPToPoolResponse._();
    if (data != null) result.data = data;
    return result;
  }

  AddIPToPoolResponse._();

  factory AddIPToPoolResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddIPToPoolResponse()..mergeFromBuffer(data, registry);
  factory AddIPToPoolResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddIPToPoolResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AddIPToPoolResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: AddIPToPoolResponse.$_createMessage)
    ..aOM<IPAddress>(1, _omitFieldNames ? '' : 'data',
        subBuilder: IPAddress.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddIPToPoolResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddIPToPoolResponse copyWith(void Function(AddIPToPoolResponse) updates) =>
      super.copyWith((message) => updates(message as AddIPToPoolResponse))
          as AddIPToPoolResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use AddIPToPoolResponse() / AddIPToPoolResponse.new instead')
  static AddIPToPoolResponse create() => AddIPToPoolResponse._();
  static $pb.GeneratedMessage $_createMessage() => AddIPToPoolResponse._();
  @$core.override
  AddIPToPoolResponse createEmptyInstance() => AddIPToPoolResponse._();
  @$core.pragma('dart2js:noInline')
  static AddIPToPoolResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AddIPToPoolResponse>(
          AddIPToPoolResponse.$_createMessage);
  static AddIPToPoolResponse? _defaultInstance;

  @$pb.TagNumber(1)
  IPAddress get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(IPAddress value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => $_clearField(1);
  @$pb.TagNumber(1)
  IPAddress ensureData() => $_ensure(0);
}

class RemoveIPFromPoolRequest extends $pb.GeneratedMessage {
  factory RemoveIPFromPoolRequest({
    $core.String? poolId,
    $core.String? ipId,
  }) {
    final result = RemoveIPFromPoolRequest._();
    if (poolId != null) result.poolId = poolId;
    if (ipId != null) result.ipId = ipId;
    return result;
  }

  RemoveIPFromPoolRequest._();

  factory RemoveIPFromPoolRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveIPFromPoolRequest()..mergeFromBuffer(data, registry);
  factory RemoveIPFromPoolRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveIPFromPoolRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RemoveIPFromPoolRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: RemoveIPFromPoolRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'poolId')
    ..aOS(2, _omitFieldNames ? '' : 'ipId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveIPFromPoolRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveIPFromPoolRequest copyWith(
          void Function(RemoveIPFromPoolRequest) updates) =>
      super.copyWith((message) => updates(message as RemoveIPFromPoolRequest))
          as RemoveIPFromPoolRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RemoveIPFromPoolRequest() / RemoveIPFromPoolRequest.new instead')
  static RemoveIPFromPoolRequest create() => RemoveIPFromPoolRequest._();
  static $pb.GeneratedMessage $_createMessage() => RemoveIPFromPoolRequest._();
  @$core.override
  RemoveIPFromPoolRequest createEmptyInstance() => RemoveIPFromPoolRequest._();
  @$core.pragma('dart2js:noInline')
  static RemoveIPFromPoolRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RemoveIPFromPoolRequest>(
          RemoveIPFromPoolRequest.$_createMessage);
  static RemoveIPFromPoolRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get poolId => $_getSZ(0);
  @$pb.TagNumber(1)
  set poolId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPoolId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPoolId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get ipId => $_getSZ(1);
  @$pb.TagNumber(2)
  set ipId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasIpId() => $_has(1);
  @$pb.TagNumber(2)
  void clearIpId() => $_clearField(2);
}

class RemoveIPFromPoolResponse extends $pb.GeneratedMessage {
  factory RemoveIPFromPoolResponse() => RemoveIPFromPoolResponse._();

  RemoveIPFromPoolResponse._();

  factory RemoveIPFromPoolResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveIPFromPoolResponse()..mergeFromBuffer(data, registry);
  factory RemoveIPFromPoolResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveIPFromPoolResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RemoveIPFromPoolResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: RemoveIPFromPoolResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveIPFromPoolResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveIPFromPoolResponse copyWith(
          void Function(RemoveIPFromPoolResponse) updates) =>
      super.copyWith((message) => updates(message as RemoveIPFromPoolResponse))
          as RemoveIPFromPoolResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RemoveIPFromPoolResponse() / RemoveIPFromPoolResponse.new instead')
  static RemoveIPFromPoolResponse create() => RemoveIPFromPoolResponse._();
  static $pb.GeneratedMessage $_createMessage() => RemoveIPFromPoolResponse._();
  @$core.override
  RemoveIPFromPoolResponse createEmptyInstance() =>
      RemoveIPFromPoolResponse._();
  @$core.pragma('dart2js:noInline')
  static RemoveIPFromPoolResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RemoveIPFromPoolResponse>(
          RemoveIPFromPoolResponse.$_createMessage);
  static RemoveIPFromPoolResponse? _defaultInstance;
}

/// --- Warmup ---
class CreateWarmupPlanRequest extends $pb.GeneratedMessage {
  factory CreateWarmupPlanRequest({
    $core.String? poolId,
    $core.String? domainId,
    $1.Struct? schedule,
  }) {
    final result = CreateWarmupPlanRequest._();
    if (poolId != null) result.poolId = poolId;
    if (domainId != null) result.domainId = domainId;
    if (schedule != null) result.schedule = schedule;
    return result;
  }

  CreateWarmupPlanRequest._();

  factory CreateWarmupPlanRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateWarmupPlanRequest()..mergeFromBuffer(data, registry);
  factory CreateWarmupPlanRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateWarmupPlanRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateWarmupPlanRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: CreateWarmupPlanRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'poolId')
    ..aOS(2, _omitFieldNames ? '' : 'domainId')
    ..aOM<$1.Struct>(3, _omitFieldNames ? '' : 'schedule',
        subBuilder: $1.Struct.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateWarmupPlanRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateWarmupPlanRequest copyWith(
          void Function(CreateWarmupPlanRequest) updates) =>
      super.copyWith((message) => updates(message as CreateWarmupPlanRequest))
          as CreateWarmupPlanRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateWarmupPlanRequest() / CreateWarmupPlanRequest.new instead')
  static CreateWarmupPlanRequest create() => CreateWarmupPlanRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreateWarmupPlanRequest._();
  @$core.override
  CreateWarmupPlanRequest createEmptyInstance() => CreateWarmupPlanRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateWarmupPlanRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateWarmupPlanRequest>(
          CreateWarmupPlanRequest.$_createMessage);
  static CreateWarmupPlanRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get poolId => $_getSZ(0);
  @$pb.TagNumber(1)
  set poolId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPoolId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPoolId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get domainId => $_getSZ(1);
  @$pb.TagNumber(2)
  set domainId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDomainId() => $_has(1);
  @$pb.TagNumber(2)
  void clearDomainId() => $_clearField(2);

  @$pb.TagNumber(3)
  $1.Struct get schedule => $_getN(2);
  @$pb.TagNumber(3)
  set schedule($1.Struct value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasSchedule() => $_has(2);
  @$pb.TagNumber(3)
  void clearSchedule() => $_clearField(3);
  @$pb.TagNumber(3)
  $1.Struct ensureSchedule() => $_ensure(2);
}

class CreateWarmupPlanResponse extends $pb.GeneratedMessage {
  factory CreateWarmupPlanResponse({
    WarmupPlan? data,
  }) {
    final result = CreateWarmupPlanResponse._();
    if (data != null) result.data = data;
    return result;
  }

  CreateWarmupPlanResponse._();

  factory CreateWarmupPlanResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateWarmupPlanResponse()..mergeFromBuffer(data, registry);
  factory CreateWarmupPlanResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateWarmupPlanResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateWarmupPlanResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: CreateWarmupPlanResponse.$_createMessage)
    ..aOM<WarmupPlan>(1, _omitFieldNames ? '' : 'data',
        subBuilder: WarmupPlan.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateWarmupPlanResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateWarmupPlanResponse copyWith(
          void Function(CreateWarmupPlanResponse) updates) =>
      super.copyWith((message) => updates(message as CreateWarmupPlanResponse))
          as CreateWarmupPlanResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateWarmupPlanResponse() / CreateWarmupPlanResponse.new instead')
  static CreateWarmupPlanResponse create() => CreateWarmupPlanResponse._();
  static $pb.GeneratedMessage $_createMessage() => CreateWarmupPlanResponse._();
  @$core.override
  CreateWarmupPlanResponse createEmptyInstance() =>
      CreateWarmupPlanResponse._();
  @$core.pragma('dart2js:noInline')
  static CreateWarmupPlanResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateWarmupPlanResponse>(
          CreateWarmupPlanResponse.$_createMessage);
  static CreateWarmupPlanResponse? _defaultInstance;

  @$pb.TagNumber(1)
  WarmupPlan get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(WarmupPlan value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => $_clearField(1);
  @$pb.TagNumber(1)
  WarmupPlan ensureData() => $_ensure(0);
}

class GetWarmupPlanRequest extends $pb.GeneratedMessage {
  factory GetWarmupPlanRequest({
    $core.String? id,
  }) {
    final result = GetWarmupPlanRequest._();
    if (id != null) result.id = id;
    return result;
  }

  GetWarmupPlanRequest._();

  factory GetWarmupPlanRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetWarmupPlanRequest()..mergeFromBuffer(data, registry);
  factory GetWarmupPlanRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetWarmupPlanRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetWarmupPlanRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: GetWarmupPlanRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetWarmupPlanRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetWarmupPlanRequest copyWith(void Function(GetWarmupPlanRequest) updates) =>
      super.copyWith((message) => updates(message as GetWarmupPlanRequest))
          as GetWarmupPlanRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetWarmupPlanRequest() / GetWarmupPlanRequest.new instead')
  static GetWarmupPlanRequest create() => GetWarmupPlanRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetWarmupPlanRequest._();
  @$core.override
  GetWarmupPlanRequest createEmptyInstance() => GetWarmupPlanRequest._();
  @$core.pragma('dart2js:noInline')
  static GetWarmupPlanRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetWarmupPlanRequest>(
          GetWarmupPlanRequest.$_createMessage);
  static GetWarmupPlanRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class GetWarmupPlanResponse extends $pb.GeneratedMessage {
  factory GetWarmupPlanResponse({
    WarmupPlan? data,
  }) {
    final result = GetWarmupPlanResponse._();
    if (data != null) result.data = data;
    return result;
  }

  GetWarmupPlanResponse._();

  factory GetWarmupPlanResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetWarmupPlanResponse()..mergeFromBuffer(data, registry);
  factory GetWarmupPlanResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetWarmupPlanResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetWarmupPlanResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: GetWarmupPlanResponse.$_createMessage)
    ..aOM<WarmupPlan>(1, _omitFieldNames ? '' : 'data',
        subBuilder: WarmupPlan.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetWarmupPlanResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetWarmupPlanResponse copyWith(
          void Function(GetWarmupPlanResponse) updates) =>
      super.copyWith((message) => updates(message as GetWarmupPlanResponse))
          as GetWarmupPlanResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetWarmupPlanResponse() / GetWarmupPlanResponse.new instead')
  static GetWarmupPlanResponse create() => GetWarmupPlanResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetWarmupPlanResponse._();
  @$core.override
  GetWarmupPlanResponse createEmptyInstance() => GetWarmupPlanResponse._();
  @$core.pragma('dart2js:noInline')
  static GetWarmupPlanResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetWarmupPlanResponse>(
          GetWarmupPlanResponse.$_createMessage);
  static GetWarmupPlanResponse? _defaultInstance;

  @$pb.TagNumber(1)
  WarmupPlan get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(WarmupPlan value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => $_clearField(1);
  @$pb.TagNumber(1)
  WarmupPlan ensureData() => $_ensure(0);
}

class PauseWarmupRequest extends $pb.GeneratedMessage {
  factory PauseWarmupRequest({
    $core.String? id,
  }) {
    final result = PauseWarmupRequest._();
    if (id != null) result.id = id;
    return result;
  }

  PauseWarmupRequest._();

  factory PauseWarmupRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PauseWarmupRequest()..mergeFromBuffer(data, registry);
  factory PauseWarmupRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PauseWarmupRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PauseWarmupRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: PauseWarmupRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PauseWarmupRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PauseWarmupRequest copyWith(void Function(PauseWarmupRequest) updates) =>
      super.copyWith((message) => updates(message as PauseWarmupRequest))
          as PauseWarmupRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PauseWarmupRequest() / PauseWarmupRequest.new instead')
  static PauseWarmupRequest create() => PauseWarmupRequest._();
  static $pb.GeneratedMessage $_createMessage() => PauseWarmupRequest._();
  @$core.override
  PauseWarmupRequest createEmptyInstance() => PauseWarmupRequest._();
  @$core.pragma('dart2js:noInline')
  static PauseWarmupRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PauseWarmupRequest>(
          PauseWarmupRequest.$_createMessage);
  static PauseWarmupRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class PauseWarmupResponse extends $pb.GeneratedMessage {
  factory PauseWarmupResponse({
    WarmupPlan? data,
  }) {
    final result = PauseWarmupResponse._();
    if (data != null) result.data = data;
    return result;
  }

  PauseWarmupResponse._();

  factory PauseWarmupResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PauseWarmupResponse()..mergeFromBuffer(data, registry);
  factory PauseWarmupResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PauseWarmupResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PauseWarmupResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: PauseWarmupResponse.$_createMessage)
    ..aOM<WarmupPlan>(1, _omitFieldNames ? '' : 'data',
        subBuilder: WarmupPlan.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PauseWarmupResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PauseWarmupResponse copyWith(void Function(PauseWarmupResponse) updates) =>
      super.copyWith((message) => updates(message as PauseWarmupResponse))
          as PauseWarmupResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use PauseWarmupResponse() / PauseWarmupResponse.new instead')
  static PauseWarmupResponse create() => PauseWarmupResponse._();
  static $pb.GeneratedMessage $_createMessage() => PauseWarmupResponse._();
  @$core.override
  PauseWarmupResponse createEmptyInstance() => PauseWarmupResponse._();
  @$core.pragma('dart2js:noInline')
  static PauseWarmupResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PauseWarmupResponse>(
          PauseWarmupResponse.$_createMessage);
  static PauseWarmupResponse? _defaultInstance;

  @$pb.TagNumber(1)
  WarmupPlan get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(WarmupPlan value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => $_clearField(1);
  @$pb.TagNumber(1)
  WarmupPlan ensureData() => $_ensure(0);
}

class ResumeWarmupRequest extends $pb.GeneratedMessage {
  factory ResumeWarmupRequest({
    $core.String? id,
  }) {
    final result = ResumeWarmupRequest._();
    if (id != null) result.id = id;
    return result;
  }

  ResumeWarmupRequest._();

  factory ResumeWarmupRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResumeWarmupRequest()..mergeFromBuffer(data, registry);
  factory ResumeWarmupRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResumeWarmupRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ResumeWarmupRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: ResumeWarmupRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResumeWarmupRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResumeWarmupRequest copyWith(void Function(ResumeWarmupRequest) updates) =>
      super.copyWith((message) => updates(message as ResumeWarmupRequest))
          as ResumeWarmupRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ResumeWarmupRequest() / ResumeWarmupRequest.new instead')
  static ResumeWarmupRequest create() => ResumeWarmupRequest._();
  static $pb.GeneratedMessage $_createMessage() => ResumeWarmupRequest._();
  @$core.override
  ResumeWarmupRequest createEmptyInstance() => ResumeWarmupRequest._();
  @$core.pragma('dart2js:noInline')
  static ResumeWarmupRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ResumeWarmupRequest>(
          ResumeWarmupRequest.$_createMessage);
  static ResumeWarmupRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class ResumeWarmupResponse extends $pb.GeneratedMessage {
  factory ResumeWarmupResponse({
    WarmupPlan? data,
  }) {
    final result = ResumeWarmupResponse._();
    if (data != null) result.data = data;
    return result;
  }

  ResumeWarmupResponse._();

  factory ResumeWarmupResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResumeWarmupResponse()..mergeFromBuffer(data, registry);
  factory ResumeWarmupResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResumeWarmupResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ResumeWarmupResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: ResumeWarmupResponse.$_createMessage)
    ..aOM<WarmupPlan>(1, _omitFieldNames ? '' : 'data',
        subBuilder: WarmupPlan.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResumeWarmupResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResumeWarmupResponse copyWith(void Function(ResumeWarmupResponse) updates) =>
      super.copyWith((message) => updates(message as ResumeWarmupResponse))
          as ResumeWarmupResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ResumeWarmupResponse() / ResumeWarmupResponse.new instead')
  static ResumeWarmupResponse create() => ResumeWarmupResponse._();
  static $pb.GeneratedMessage $_createMessage() => ResumeWarmupResponse._();
  @$core.override
  ResumeWarmupResponse createEmptyInstance() => ResumeWarmupResponse._();
  @$core.pragma('dart2js:noInline')
  static ResumeWarmupResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ResumeWarmupResponse>(
          ResumeWarmupResponse.$_createMessage);
  static ResumeWarmupResponse? _defaultInstance;

  @$pb.TagNumber(1)
  WarmupPlan get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(WarmupPlan value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => $_clearField(1);
  @$pb.TagNumber(1)
  WarmupPlan ensureData() => $_ensure(0);
}

/// --- Policy ---
class CreatePolicyRequest extends $pb.GeneratedMessage {
  factory CreatePolicyRequest({
    $core.String? name,
    $core.String? description,
    $core.int? priority,
    $1.Struct? conditions,
    $1.Struct? actions,
    $core.int? cooldownSeconds,
  }) {
    final result = CreatePolicyRequest._();
    if (name != null) result.name = name;
    if (description != null) result.description = description;
    if (priority != null) result.priority = priority;
    if (conditions != null) result.conditions = conditions;
    if (actions != null) result.actions = actions;
    if (cooldownSeconds != null) result.cooldownSeconds = cooldownSeconds;
    return result;
  }

  CreatePolicyRequest._();

  factory CreatePolicyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreatePolicyRequest()..mergeFromBuffer(data, registry);
  factory CreatePolicyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreatePolicyRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreatePolicyRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: CreatePolicyRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aOS(2, _omitFieldNames ? '' : 'description')
    ..aI(3, _omitFieldNames ? '' : 'priority')
    ..aOM<$1.Struct>(10, _omitFieldNames ? '' : 'conditions',
        subBuilder: $1.Struct.$_createMessage)
    ..aOM<$1.Struct>(11, _omitFieldNames ? '' : 'actions',
        subBuilder: $1.Struct.$_createMessage)
    ..aI(12, _omitFieldNames ? '' : 'cooldownSeconds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreatePolicyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreatePolicyRequest copyWith(void Function(CreatePolicyRequest) updates) =>
      super.copyWith((message) => updates(message as CreatePolicyRequest))
          as CreatePolicyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use CreatePolicyRequest() / CreatePolicyRequest.new instead')
  static CreatePolicyRequest create() => CreatePolicyRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreatePolicyRequest._();
  @$core.override
  CreatePolicyRequest createEmptyInstance() => CreatePolicyRequest._();
  @$core.pragma('dart2js:noInline')
  static CreatePolicyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreatePolicyRequest>(
          CreatePolicyRequest.$_createMessage);
  static CreatePolicyRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get description => $_getSZ(1);
  @$pb.TagNumber(2)
  set description($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDescription() => $_has(1);
  @$pb.TagNumber(2)
  void clearDescription() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get priority => $_getIZ(2);
  @$pb.TagNumber(3)
  set priority($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPriority() => $_has(2);
  @$pb.TagNumber(3)
  void clearPriority() => $_clearField(3);

  @$pb.TagNumber(10)
  $1.Struct get conditions => $_getN(3);
  @$pb.TagNumber(10)
  set conditions($1.Struct value) => $_setField(10, value);
  @$pb.TagNumber(10)
  $core.bool hasConditions() => $_has(3);
  @$pb.TagNumber(10)
  void clearConditions() => $_clearField(10);
  @$pb.TagNumber(10)
  $1.Struct ensureConditions() => $_ensure(3);

  @$pb.TagNumber(11)
  $1.Struct get actions => $_getN(4);
  @$pb.TagNumber(11)
  set actions($1.Struct value) => $_setField(11, value);
  @$pb.TagNumber(11)
  $core.bool hasActions() => $_has(4);
  @$pb.TagNumber(11)
  void clearActions() => $_clearField(11);
  @$pb.TagNumber(11)
  $1.Struct ensureActions() => $_ensure(4);

  @$pb.TagNumber(12)
  $core.int get cooldownSeconds => $_getIZ(5);
  @$pb.TagNumber(12)
  set cooldownSeconds($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(12)
  $core.bool hasCooldownSeconds() => $_has(5);
  @$pb.TagNumber(12)
  void clearCooldownSeconds() => $_clearField(12);
}

class CreatePolicyResponse extends $pb.GeneratedMessage {
  factory CreatePolicyResponse({
    Policy? data,
  }) {
    final result = CreatePolicyResponse._();
    if (data != null) result.data = data;
    return result;
  }

  CreatePolicyResponse._();

  factory CreatePolicyResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreatePolicyResponse()..mergeFromBuffer(data, registry);
  factory CreatePolicyResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreatePolicyResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreatePolicyResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: CreatePolicyResponse.$_createMessage)
    ..aOM<Policy>(1, _omitFieldNames ? '' : 'data',
        subBuilder: Policy.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreatePolicyResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreatePolicyResponse copyWith(void Function(CreatePolicyResponse) updates) =>
      super.copyWith((message) => updates(message as CreatePolicyResponse))
          as CreatePolicyResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreatePolicyResponse() / CreatePolicyResponse.new instead')
  static CreatePolicyResponse create() => CreatePolicyResponse._();
  static $pb.GeneratedMessage $_createMessage() => CreatePolicyResponse._();
  @$core.override
  CreatePolicyResponse createEmptyInstance() => CreatePolicyResponse._();
  @$core.pragma('dart2js:noInline')
  static CreatePolicyResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreatePolicyResponse>(
          CreatePolicyResponse.$_createMessage);
  static CreatePolicyResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Policy get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(Policy value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => $_clearField(1);
  @$pb.TagNumber(1)
  Policy ensureData() => $_ensure(0);
}

class UpdatePolicyRequest extends $pb.GeneratedMessage {
  factory UpdatePolicyRequest({
    $core.String? id,
    $core.String? name,
    $core.String? description,
    $core.int? priority,
    $core.bool? enabled,
    $1.Struct? conditions,
    $1.Struct? actions,
    $core.int? cooldownSeconds,
  }) {
    final result = UpdatePolicyRequest._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (description != null) result.description = description;
    if (priority != null) result.priority = priority;
    if (enabled != null) result.enabled = enabled;
    if (conditions != null) result.conditions = conditions;
    if (actions != null) result.actions = actions;
    if (cooldownSeconds != null) result.cooldownSeconds = cooldownSeconds;
    return result;
  }

  UpdatePolicyRequest._();

  factory UpdatePolicyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdatePolicyRequest()..mergeFromBuffer(data, registry);
  factory UpdatePolicyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdatePolicyRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdatePolicyRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: UpdatePolicyRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'description')
    ..aI(4, _omitFieldNames ? '' : 'priority')
    ..aOB(5, _omitFieldNames ? '' : 'enabled')
    ..aOM<$1.Struct>(10, _omitFieldNames ? '' : 'conditions',
        subBuilder: $1.Struct.$_createMessage)
    ..aOM<$1.Struct>(11, _omitFieldNames ? '' : 'actions',
        subBuilder: $1.Struct.$_createMessage)
    ..aI(12, _omitFieldNames ? '' : 'cooldownSeconds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdatePolicyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdatePolicyRequest copyWith(void Function(UpdatePolicyRequest) updates) =>
      super.copyWith((message) => updates(message as UpdatePolicyRequest))
          as UpdatePolicyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use UpdatePolicyRequest() / UpdatePolicyRequest.new instead')
  static UpdatePolicyRequest create() => UpdatePolicyRequest._();
  static $pb.GeneratedMessage $_createMessage() => UpdatePolicyRequest._();
  @$core.override
  UpdatePolicyRequest createEmptyInstance() => UpdatePolicyRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdatePolicyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdatePolicyRequest>(
          UpdatePolicyRequest.$_createMessage);
  static UpdatePolicyRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get description => $_getSZ(2);
  @$pb.TagNumber(3)
  set description($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDescription() => $_has(2);
  @$pb.TagNumber(3)
  void clearDescription() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get priority => $_getIZ(3);
  @$pb.TagNumber(4)
  set priority($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPriority() => $_has(3);
  @$pb.TagNumber(4)
  void clearPriority() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get enabled => $_getBF(4);
  @$pb.TagNumber(5)
  set enabled($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasEnabled() => $_has(4);
  @$pb.TagNumber(5)
  void clearEnabled() => $_clearField(5);

  @$pb.TagNumber(10)
  $1.Struct get conditions => $_getN(5);
  @$pb.TagNumber(10)
  set conditions($1.Struct value) => $_setField(10, value);
  @$pb.TagNumber(10)
  $core.bool hasConditions() => $_has(5);
  @$pb.TagNumber(10)
  void clearConditions() => $_clearField(10);
  @$pb.TagNumber(10)
  $1.Struct ensureConditions() => $_ensure(5);

  @$pb.TagNumber(11)
  $1.Struct get actions => $_getN(6);
  @$pb.TagNumber(11)
  set actions($1.Struct value) => $_setField(11, value);
  @$pb.TagNumber(11)
  $core.bool hasActions() => $_has(6);
  @$pb.TagNumber(11)
  void clearActions() => $_clearField(11);
  @$pb.TagNumber(11)
  $1.Struct ensureActions() => $_ensure(6);

  @$pb.TagNumber(12)
  $core.int get cooldownSeconds => $_getIZ(7);
  @$pb.TagNumber(12)
  set cooldownSeconds($core.int value) => $_setSignedInt32(7, value);
  @$pb.TagNumber(12)
  $core.bool hasCooldownSeconds() => $_has(7);
  @$pb.TagNumber(12)
  void clearCooldownSeconds() => $_clearField(12);
}

class UpdatePolicyResponse extends $pb.GeneratedMessage {
  factory UpdatePolicyResponse({
    Policy? data,
  }) {
    final result = UpdatePolicyResponse._();
    if (data != null) result.data = data;
    return result;
  }

  UpdatePolicyResponse._();

  factory UpdatePolicyResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdatePolicyResponse()..mergeFromBuffer(data, registry);
  factory UpdatePolicyResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdatePolicyResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdatePolicyResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: UpdatePolicyResponse.$_createMessage)
    ..aOM<Policy>(1, _omitFieldNames ? '' : 'data',
        subBuilder: Policy.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdatePolicyResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdatePolicyResponse copyWith(void Function(UpdatePolicyResponse) updates) =>
      super.copyWith((message) => updates(message as UpdatePolicyResponse))
          as UpdatePolicyResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdatePolicyResponse() / UpdatePolicyResponse.new instead')
  static UpdatePolicyResponse create() => UpdatePolicyResponse._();
  static $pb.GeneratedMessage $_createMessage() => UpdatePolicyResponse._();
  @$core.override
  UpdatePolicyResponse createEmptyInstance() => UpdatePolicyResponse._();
  @$core.pragma('dart2js:noInline')
  static UpdatePolicyResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdatePolicyResponse>(
          UpdatePolicyResponse.$_createMessage);
  static UpdatePolicyResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Policy get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(Policy value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => $_clearField(1);
  @$pb.TagNumber(1)
  Policy ensureData() => $_ensure(0);
}

class ListPoliciesRequest extends $pb.GeneratedMessage {
  factory ListPoliciesRequest({
    $core.String? query,
    $core.int? pageSize,
    $core.String? pageToken,
  }) {
    final result = ListPoliciesRequest._();
    if (query != null) result.query = query;
    if (pageSize != null) result.pageSize = pageSize;
    if (pageToken != null) result.pageToken = pageToken;
    return result;
  }

  ListPoliciesRequest._();

  factory ListPoliciesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListPoliciesRequest()..mergeFromBuffer(data, registry);
  factory ListPoliciesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListPoliciesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListPoliciesRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: ListPoliciesRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'query')
    ..aI(2, _omitFieldNames ? '' : 'pageSize')
    ..aOS(3, _omitFieldNames ? '' : 'pageToken')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListPoliciesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListPoliciesRequest copyWith(void Function(ListPoliciesRequest) updates) =>
      super.copyWith((message) => updates(message as ListPoliciesRequest))
          as ListPoliciesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ListPoliciesRequest() / ListPoliciesRequest.new instead')
  static ListPoliciesRequest create() => ListPoliciesRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListPoliciesRequest._();
  @$core.override
  ListPoliciesRequest createEmptyInstance() => ListPoliciesRequest._();
  @$core.pragma('dart2js:noInline')
  static ListPoliciesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListPoliciesRequest>(
          ListPoliciesRequest.$_createMessage);
  static ListPoliciesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get query => $_getSZ(0);
  @$pb.TagNumber(1)
  set query($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasQuery() => $_has(0);
  @$pb.TagNumber(1)
  void clearQuery() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get pageSize => $_getIZ(1);
  @$pb.TagNumber(2)
  set pageSize($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPageSize() => $_has(1);
  @$pb.TagNumber(2)
  void clearPageSize() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get pageToken => $_getSZ(2);
  @$pb.TagNumber(3)
  set pageToken($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPageToken() => $_has(2);
  @$pb.TagNumber(3)
  void clearPageToken() => $_clearField(3);
}

class ListPoliciesResponse extends $pb.GeneratedMessage {
  factory ListPoliciesResponse({
    $core.Iterable<Policy>? data,
    $core.String? nextPageToken,
  }) {
    final result = ListPoliciesResponse._();
    if (data != null) result.data.addAll(data);
    if (nextPageToken != null) result.nextPageToken = nextPageToken;
    return result;
  }

  ListPoliciesResponse._();

  factory ListPoliciesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListPoliciesResponse()..mergeFromBuffer(data, registry);
  factory ListPoliciesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListPoliciesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListPoliciesResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: ListPoliciesResponse.$_createMessage)
    ..pPM<Policy>(1, _omitFieldNames ? '' : 'data',
        subBuilder: Policy.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'nextPageToken')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListPoliciesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListPoliciesResponse copyWith(void Function(ListPoliciesResponse) updates) =>
      super.copyWith((message) => updates(message as ListPoliciesResponse))
          as ListPoliciesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListPoliciesResponse() / ListPoliciesResponse.new instead')
  static ListPoliciesResponse create() => ListPoliciesResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListPoliciesResponse._();
  @$core.override
  ListPoliciesResponse createEmptyInstance() => ListPoliciesResponse._();
  @$core.pragma('dart2js:noInline')
  static ListPoliciesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListPoliciesResponse>(
          ListPoliciesResponse.$_createMessage);
  static ListPoliciesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Policy> get data => $_getList(0);

  @$pb.TagNumber(2)
  $core.String get nextPageToken => $_getSZ(1);
  @$pb.TagNumber(2)
  set nextPageToken($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNextPageToken() => $_has(1);
  @$pb.TagNumber(2)
  void clearNextPageToken() => $_clearField(2);
}

class DeletePolicyRequest extends $pb.GeneratedMessage {
  factory DeletePolicyRequest({
    $core.String? id,
  }) {
    final result = DeletePolicyRequest._();
    if (id != null) result.id = id;
    return result;
  }

  DeletePolicyRequest._();

  factory DeletePolicyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeletePolicyRequest()..mergeFromBuffer(data, registry);
  factory DeletePolicyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeletePolicyRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeletePolicyRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: DeletePolicyRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeletePolicyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeletePolicyRequest copyWith(void Function(DeletePolicyRequest) updates) =>
      super.copyWith((message) => updates(message as DeletePolicyRequest))
          as DeletePolicyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use DeletePolicyRequest() / DeletePolicyRequest.new instead')
  static DeletePolicyRequest create() => DeletePolicyRequest._();
  static $pb.GeneratedMessage $_createMessage() => DeletePolicyRequest._();
  @$core.override
  DeletePolicyRequest createEmptyInstance() => DeletePolicyRequest._();
  @$core.pragma('dart2js:noInline')
  static DeletePolicyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeletePolicyRequest>(
          DeletePolicyRequest.$_createMessage);
  static DeletePolicyRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class DeletePolicyResponse extends $pb.GeneratedMessage {
  factory DeletePolicyResponse() => DeletePolicyResponse._();

  DeletePolicyResponse._();

  factory DeletePolicyResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeletePolicyResponse()..mergeFromBuffer(data, registry);
  factory DeletePolicyResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeletePolicyResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeletePolicyResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: DeletePolicyResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeletePolicyResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeletePolicyResponse copyWith(void Function(DeletePolicyResponse) updates) =>
      super.copyWith((message) => updates(message as DeletePolicyResponse))
          as DeletePolicyResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeletePolicyResponse() / DeletePolicyResponse.new instead')
  static DeletePolicyResponse create() => DeletePolicyResponse._();
  static $pb.GeneratedMessage $_createMessage() => DeletePolicyResponse._();
  @$core.override
  DeletePolicyResponse createEmptyInstance() => DeletePolicyResponse._();
  @$core.pragma('dart2js:noInline')
  static DeletePolicyResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeletePolicyResponse>(
          DeletePolicyResponse.$_createMessage);
  static DeletePolicyResponse? _defaultInstance;
}

/// --- Reputation ---
class GetReputationRequest extends $pb.GeneratedMessage {
  factory GetReputationRequest({
    $core.String? domain,
    $core.String? ip,
    $core.String? isp,
  }) {
    final result = GetReputationRequest._();
    if (domain != null) result.domain = domain;
    if (ip != null) result.ip = ip;
    if (isp != null) result.isp = isp;
    return result;
  }

  GetReputationRequest._();

  factory GetReputationRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetReputationRequest()..mergeFromBuffer(data, registry);
  factory GetReputationRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetReputationRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetReputationRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: GetReputationRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'domain')
    ..aOS(2, _omitFieldNames ? '' : 'ip')
    ..aOS(3, _omitFieldNames ? '' : 'isp')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetReputationRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetReputationRequest copyWith(void Function(GetReputationRequest) updates) =>
      super.copyWith((message) => updates(message as GetReputationRequest))
          as GetReputationRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetReputationRequest() / GetReputationRequest.new instead')
  static GetReputationRequest create() => GetReputationRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetReputationRequest._();
  @$core.override
  GetReputationRequest createEmptyInstance() => GetReputationRequest._();
  @$core.pragma('dart2js:noInline')
  static GetReputationRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetReputationRequest>(
          GetReputationRequest.$_createMessage);
  static GetReputationRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get domain => $_getSZ(0);
  @$pb.TagNumber(1)
  set domain($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDomain() => $_has(0);
  @$pb.TagNumber(1)
  void clearDomain() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get ip => $_getSZ(1);
  @$pb.TagNumber(2)
  set ip($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasIp() => $_has(1);
  @$pb.TagNumber(2)
  void clearIp() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get isp => $_getSZ(2);
  @$pb.TagNumber(3)
  set isp($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasIsp() => $_has(2);
  @$pb.TagNumber(3)
  void clearIsp() => $_clearField(3);
}

class GetReputationResponse extends $pb.GeneratedMessage {
  factory GetReputationResponse({
    ReputationSnapshot? data,
  }) {
    final result = GetReputationResponse._();
    if (data != null) result.data = data;
    return result;
  }

  GetReputationResponse._();

  factory GetReputationResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetReputationResponse()..mergeFromBuffer(data, registry);
  factory GetReputationResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetReputationResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetReputationResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: GetReputationResponse.$_createMessage)
    ..aOM<ReputationSnapshot>(1, _omitFieldNames ? '' : 'data',
        subBuilder: ReputationSnapshot.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetReputationResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetReputationResponse copyWith(
          void Function(GetReputationResponse) updates) =>
      super.copyWith((message) => updates(message as GetReputationResponse))
          as GetReputationResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetReputationResponse() / GetReputationResponse.new instead')
  static GetReputationResponse create() => GetReputationResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetReputationResponse._();
  @$core.override
  GetReputationResponse createEmptyInstance() => GetReputationResponse._();
  @$core.pragma('dart2js:noInline')
  static GetReputationResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetReputationResponse>(
          GetReputationResponse.$_createMessage);
  static GetReputationResponse? _defaultInstance;

  @$pb.TagNumber(1)
  ReputationSnapshot get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(ReputationSnapshot value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => $_clearField(1);
  @$pb.TagNumber(1)
  ReputationSnapshot ensureData() => $_ensure(0);
}

class GetReputationHistoryRequest extends $pb.GeneratedMessage {
  factory GetReputationHistoryRequest({
    $core.String? domain,
    $core.String? ip,
    $core.String? isp,
    $0.Timestamp? start,
    $0.Timestamp? end,
  }) {
    final result = GetReputationHistoryRequest._();
    if (domain != null) result.domain = domain;
    if (ip != null) result.ip = ip;
    if (isp != null) result.isp = isp;
    if (start != null) result.start = start;
    if (end != null) result.end = end;
    return result;
  }

  GetReputationHistoryRequest._();

  factory GetReputationHistoryRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetReputationHistoryRequest()..mergeFromBuffer(data, registry);
  factory GetReputationHistoryRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetReputationHistoryRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetReputationHistoryRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: GetReputationHistoryRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'domain')
    ..aOS(2, _omitFieldNames ? '' : 'ip')
    ..aOS(3, _omitFieldNames ? '' : 'isp')
    ..aOM<$0.Timestamp>(10, _omitFieldNames ? '' : 'start',
        subBuilder: $0.Timestamp.$_createMessage)
    ..aOM<$0.Timestamp>(11, _omitFieldNames ? '' : 'end',
        subBuilder: $0.Timestamp.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetReputationHistoryRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetReputationHistoryRequest copyWith(
          void Function(GetReputationHistoryRequest) updates) =>
      super.copyWith(
              (message) => updates(message as GetReputationHistoryRequest))
          as GetReputationHistoryRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetReputationHistoryRequest() / GetReputationHistoryRequest.new instead')
  static GetReputationHistoryRequest create() =>
      GetReputationHistoryRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetReputationHistoryRequest._();
  @$core.override
  GetReputationHistoryRequest createEmptyInstance() =>
      GetReputationHistoryRequest._();
  @$core.pragma('dart2js:noInline')
  static GetReputationHistoryRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetReputationHistoryRequest>(
          GetReputationHistoryRequest.$_createMessage);
  static GetReputationHistoryRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get domain => $_getSZ(0);
  @$pb.TagNumber(1)
  set domain($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDomain() => $_has(0);
  @$pb.TagNumber(1)
  void clearDomain() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get ip => $_getSZ(1);
  @$pb.TagNumber(2)
  set ip($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasIp() => $_has(1);
  @$pb.TagNumber(2)
  void clearIp() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get isp => $_getSZ(2);
  @$pb.TagNumber(3)
  set isp($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasIsp() => $_has(2);
  @$pb.TagNumber(3)
  void clearIsp() => $_clearField(3);

  @$pb.TagNumber(10)
  $0.Timestamp get start => $_getN(3);
  @$pb.TagNumber(10)
  set start($0.Timestamp value) => $_setField(10, value);
  @$pb.TagNumber(10)
  $core.bool hasStart() => $_has(3);
  @$pb.TagNumber(10)
  void clearStart() => $_clearField(10);
  @$pb.TagNumber(10)
  $0.Timestamp ensureStart() => $_ensure(3);

  @$pb.TagNumber(11)
  $0.Timestamp get end => $_getN(4);
  @$pb.TagNumber(11)
  set end($0.Timestamp value) => $_setField(11, value);
  @$pb.TagNumber(11)
  $core.bool hasEnd() => $_has(4);
  @$pb.TagNumber(11)
  void clearEnd() => $_clearField(11);
  @$pb.TagNumber(11)
  $0.Timestamp ensureEnd() => $_ensure(4);
}

class GetReputationHistoryResponse extends $pb.GeneratedMessage {
  factory GetReputationHistoryResponse({
    $core.Iterable<ReputationSnapshot>? data,
  }) {
    final result = GetReputationHistoryResponse._();
    if (data != null) result.data.addAll(data);
    return result;
  }

  GetReputationHistoryResponse._();

  factory GetReputationHistoryResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetReputationHistoryResponse()..mergeFromBuffer(data, registry);
  factory GetReputationHistoryResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetReputationHistoryResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetReputationHistoryResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: GetReputationHistoryResponse.$_createMessage)
    ..pPM<ReputationSnapshot>(1, _omitFieldNames ? '' : 'data',
        subBuilder: ReputationSnapshot.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetReputationHistoryResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetReputationHistoryResponse copyWith(
          void Function(GetReputationHistoryResponse) updates) =>
      super.copyWith(
              (message) => updates(message as GetReputationHistoryResponse))
          as GetReputationHistoryResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetReputationHistoryResponse() / GetReputationHistoryResponse.new instead')
  static GetReputationHistoryResponse create() =>
      GetReputationHistoryResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetReputationHistoryResponse._();
  @$core.override
  GetReputationHistoryResponse createEmptyInstance() =>
      GetReputationHistoryResponse._();
  @$core.pragma('dart2js:noInline')
  static GetReputationHistoryResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetReputationHistoryResponse>(
          GetReputationHistoryResponse.$_createMessage);
  static GetReputationHistoryResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<ReputationSnapshot> get data => $_getList(0);
}

/// --- MTA Node ---
class RegisterNodeRequest extends $pb.GeneratedMessage {
  factory RegisterNodeRequest({
    $core.String? nodeType,
    $core.String? hostname,
    $core.int? agentPort,
    $1.Struct? extras,
  }) {
    final result = RegisterNodeRequest._();
    if (nodeType != null) result.nodeType = nodeType;
    if (hostname != null) result.hostname = hostname;
    if (agentPort != null) result.agentPort = agentPort;
    if (extras != null) result.extras = extras;
    return result;
  }

  RegisterNodeRequest._();

  factory RegisterNodeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RegisterNodeRequest()..mergeFromBuffer(data, registry);
  factory RegisterNodeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RegisterNodeRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RegisterNodeRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: RegisterNodeRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'nodeType')
    ..aOS(2, _omitFieldNames ? '' : 'hostname')
    ..aI(3, _omitFieldNames ? '' : 'agentPort')
    ..aOM<$1.Struct>(100, _omitFieldNames ? '' : 'extras',
        subBuilder: $1.Struct.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RegisterNodeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RegisterNodeRequest copyWith(void Function(RegisterNodeRequest) updates) =>
      super.copyWith((message) => updates(message as RegisterNodeRequest))
          as RegisterNodeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use RegisterNodeRequest() / RegisterNodeRequest.new instead')
  static RegisterNodeRequest create() => RegisterNodeRequest._();
  static $pb.GeneratedMessage $_createMessage() => RegisterNodeRequest._();
  @$core.override
  RegisterNodeRequest createEmptyInstance() => RegisterNodeRequest._();
  @$core.pragma('dart2js:noInline')
  static RegisterNodeRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RegisterNodeRequest>(
          RegisterNodeRequest.$_createMessage);
  static RegisterNodeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get nodeType => $_getSZ(0);
  @$pb.TagNumber(1)
  set nodeType($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNodeType() => $_has(0);
  @$pb.TagNumber(1)
  void clearNodeType() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get hostname => $_getSZ(1);
  @$pb.TagNumber(2)
  set hostname($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasHostname() => $_has(1);
  @$pb.TagNumber(2)
  void clearHostname() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get agentPort => $_getIZ(2);
  @$pb.TagNumber(3)
  set agentPort($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAgentPort() => $_has(2);
  @$pb.TagNumber(3)
  void clearAgentPort() => $_clearField(3);

  @$pb.TagNumber(100)
  $1.Struct get extras => $_getN(3);
  @$pb.TagNumber(100)
  set extras($1.Struct value) => $_setField(100, value);
  @$pb.TagNumber(100)
  $core.bool hasExtras() => $_has(3);
  @$pb.TagNumber(100)
  void clearExtras() => $_clearField(100);
  @$pb.TagNumber(100)
  $1.Struct ensureExtras() => $_ensure(3);
}

class RegisterNodeResponse extends $pb.GeneratedMessage {
  factory RegisterNodeResponse({
    MTANode? data,
  }) {
    final result = RegisterNodeResponse._();
    if (data != null) result.data = data;
    return result;
  }

  RegisterNodeResponse._();

  factory RegisterNodeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RegisterNodeResponse()..mergeFromBuffer(data, registry);
  factory RegisterNodeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RegisterNodeResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RegisterNodeResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: RegisterNodeResponse.$_createMessage)
    ..aOM<MTANode>(1, _omitFieldNames ? '' : 'data',
        subBuilder: MTANode.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RegisterNodeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RegisterNodeResponse copyWith(void Function(RegisterNodeResponse) updates) =>
      super.copyWith((message) => updates(message as RegisterNodeResponse))
          as RegisterNodeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RegisterNodeResponse() / RegisterNodeResponse.new instead')
  static RegisterNodeResponse create() => RegisterNodeResponse._();
  static $pb.GeneratedMessage $_createMessage() => RegisterNodeResponse._();
  @$core.override
  RegisterNodeResponse createEmptyInstance() => RegisterNodeResponse._();
  @$core.pragma('dart2js:noInline')
  static RegisterNodeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RegisterNodeResponse>(
          RegisterNodeResponse.$_createMessage);
  static RegisterNodeResponse? _defaultInstance;

  @$pb.TagNumber(1)
  MTANode get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(MTANode value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => $_clearField(1);
  @$pb.TagNumber(1)
  MTANode ensureData() => $_ensure(0);
}

class ListNodesRequest extends $pb.GeneratedMessage {
  factory ListNodesRequest({
    $core.String? query,
    $core.int? pageSize,
    $core.String? pageToken,
  }) {
    final result = ListNodesRequest._();
    if (query != null) result.query = query;
    if (pageSize != null) result.pageSize = pageSize;
    if (pageToken != null) result.pageToken = pageToken;
    return result;
  }

  ListNodesRequest._();

  factory ListNodesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListNodesRequest()..mergeFromBuffer(data, registry);
  factory ListNodesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListNodesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListNodesRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: ListNodesRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'query')
    ..aI(2, _omitFieldNames ? '' : 'pageSize')
    ..aOS(3, _omitFieldNames ? '' : 'pageToken')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListNodesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListNodesRequest copyWith(void Function(ListNodesRequest) updates) =>
      super.copyWith((message) => updates(message as ListNodesRequest))
          as ListNodesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListNodesRequest() / ListNodesRequest.new instead')
  static ListNodesRequest create() => ListNodesRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListNodesRequest._();
  @$core.override
  ListNodesRequest createEmptyInstance() => ListNodesRequest._();
  @$core.pragma('dart2js:noInline')
  static ListNodesRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ListNodesRequest>(
          ListNodesRequest.$_createMessage);
  static ListNodesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get query => $_getSZ(0);
  @$pb.TagNumber(1)
  set query($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasQuery() => $_has(0);
  @$pb.TagNumber(1)
  void clearQuery() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get pageSize => $_getIZ(1);
  @$pb.TagNumber(2)
  set pageSize($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPageSize() => $_has(1);
  @$pb.TagNumber(2)
  void clearPageSize() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get pageToken => $_getSZ(2);
  @$pb.TagNumber(3)
  set pageToken($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPageToken() => $_has(2);
  @$pb.TagNumber(3)
  void clearPageToken() => $_clearField(3);
}

class ListNodesResponse extends $pb.GeneratedMessage {
  factory ListNodesResponse({
    $core.Iterable<MTANode>? data,
    $core.String? nextPageToken,
  }) {
    final result = ListNodesResponse._();
    if (data != null) result.data.addAll(data);
    if (nextPageToken != null) result.nextPageToken = nextPageToken;
    return result;
  }

  ListNodesResponse._();

  factory ListNodesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListNodesResponse()..mergeFromBuffer(data, registry);
  factory ListNodesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListNodesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListNodesResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: ListNodesResponse.$_createMessage)
    ..pPM<MTANode>(1, _omitFieldNames ? '' : 'data',
        subBuilder: MTANode.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'nextPageToken')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListNodesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListNodesResponse copyWith(void Function(ListNodesResponse) updates) =>
      super.copyWith((message) => updates(message as ListNodesResponse))
          as ListNodesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListNodesResponse() / ListNodesResponse.new instead')
  static ListNodesResponse create() => ListNodesResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListNodesResponse._();
  @$core.override
  ListNodesResponse createEmptyInstance() => ListNodesResponse._();
  @$core.pragma('dart2js:noInline')
  static ListNodesResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ListNodesResponse>(
          ListNodesResponse.$_createMessage);
  static ListNodesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<MTANode> get data => $_getList(0);

  @$pb.TagNumber(2)
  $core.String get nextPageToken => $_getSZ(1);
  @$pb.TagNumber(2)
  set nextPageToken($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNextPageToken() => $_has(1);
  @$pb.TagNumber(2)
  void clearNextPageToken() => $_clearField(2);
}

class NodeHeartbeatRequest extends $pb.GeneratedMessage {
  factory NodeHeartbeatRequest({
    $core.String? nodeId,
    $1.Struct? stats,
  }) {
    final result = NodeHeartbeatRequest._();
    if (nodeId != null) result.nodeId = nodeId;
    if (stats != null) result.stats = stats;
    return result;
  }

  NodeHeartbeatRequest._();

  factory NodeHeartbeatRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NodeHeartbeatRequest()..mergeFromBuffer(data, registry);
  factory NodeHeartbeatRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NodeHeartbeatRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NodeHeartbeatRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: NodeHeartbeatRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'nodeId')
    ..aOM<$1.Struct>(2, _omitFieldNames ? '' : 'stats',
        subBuilder: $1.Struct.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NodeHeartbeatRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NodeHeartbeatRequest copyWith(void Function(NodeHeartbeatRequest) updates) =>
      super.copyWith((message) => updates(message as NodeHeartbeatRequest))
          as NodeHeartbeatRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use NodeHeartbeatRequest() / NodeHeartbeatRequest.new instead')
  static NodeHeartbeatRequest create() => NodeHeartbeatRequest._();
  static $pb.GeneratedMessage $_createMessage() => NodeHeartbeatRequest._();
  @$core.override
  NodeHeartbeatRequest createEmptyInstance() => NodeHeartbeatRequest._();
  @$core.pragma('dart2js:noInline')
  static NodeHeartbeatRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<NodeHeartbeatRequest>(
          NodeHeartbeatRequest.$_createMessage);
  static NodeHeartbeatRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get nodeId => $_getSZ(0);
  @$pb.TagNumber(1)
  set nodeId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNodeId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNodeId() => $_clearField(1);

  @$pb.TagNumber(2)
  $1.Struct get stats => $_getN(1);
  @$pb.TagNumber(2)
  set stats($1.Struct value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasStats() => $_has(1);
  @$pb.TagNumber(2)
  void clearStats() => $_clearField(2);
  @$pb.TagNumber(2)
  $1.Struct ensureStats() => $_ensure(1);
}

class NodeHeartbeatResponse extends $pb.GeneratedMessage {
  factory NodeHeartbeatResponse({
    $0.Timestamp? serverTime,
    $core.Iterable<$1.Struct>? pendingCommands,
  }) {
    final result = NodeHeartbeatResponse._();
    if (serverTime != null) result.serverTime = serverTime;
    if (pendingCommands != null) result.pendingCommands.addAll(pendingCommands);
    return result;
  }

  NodeHeartbeatResponse._();

  factory NodeHeartbeatResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NodeHeartbeatResponse()..mergeFromBuffer(data, registry);
  factory NodeHeartbeatResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NodeHeartbeatResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NodeHeartbeatResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: NodeHeartbeatResponse.$_createMessage)
    ..aOM<$0.Timestamp>(1, _omitFieldNames ? '' : 'serverTime',
        subBuilder: $0.Timestamp.$_createMessage)
    ..pPM<$1.Struct>(2, _omitFieldNames ? '' : 'pendingCommands',
        subBuilder: $1.Struct.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NodeHeartbeatResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NodeHeartbeatResponse copyWith(
          void Function(NodeHeartbeatResponse) updates) =>
      super.copyWith((message) => updates(message as NodeHeartbeatResponse))
          as NodeHeartbeatResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use NodeHeartbeatResponse() / NodeHeartbeatResponse.new instead')
  static NodeHeartbeatResponse create() => NodeHeartbeatResponse._();
  static $pb.GeneratedMessage $_createMessage() => NodeHeartbeatResponse._();
  @$core.override
  NodeHeartbeatResponse createEmptyInstance() => NodeHeartbeatResponse._();
  @$core.pragma('dart2js:noInline')
  static NodeHeartbeatResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<NodeHeartbeatResponse>(
          NodeHeartbeatResponse.$_createMessage);
  static NodeHeartbeatResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $0.Timestamp get serverTime => $_getN(0);
  @$pb.TagNumber(1)
  set serverTime($0.Timestamp value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasServerTime() => $_has(0);
  @$pb.TagNumber(1)
  void clearServerTime() => $_clearField(1);
  @$pb.TagNumber(1)
  $0.Timestamp ensureServerTime() => $_ensure(0);

  @$pb.TagNumber(2)
  $pb.PbList<$1.Struct> get pendingCommands => $_getList(1);
}

/// --- Operations ---
class PauseDomainRequest extends $pb.GeneratedMessage {
  factory PauseDomainRequest({
    $core.String? domainId,
    $core.String? reason,
  }) {
    final result = PauseDomainRequest._();
    if (domainId != null) result.domainId = domainId;
    if (reason != null) result.reason = reason;
    return result;
  }

  PauseDomainRequest._();

  factory PauseDomainRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PauseDomainRequest()..mergeFromBuffer(data, registry);
  factory PauseDomainRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PauseDomainRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PauseDomainRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: PauseDomainRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'domainId')
    ..aOS(2, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PauseDomainRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PauseDomainRequest copyWith(void Function(PauseDomainRequest) updates) =>
      super.copyWith((message) => updates(message as PauseDomainRequest))
          as PauseDomainRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PauseDomainRequest() / PauseDomainRequest.new instead')
  static PauseDomainRequest create() => PauseDomainRequest._();
  static $pb.GeneratedMessage $_createMessage() => PauseDomainRequest._();
  @$core.override
  PauseDomainRequest createEmptyInstance() => PauseDomainRequest._();
  @$core.pragma('dart2js:noInline')
  static PauseDomainRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PauseDomainRequest>(
          PauseDomainRequest.$_createMessage);
  static PauseDomainRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get domainId => $_getSZ(0);
  @$pb.TagNumber(1)
  set domainId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDomainId() => $_has(0);
  @$pb.TagNumber(1)
  void clearDomainId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get reason => $_getSZ(1);
  @$pb.TagNumber(2)
  set reason($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasReason() => $_has(1);
  @$pb.TagNumber(2)
  void clearReason() => $_clearField(2);
}

class PauseDomainResponse extends $pb.GeneratedMessage {
  factory PauseDomainResponse({
    SendingDomain? data,
  }) {
    final result = PauseDomainResponse._();
    if (data != null) result.data = data;
    return result;
  }

  PauseDomainResponse._();

  factory PauseDomainResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PauseDomainResponse()..mergeFromBuffer(data, registry);
  factory PauseDomainResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PauseDomainResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PauseDomainResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: PauseDomainResponse.$_createMessage)
    ..aOM<SendingDomain>(1, _omitFieldNames ? '' : 'data',
        subBuilder: SendingDomain.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PauseDomainResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PauseDomainResponse copyWith(void Function(PauseDomainResponse) updates) =>
      super.copyWith((message) => updates(message as PauseDomainResponse))
          as PauseDomainResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use PauseDomainResponse() / PauseDomainResponse.new instead')
  static PauseDomainResponse create() => PauseDomainResponse._();
  static $pb.GeneratedMessage $_createMessage() => PauseDomainResponse._();
  @$core.override
  PauseDomainResponse createEmptyInstance() => PauseDomainResponse._();
  @$core.pragma('dart2js:noInline')
  static PauseDomainResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PauseDomainResponse>(
          PauseDomainResponse.$_createMessage);
  static PauseDomainResponse? _defaultInstance;

  @$pb.TagNumber(1)
  SendingDomain get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(SendingDomain value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => $_clearField(1);
  @$pb.TagNumber(1)
  SendingDomain ensureData() => $_ensure(0);
}

class ResumeDomainRequest extends $pb.GeneratedMessage {
  factory ResumeDomainRequest({
    $core.String? domainId,
  }) {
    final result = ResumeDomainRequest._();
    if (domainId != null) result.domainId = domainId;
    return result;
  }

  ResumeDomainRequest._();

  factory ResumeDomainRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResumeDomainRequest()..mergeFromBuffer(data, registry);
  factory ResumeDomainRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResumeDomainRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ResumeDomainRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: ResumeDomainRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'domainId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResumeDomainRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResumeDomainRequest copyWith(void Function(ResumeDomainRequest) updates) =>
      super.copyWith((message) => updates(message as ResumeDomainRequest))
          as ResumeDomainRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ResumeDomainRequest() / ResumeDomainRequest.new instead')
  static ResumeDomainRequest create() => ResumeDomainRequest._();
  static $pb.GeneratedMessage $_createMessage() => ResumeDomainRequest._();
  @$core.override
  ResumeDomainRequest createEmptyInstance() => ResumeDomainRequest._();
  @$core.pragma('dart2js:noInline')
  static ResumeDomainRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ResumeDomainRequest>(
          ResumeDomainRequest.$_createMessage);
  static ResumeDomainRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get domainId => $_getSZ(0);
  @$pb.TagNumber(1)
  set domainId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDomainId() => $_has(0);
  @$pb.TagNumber(1)
  void clearDomainId() => $_clearField(1);
}

class ResumeDomainResponse extends $pb.GeneratedMessage {
  factory ResumeDomainResponse({
    SendingDomain? data,
  }) {
    final result = ResumeDomainResponse._();
    if (data != null) result.data = data;
    return result;
  }

  ResumeDomainResponse._();

  factory ResumeDomainResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResumeDomainResponse()..mergeFromBuffer(data, registry);
  factory ResumeDomainResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResumeDomainResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ResumeDomainResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: ResumeDomainResponse.$_createMessage)
    ..aOM<SendingDomain>(1, _omitFieldNames ? '' : 'data',
        subBuilder: SendingDomain.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResumeDomainResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResumeDomainResponse copyWith(void Function(ResumeDomainResponse) updates) =>
      super.copyWith((message) => updates(message as ResumeDomainResponse))
          as ResumeDomainResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ResumeDomainResponse() / ResumeDomainResponse.new instead')
  static ResumeDomainResponse create() => ResumeDomainResponse._();
  static $pb.GeneratedMessage $_createMessage() => ResumeDomainResponse._();
  @$core.override
  ResumeDomainResponse createEmptyInstance() => ResumeDomainResponse._();
  @$core.pragma('dart2js:noInline')
  static ResumeDomainResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ResumeDomainResponse>(
          ResumeDomainResponse.$_createMessage);
  static ResumeDomainResponse? _defaultInstance;

  @$pb.TagNumber(1)
  SendingDomain get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(SendingDomain value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => $_clearField(1);
  @$pb.TagNumber(1)
  SendingDomain ensureData() => $_ensure(0);
}

class PausePoolRequest extends $pb.GeneratedMessage {
  factory PausePoolRequest({
    $core.String? poolId,
    $core.String? reason,
  }) {
    final result = PausePoolRequest._();
    if (poolId != null) result.poolId = poolId;
    if (reason != null) result.reason = reason;
    return result;
  }

  PausePoolRequest._();

  factory PausePoolRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PausePoolRequest()..mergeFromBuffer(data, registry);
  factory PausePoolRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PausePoolRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PausePoolRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: PausePoolRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'poolId')
    ..aOS(2, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PausePoolRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PausePoolRequest copyWith(void Function(PausePoolRequest) updates) =>
      super.copyWith((message) => updates(message as PausePoolRequest))
          as PausePoolRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PausePoolRequest() / PausePoolRequest.new instead')
  static PausePoolRequest create() => PausePoolRequest._();
  static $pb.GeneratedMessage $_createMessage() => PausePoolRequest._();
  @$core.override
  PausePoolRequest createEmptyInstance() => PausePoolRequest._();
  @$core.pragma('dart2js:noInline')
  static PausePoolRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PausePoolRequest>(
          PausePoolRequest.$_createMessage);
  static PausePoolRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get poolId => $_getSZ(0);
  @$pb.TagNumber(1)
  set poolId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPoolId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPoolId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get reason => $_getSZ(1);
  @$pb.TagNumber(2)
  set reason($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasReason() => $_has(1);
  @$pb.TagNumber(2)
  void clearReason() => $_clearField(2);
}

class PausePoolResponse extends $pb.GeneratedMessage {
  factory PausePoolResponse({
    IPPool? data,
  }) {
    final result = PausePoolResponse._();
    if (data != null) result.data = data;
    return result;
  }

  PausePoolResponse._();

  factory PausePoolResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PausePoolResponse()..mergeFromBuffer(data, registry);
  factory PausePoolResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PausePoolResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PausePoolResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: PausePoolResponse.$_createMessage)
    ..aOM<IPPool>(1, _omitFieldNames ? '' : 'data',
        subBuilder: IPPool.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PausePoolResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PausePoolResponse copyWith(void Function(PausePoolResponse) updates) =>
      super.copyWith((message) => updates(message as PausePoolResponse))
          as PausePoolResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PausePoolResponse() / PausePoolResponse.new instead')
  static PausePoolResponse create() => PausePoolResponse._();
  static $pb.GeneratedMessage $_createMessage() => PausePoolResponse._();
  @$core.override
  PausePoolResponse createEmptyInstance() => PausePoolResponse._();
  @$core.pragma('dart2js:noInline')
  static PausePoolResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PausePoolResponse>(
          PausePoolResponse.$_createMessage);
  static PausePoolResponse? _defaultInstance;

  @$pb.TagNumber(1)
  IPPool get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(IPPool value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => $_clearField(1);
  @$pb.TagNumber(1)
  IPPool ensureData() => $_ensure(0);
}

class ResumePoolRequest extends $pb.GeneratedMessage {
  factory ResumePoolRequest({
    $core.String? poolId,
  }) {
    final result = ResumePoolRequest._();
    if (poolId != null) result.poolId = poolId;
    return result;
  }

  ResumePoolRequest._();

  factory ResumePoolRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResumePoolRequest()..mergeFromBuffer(data, registry);
  factory ResumePoolRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResumePoolRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ResumePoolRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: ResumePoolRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'poolId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResumePoolRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResumePoolRequest copyWith(void Function(ResumePoolRequest) updates) =>
      super.copyWith((message) => updates(message as ResumePoolRequest))
          as ResumePoolRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ResumePoolRequest() / ResumePoolRequest.new instead')
  static ResumePoolRequest create() => ResumePoolRequest._();
  static $pb.GeneratedMessage $_createMessage() => ResumePoolRequest._();
  @$core.override
  ResumePoolRequest createEmptyInstance() => ResumePoolRequest._();
  @$core.pragma('dart2js:noInline')
  static ResumePoolRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ResumePoolRequest>(
          ResumePoolRequest.$_createMessage);
  static ResumePoolRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get poolId => $_getSZ(0);
  @$pb.TagNumber(1)
  set poolId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPoolId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPoolId() => $_clearField(1);
}

class ResumePoolResponse extends $pb.GeneratedMessage {
  factory ResumePoolResponse({
    IPPool? data,
  }) {
    final result = ResumePoolResponse._();
    if (data != null) result.data = data;
    return result;
  }

  ResumePoolResponse._();

  factory ResumePoolResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResumePoolResponse()..mergeFromBuffer(data, registry);
  factory ResumePoolResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResumePoolResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ResumePoolResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: ResumePoolResponse.$_createMessage)
    ..aOM<IPPool>(1, _omitFieldNames ? '' : 'data',
        subBuilder: IPPool.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResumePoolResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResumePoolResponse copyWith(void Function(ResumePoolResponse) updates) =>
      super.copyWith((message) => updates(message as ResumePoolResponse))
          as ResumePoolResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ResumePoolResponse() / ResumePoolResponse.new instead')
  static ResumePoolResponse create() => ResumePoolResponse._();
  static $pb.GeneratedMessage $_createMessage() => ResumePoolResponse._();
  @$core.override
  ResumePoolResponse createEmptyInstance() => ResumePoolResponse._();
  @$core.pragma('dart2js:noInline')
  static ResumePoolResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ResumePoolResponse>(
          ResumePoolResponse.$_createMessage);
  static ResumePoolResponse? _defaultInstance;

  @$pb.TagNumber(1)
  IPPool get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(IPPool value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => $_clearField(1);
  @$pb.TagNumber(1)
  IPPool ensureData() => $_ensure(0);
}

/// --- Suppression ---
class CheckSuppressionRequest extends $pb.GeneratedMessage {
  factory CheckSuppressionRequest({
    $core.String? email,
  }) {
    final result = CheckSuppressionRequest._();
    if (email != null) result.email = email;
    return result;
  }

  CheckSuppressionRequest._();

  factory CheckSuppressionRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckSuppressionRequest()..mergeFromBuffer(data, registry);
  factory CheckSuppressionRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckSuppressionRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CheckSuppressionRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: CheckSuppressionRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'email')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckSuppressionRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckSuppressionRequest copyWith(
          void Function(CheckSuppressionRequest) updates) =>
      super.copyWith((message) => updates(message as CheckSuppressionRequest))
          as CheckSuppressionRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CheckSuppressionRequest() / CheckSuppressionRequest.new instead')
  static CheckSuppressionRequest create() => CheckSuppressionRequest._();
  static $pb.GeneratedMessage $_createMessage() => CheckSuppressionRequest._();
  @$core.override
  CheckSuppressionRequest createEmptyInstance() => CheckSuppressionRequest._();
  @$core.pragma('dart2js:noInline')
  static CheckSuppressionRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CheckSuppressionRequest>(
          CheckSuppressionRequest.$_createMessage);
  static CheckSuppressionRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get email => $_getSZ(0);
  @$pb.TagNumber(1)
  set email($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEmail() => $_has(0);
  @$pb.TagNumber(1)
  void clearEmail() => $_clearField(1);
}

class CheckSuppressionResponse extends $pb.GeneratedMessage {
  factory CheckSuppressionResponse({
    $core.bool? suppressed,
    $core.String? reason,
  }) {
    final result = CheckSuppressionResponse._();
    if (suppressed != null) result.suppressed = suppressed;
    if (reason != null) result.reason = reason;
    return result;
  }

  CheckSuppressionResponse._();

  factory CheckSuppressionResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckSuppressionResponse()..mergeFromBuffer(data, registry);
  factory CheckSuppressionResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckSuppressionResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CheckSuppressionResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: CheckSuppressionResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'suppressed')
    ..aOS(2, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckSuppressionResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckSuppressionResponse copyWith(
          void Function(CheckSuppressionResponse) updates) =>
      super.copyWith((message) => updates(message as CheckSuppressionResponse))
          as CheckSuppressionResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CheckSuppressionResponse() / CheckSuppressionResponse.new instead')
  static CheckSuppressionResponse create() => CheckSuppressionResponse._();
  static $pb.GeneratedMessage $_createMessage() => CheckSuppressionResponse._();
  @$core.override
  CheckSuppressionResponse createEmptyInstance() =>
      CheckSuppressionResponse._();
  @$core.pragma('dart2js:noInline')
  static CheckSuppressionResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CheckSuppressionResponse>(
          CheckSuppressionResponse.$_createMessage);
  static CheckSuppressionResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get suppressed => $_getBF(0);
  @$pb.TagNumber(1)
  set suppressed($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSuppressed() => $_has(0);
  @$pb.TagNumber(1)
  void clearSuppressed() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get reason => $_getSZ(1);
  @$pb.TagNumber(2)
  set reason($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasReason() => $_has(1);
  @$pb.TagNumber(2)
  void clearReason() => $_clearField(2);
}

/// --- Health ---
class GetDomainHealthRequest extends $pb.GeneratedMessage {
  factory GetDomainHealthRequest({
    $core.String? domainId,
  }) {
    final result = GetDomainHealthRequest._();
    if (domainId != null) result.domainId = domainId;
    return result;
  }

  GetDomainHealthRequest._();

  factory GetDomainHealthRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDomainHealthRequest()..mergeFromBuffer(data, registry);
  factory GetDomainHealthRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDomainHealthRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetDomainHealthRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: GetDomainHealthRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'domainId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDomainHealthRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDomainHealthRequest copyWith(
          void Function(GetDomainHealthRequest) updates) =>
      super.copyWith((message) => updates(message as GetDomainHealthRequest))
          as GetDomainHealthRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetDomainHealthRequest() / GetDomainHealthRequest.new instead')
  static GetDomainHealthRequest create() => GetDomainHealthRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetDomainHealthRequest._();
  @$core.override
  GetDomainHealthRequest createEmptyInstance() => GetDomainHealthRequest._();
  @$core.pragma('dart2js:noInline')
  static GetDomainHealthRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetDomainHealthRequest>(
          GetDomainHealthRequest.$_createMessage);
  static GetDomainHealthRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get domainId => $_getSZ(0);
  @$pb.TagNumber(1)
  set domainId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDomainId() => $_has(0);
  @$pb.TagNumber(1)
  void clearDomainId() => $_clearField(1);
}

class GetDomainHealthResponse extends $pb.GeneratedMessage {
  factory GetDomainHealthResponse({
    SendingDomain? domain,
    ReputationSnapshot? reputation,
    $core.Iterable<DKIMKey>? dkimKeys,
    $core.bool? spfValid,
    $core.bool? dmarcValid,
    $core.Iterable<$core.String>? warnings,
  }) {
    final result = GetDomainHealthResponse._();
    if (domain != null) result.domain = domain;
    if (reputation != null) result.reputation = reputation;
    if (dkimKeys != null) result.dkimKeys.addAll(dkimKeys);
    if (spfValid != null) result.spfValid = spfValid;
    if (dmarcValid != null) result.dmarcValid = dmarcValid;
    if (warnings != null) result.warnings.addAll(warnings);
    return result;
  }

  GetDomainHealthResponse._();

  factory GetDomainHealthResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDomainHealthResponse()..mergeFromBuffer(data, registry);
  factory GetDomainHealthResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDomainHealthResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetDomainHealthResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: GetDomainHealthResponse.$_createMessage)
    ..aOM<SendingDomain>(1, _omitFieldNames ? '' : 'domain',
        subBuilder: SendingDomain.$_createMessage)
    ..aOM<ReputationSnapshot>(2, _omitFieldNames ? '' : 'reputation',
        subBuilder: ReputationSnapshot.$_createMessage)
    ..pPM<DKIMKey>(3, _omitFieldNames ? '' : 'dkimKeys',
        subBuilder: DKIMKey.$_createMessage)
    ..aOB(4, _omitFieldNames ? '' : 'spfValid')
    ..aOB(5, _omitFieldNames ? '' : 'dmarcValid')
    ..pPS(6, _omitFieldNames ? '' : 'warnings')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDomainHealthResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDomainHealthResponse copyWith(
          void Function(GetDomainHealthResponse) updates) =>
      super.copyWith((message) => updates(message as GetDomainHealthResponse))
          as GetDomainHealthResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetDomainHealthResponse() / GetDomainHealthResponse.new instead')
  static GetDomainHealthResponse create() => GetDomainHealthResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetDomainHealthResponse._();
  @$core.override
  GetDomainHealthResponse createEmptyInstance() => GetDomainHealthResponse._();
  @$core.pragma('dart2js:noInline')
  static GetDomainHealthResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetDomainHealthResponse>(
          GetDomainHealthResponse.$_createMessage);
  static GetDomainHealthResponse? _defaultInstance;

  @$pb.TagNumber(1)
  SendingDomain get domain => $_getN(0);
  @$pb.TagNumber(1)
  set domain(SendingDomain value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasDomain() => $_has(0);
  @$pb.TagNumber(1)
  void clearDomain() => $_clearField(1);
  @$pb.TagNumber(1)
  SendingDomain ensureDomain() => $_ensure(0);

  @$pb.TagNumber(2)
  ReputationSnapshot get reputation => $_getN(1);
  @$pb.TagNumber(2)
  set reputation(ReputationSnapshot value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasReputation() => $_has(1);
  @$pb.TagNumber(2)
  void clearReputation() => $_clearField(2);
  @$pb.TagNumber(2)
  ReputationSnapshot ensureReputation() => $_ensure(1);

  @$pb.TagNumber(3)
  $pb.PbList<DKIMKey> get dkimKeys => $_getList(2);

  @$pb.TagNumber(4)
  $core.bool get spfValid => $_getBF(3);
  @$pb.TagNumber(4)
  set spfValid($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasSpfValid() => $_has(3);
  @$pb.TagNumber(4)
  void clearSpfValid() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get dmarcValid => $_getBF(4);
  @$pb.TagNumber(5)
  set dmarcValid($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasDmarcValid() => $_has(4);
  @$pb.TagNumber(5)
  void clearDmarcValid() => $_clearField(5);

  @$pb.TagNumber(6)
  $pb.PbList<$core.String> get warnings => $_getList(5);
}

class GetSystemHealthRequest extends $pb.GeneratedMessage {
  factory GetSystemHealthRequest() => GetSystemHealthRequest._();

  GetSystemHealthRequest._();

  factory GetSystemHealthRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetSystemHealthRequest()..mergeFromBuffer(data, registry);
  factory GetSystemHealthRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetSystemHealthRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetSystemHealthRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: GetSystemHealthRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSystemHealthRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSystemHealthRequest copyWith(
          void Function(GetSystemHealthRequest) updates) =>
      super.copyWith((message) => updates(message as GetSystemHealthRequest))
          as GetSystemHealthRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetSystemHealthRequest() / GetSystemHealthRequest.new instead')
  static GetSystemHealthRequest create() => GetSystemHealthRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetSystemHealthRequest._();
  @$core.override
  GetSystemHealthRequest createEmptyInstance() => GetSystemHealthRequest._();
  @$core.pragma('dart2js:noInline')
  static GetSystemHealthRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetSystemHealthRequest>(
          GetSystemHealthRequest.$_createMessage);
  static GetSystemHealthRequest? _defaultInstance;
}

class GetSystemHealthResponse extends $pb.GeneratedMessage {
  factory GetSystemHealthResponse({
    $core.int? totalDomains,
    $core.int? activeDomains,
    $core.int? suspendedDomains,
    $core.int? totalMtaNodes,
    $core.int? healthyMtaNodes,
    $core.int? totalIpAddresses,
    $core.int? warmingIpAddresses,
    $core.int? activePolicies,
    $core.Iterable<$core.String>? alerts,
  }) {
    final result = GetSystemHealthResponse._();
    if (totalDomains != null) result.totalDomains = totalDomains;
    if (activeDomains != null) result.activeDomains = activeDomains;
    if (suspendedDomains != null) result.suspendedDomains = suspendedDomains;
    if (totalMtaNodes != null) result.totalMtaNodes = totalMtaNodes;
    if (healthyMtaNodes != null) result.healthyMtaNodes = healthyMtaNodes;
    if (totalIpAddresses != null) result.totalIpAddresses = totalIpAddresses;
    if (warmingIpAddresses != null)
      result.warmingIpAddresses = warmingIpAddresses;
    if (activePolicies != null) result.activePolicies = activePolicies;
    if (alerts != null) result.alerts.addAll(alerts);
    return result;
  }

  GetSystemHealthResponse._();

  factory GetSystemHealthResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetSystemHealthResponse()..mergeFromBuffer(data, registry);
  factory GetSystemHealthResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetSystemHealthResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetSystemHealthResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: GetSystemHealthResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'totalDomains')
    ..aI(2, _omitFieldNames ? '' : 'activeDomains')
    ..aI(3, _omitFieldNames ? '' : 'suspendedDomains')
    ..aI(4, _omitFieldNames ? '' : 'totalMtaNodes')
    ..aI(5, _omitFieldNames ? '' : 'healthyMtaNodes')
    ..aI(6, _omitFieldNames ? '' : 'totalIpAddresses')
    ..aI(7, _omitFieldNames ? '' : 'warmingIpAddresses')
    ..aI(8, _omitFieldNames ? '' : 'activePolicies')
    ..pPS(9, _omitFieldNames ? '' : 'alerts')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSystemHealthResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSystemHealthResponse copyWith(
          void Function(GetSystemHealthResponse) updates) =>
      super.copyWith((message) => updates(message as GetSystemHealthResponse))
          as GetSystemHealthResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetSystemHealthResponse() / GetSystemHealthResponse.new instead')
  static GetSystemHealthResponse create() => GetSystemHealthResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetSystemHealthResponse._();
  @$core.override
  GetSystemHealthResponse createEmptyInstance() => GetSystemHealthResponse._();
  @$core.pragma('dart2js:noInline')
  static GetSystemHealthResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetSystemHealthResponse>(
          GetSystemHealthResponse.$_createMessage);
  static GetSystemHealthResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get totalDomains => $_getIZ(0);
  @$pb.TagNumber(1)
  set totalDomains($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTotalDomains() => $_has(0);
  @$pb.TagNumber(1)
  void clearTotalDomains() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get activeDomains => $_getIZ(1);
  @$pb.TagNumber(2)
  set activeDomains($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasActiveDomains() => $_has(1);
  @$pb.TagNumber(2)
  void clearActiveDomains() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get suspendedDomains => $_getIZ(2);
  @$pb.TagNumber(3)
  set suspendedDomains($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSuspendedDomains() => $_has(2);
  @$pb.TagNumber(3)
  void clearSuspendedDomains() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get totalMtaNodes => $_getIZ(3);
  @$pb.TagNumber(4)
  set totalMtaNodes($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTotalMtaNodes() => $_has(3);
  @$pb.TagNumber(4)
  void clearTotalMtaNodes() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get healthyMtaNodes => $_getIZ(4);
  @$pb.TagNumber(5)
  set healthyMtaNodes($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasHealthyMtaNodes() => $_has(4);
  @$pb.TagNumber(5)
  void clearHealthyMtaNodes() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get totalIpAddresses => $_getIZ(5);
  @$pb.TagNumber(6)
  set totalIpAddresses($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasTotalIpAddresses() => $_has(5);
  @$pb.TagNumber(6)
  void clearTotalIpAddresses() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get warmingIpAddresses => $_getIZ(6);
  @$pb.TagNumber(7)
  set warmingIpAddresses($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasWarmingIpAddresses() => $_has(6);
  @$pb.TagNumber(7)
  void clearWarmingIpAddresses() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.int get activePolicies => $_getIZ(7);
  @$pb.TagNumber(8)
  set activePolicies($core.int value) => $_setSignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasActivePolicies() => $_has(7);
  @$pb.TagNumber(8)
  void clearActivePolicies() => $_clearField(8);

  @$pb.TagNumber(9)
  $pb.PbList<$core.String> get alerts => $_getList(8);
}

class PolicyCheckRequest extends $pb.GeneratedMessage {
  factory PolicyCheckRequest({
    $core.String? sender,
    $core.String? recipient,
    $core.String? clientAddress,
    $core.String? saslUsername,
    $core.String? queueId,
  }) {
    final result = PolicyCheckRequest._();
    if (sender != null) result.sender = sender;
    if (recipient != null) result.recipient = recipient;
    if (clientAddress != null) result.clientAddress = clientAddress;
    if (saslUsername != null) result.saslUsername = saslUsername;
    if (queueId != null) result.queueId = queueId;
    return result;
  }

  PolicyCheckRequest._();

  factory PolicyCheckRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PolicyCheckRequest()..mergeFromBuffer(data, registry);
  factory PolicyCheckRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PolicyCheckRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PolicyCheckRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: PolicyCheckRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'sender')
    ..aOS(2, _omitFieldNames ? '' : 'recipient')
    ..aOS(3, _omitFieldNames ? '' : 'clientAddress')
    ..aOS(4, _omitFieldNames ? '' : 'saslUsername')
    ..aOS(5, _omitFieldNames ? '' : 'queueId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PolicyCheckRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PolicyCheckRequest copyWith(void Function(PolicyCheckRequest) updates) =>
      super.copyWith((message) => updates(message as PolicyCheckRequest))
          as PolicyCheckRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PolicyCheckRequest() / PolicyCheckRequest.new instead')
  static PolicyCheckRequest create() => PolicyCheckRequest._();
  static $pb.GeneratedMessage $_createMessage() => PolicyCheckRequest._();
  @$core.override
  PolicyCheckRequest createEmptyInstance() => PolicyCheckRequest._();
  @$core.pragma('dart2js:noInline')
  static PolicyCheckRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PolicyCheckRequest>(
          PolicyCheckRequest.$_createMessage);
  static PolicyCheckRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get sender => $_getSZ(0);
  @$pb.TagNumber(1)
  set sender($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSender() => $_has(0);
  @$pb.TagNumber(1)
  void clearSender() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get recipient => $_getSZ(1);
  @$pb.TagNumber(2)
  set recipient($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRecipient() => $_has(1);
  @$pb.TagNumber(2)
  void clearRecipient() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get clientAddress => $_getSZ(2);
  @$pb.TagNumber(3)
  set clientAddress($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasClientAddress() => $_has(2);
  @$pb.TagNumber(3)
  void clearClientAddress() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get saslUsername => $_getSZ(3);
  @$pb.TagNumber(4)
  set saslUsername($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasSaslUsername() => $_has(3);
  @$pb.TagNumber(4)
  void clearSaslUsername() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get queueId => $_getSZ(4);
  @$pb.TagNumber(5)
  set queueId($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasQueueId() => $_has(4);
  @$pb.TagNumber(5)
  void clearQueueId() => $_clearField(5);
}

class PolicyCheckResponse extends $pb.GeneratedMessage {
  factory PolicyCheckResponse({
    $core.String? action,
    $core.String? reason,
  }) {
    final result = PolicyCheckResponse._();
    if (action != null) result.action = action;
    if (reason != null) result.reason = reason;
    return result;
  }

  PolicyCheckResponse._();

  factory PolicyCheckResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PolicyCheckResponse()..mergeFromBuffer(data, registry);
  factory PolicyCheckResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PolicyCheckResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PolicyCheckResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: PolicyCheckResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'action')
    ..aOS(2, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PolicyCheckResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PolicyCheckResponse copyWith(void Function(PolicyCheckResponse) updates) =>
      super.copyWith((message) => updates(message as PolicyCheckResponse))
          as PolicyCheckResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use PolicyCheckResponse() / PolicyCheckResponse.new instead')
  static PolicyCheckResponse create() => PolicyCheckResponse._();
  static $pb.GeneratedMessage $_createMessage() => PolicyCheckResponse._();
  @$core.override
  PolicyCheckResponse createEmptyInstance() => PolicyCheckResponse._();
  @$core.pragma('dart2js:noInline')
  static PolicyCheckResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PolicyCheckResponse>(
          PolicyCheckResponse.$_createMessage);
  static PolicyCheckResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get action => $_getSZ(0);
  @$pb.TagNumber(1)
  set action($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAction() => $_has(0);
  @$pb.TagNumber(1)
  void clearAction() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get reason => $_getSZ(1);
  @$pb.TagNumber(2)
  set reason($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasReason() => $_has(1);
  @$pb.TagNumber(2)
  void clearReason() => $_clearField(2);
}

class ReportDeliveryRequest extends $pb.GeneratedMessage {
  factory ReportDeliveryRequest({
    $core.Iterable<DeliveryEvent>? events,
  }) {
    final result = ReportDeliveryRequest._();
    if (events != null) result.events.addAll(events);
    return result;
  }

  ReportDeliveryRequest._();

  factory ReportDeliveryRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReportDeliveryRequest()..mergeFromBuffer(data, registry);
  factory ReportDeliveryRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReportDeliveryRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReportDeliveryRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: ReportDeliveryRequest.$_createMessage)
    ..pPM<DeliveryEvent>(1, _omitFieldNames ? '' : 'events',
        subBuilder: DeliveryEvent.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReportDeliveryRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReportDeliveryRequest copyWith(
          void Function(ReportDeliveryRequest) updates) =>
      super.copyWith((message) => updates(message as ReportDeliveryRequest))
          as ReportDeliveryRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ReportDeliveryRequest() / ReportDeliveryRequest.new instead')
  static ReportDeliveryRequest create() => ReportDeliveryRequest._();
  static $pb.GeneratedMessage $_createMessage() => ReportDeliveryRequest._();
  @$core.override
  ReportDeliveryRequest createEmptyInstance() => ReportDeliveryRequest._();
  @$core.pragma('dart2js:noInline')
  static ReportDeliveryRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ReportDeliveryRequest>(
          ReportDeliveryRequest.$_createMessage);
  static ReportDeliveryRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<DeliveryEvent> get events => $_getList(0);
}

class ReportDeliveryResponse extends $pb.GeneratedMessage {
  factory ReportDeliveryResponse({
    $core.int? accepted,
  }) {
    final result = ReportDeliveryResponse._();
    if (accepted != null) result.accepted = accepted;
    return result;
  }

  ReportDeliveryResponse._();

  factory ReportDeliveryResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReportDeliveryResponse()..mergeFromBuffer(data, registry);
  factory ReportDeliveryResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReportDeliveryResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReportDeliveryResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: ReportDeliveryResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'accepted')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReportDeliveryResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReportDeliveryResponse copyWith(
          void Function(ReportDeliveryResponse) updates) =>
      super.copyWith((message) => updates(message as ReportDeliveryResponse))
          as ReportDeliveryResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ReportDeliveryResponse() / ReportDeliveryResponse.new instead')
  static ReportDeliveryResponse create() => ReportDeliveryResponse._();
  static $pb.GeneratedMessage $_createMessage() => ReportDeliveryResponse._();
  @$core.override
  ReportDeliveryResponse createEmptyInstance() => ReportDeliveryResponse._();
  @$core.pragma('dart2js:noInline')
  static ReportDeliveryResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ReportDeliveryResponse>(
          ReportDeliveryResponse.$_createMessage);
  static ReportDeliveryResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get accepted => $_getIZ(0);
  @$pb.TagNumber(1)
  set accepted($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAccepted() => $_has(0);
  @$pb.TagNumber(1)
  void clearAccepted() => $_clearField(1);
}

class GetRoutingRequest extends $pb.GeneratedMessage {
  factory GetRoutingRequest({
    $core.String? senderDomain,
    $core.String? recipientDomain,
  }) {
    final result = GetRoutingRequest._();
    if (senderDomain != null) result.senderDomain = senderDomain;
    if (recipientDomain != null) result.recipientDomain = recipientDomain;
    return result;
  }

  GetRoutingRequest._();

  factory GetRoutingRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetRoutingRequest()..mergeFromBuffer(data, registry);
  factory GetRoutingRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetRoutingRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetRoutingRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: GetRoutingRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'senderDomain')
    ..aOS(2, _omitFieldNames ? '' : 'recipientDomain')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetRoutingRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetRoutingRequest copyWith(void Function(GetRoutingRequest) updates) =>
      super.copyWith((message) => updates(message as GetRoutingRequest))
          as GetRoutingRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetRoutingRequest() / GetRoutingRequest.new instead')
  static GetRoutingRequest create() => GetRoutingRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetRoutingRequest._();
  @$core.override
  GetRoutingRequest createEmptyInstance() => GetRoutingRequest._();
  @$core.pragma('dart2js:noInline')
  static GetRoutingRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetRoutingRequest>(
          GetRoutingRequest.$_createMessage);
  static GetRoutingRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get senderDomain => $_getSZ(0);
  @$pb.TagNumber(1)
  set senderDomain($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSenderDomain() => $_has(0);
  @$pb.TagNumber(1)
  void clearSenderDomain() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get recipientDomain => $_getSZ(1);
  @$pb.TagNumber(2)
  set recipientDomain($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRecipientDomain() => $_has(1);
  @$pb.TagNumber(2)
  void clearRecipientDomain() => $_clearField(2);
}

class GetRoutingResponse extends $pb.GeneratedMessage {
  factory GetRoutingResponse({
    $core.String? transport,
    $core.String? poolId,
  }) {
    final result = GetRoutingResponse._();
    if (transport != null) result.transport = transport;
    if (poolId != null) result.poolId = poolId;
    return result;
  }

  GetRoutingResponse._();

  factory GetRoutingResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetRoutingResponse()..mergeFromBuffer(data, registry);
  factory GetRoutingResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetRoutingResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetRoutingResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: GetRoutingResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'transport')
    ..aOS(2, _omitFieldNames ? '' : 'poolId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetRoutingResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetRoutingResponse copyWith(void Function(GetRoutingResponse) updates) =>
      super.copyWith((message) => updates(message as GetRoutingResponse))
          as GetRoutingResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetRoutingResponse() / GetRoutingResponse.new instead')
  static GetRoutingResponse create() => GetRoutingResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetRoutingResponse._();
  @$core.override
  GetRoutingResponse createEmptyInstance() => GetRoutingResponse._();
  @$core.pragma('dart2js:noInline')
  static GetRoutingResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetRoutingResponse>(
          GetRoutingResponse.$_createMessage);
  static GetRoutingResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get transport => $_getSZ(0);
  @$pb.TagNumber(1)
  set transport($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTransport() => $_has(0);
  @$pb.TagNumber(1)
  void clearTransport() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get poolId => $_getSZ(1);
  @$pb.TagNumber(2)
  set poolId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPoolId() => $_has(1);
  @$pb.TagNumber(2)
  void clearPoolId() => $_clearField(2);
}

class AgentCommand extends $pb.GeneratedMessage {
  factory AgentCommand({
    $core.String? type,
    $1.Struct? params,
  }) {
    final result = AgentCommand._();
    if (type != null) result.type = type;
    if (params != null) result.params = params;
    return result;
  }

  AgentCommand._();

  factory AgentCommand.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AgentCommand()..mergeFromBuffer(data, registry);
  factory AgentCommand.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AgentCommand()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AgentCommand',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'),
      createEmptyInstance: AgentCommand.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'type')
    ..aOM<$1.Struct>(2, _omitFieldNames ? '' : 'params',
        subBuilder: $1.Struct.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AgentCommand clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AgentCommand copyWith(void Function(AgentCommand) updates) =>
      super.copyWith((message) => updates(message as AgentCommand))
          as AgentCommand;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AgentCommand() / AgentCommand.new instead')
  static AgentCommand create() => AgentCommand._();
  static $pb.GeneratedMessage $_createMessage() => AgentCommand._();
  @$core.override
  AgentCommand createEmptyInstance() => AgentCommand._();
  @$core.pragma('dart2js:noInline')
  static AgentCommand getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<AgentCommand>(
          AgentCommand.$_createMessage);
  static AgentCommand? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get type => $_getSZ(0);
  @$pb.TagNumber(1)
  set type($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasType() => $_has(0);
  @$pb.TagNumber(1)
  void clearType() => $_clearField(1);

  @$pb.TagNumber(2)
  $1.Struct get params => $_getN(1);
  @$pb.TagNumber(2)
  set params($1.Struct value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasParams() => $_has(1);
  @$pb.TagNumber(2)
  void clearParams() => $_clearField(2);
  @$pb.TagNumber(2)
  $1.Struct ensureParams() => $_ensure(1);
}

class DeliverabilityServiceApi {
  final $pb.RpcClient _client;

  DeliverabilityServiceApi(this._client);

  /// Domain Management
  $async.Future<CreateDomainResponse> createDomain(
          $pb.ClientContext? ctx, CreateDomainRequest request) =>
      _client.invoke<CreateDomainResponse>(ctx, 'DeliverabilityService',
          'CreateDomain', request, CreateDomainResponse());
  $async.Future<GetDomainResponse> getDomain(
          $pb.ClientContext? ctx, GetDomainRequest request) =>
      _client.invoke<GetDomainResponse>(ctx, 'DeliverabilityService',
          'GetDomain', request, GetDomainResponse());
  $async.Future<ListDomainsResponse> listDomains(
          $pb.ClientContext? ctx, ListDomainsRequest request) =>
      _client.invoke<ListDomainsResponse>(ctx, 'DeliverabilityService',
          'ListDomains', request, ListDomainsResponse());
  $async.Future<VerifyDomainResponse> verifyDomain(
          $pb.ClientContext? ctx, VerifyDomainRequest request) =>
      _client.invoke<VerifyDomainResponse>(ctx, 'DeliverabilityService',
          'VerifyDomain', request, VerifyDomainResponse());
  $async.Future<DeleteDomainResponse> deleteDomain(
          $pb.ClientContext? ctx, DeleteDomainRequest request) =>
      _client.invoke<DeleteDomainResponse>(ctx, 'DeliverabilityService',
          'DeleteDomain', request, DeleteDomainResponse());

  /// DKIM
  $async.Future<RotateDKIMResponse> rotateDKIM(
          $pb.ClientContext? ctx, RotateDKIMRequest request) =>
      _client.invoke<RotateDKIMResponse>(ctx, 'DeliverabilityService',
          'RotateDKIM', request, RotateDKIMResponse());
  $async.Future<ListDKIMKeysResponse> listDKIMKeys(
          $pb.ClientContext? ctx, ListDKIMKeysRequest request) =>
      _client.invoke<ListDKIMKeysResponse>(ctx, 'DeliverabilityService',
          'ListDKIMKeys', request, ListDKIMKeysResponse());

  /// IP Pools
  $async.Future<CreateIPPoolResponse> createIPPool(
          $pb.ClientContext? ctx, CreateIPPoolRequest request) =>
      _client.invoke<CreateIPPoolResponse>(ctx, 'DeliverabilityService',
          'CreateIPPool', request, CreateIPPoolResponse());
  $async.Future<GetIPPoolResponse> getIPPool(
          $pb.ClientContext? ctx, GetIPPoolRequest request) =>
      _client.invoke<GetIPPoolResponse>(ctx, 'DeliverabilityService',
          'GetIPPool', request, GetIPPoolResponse());
  $async.Future<ListIPPoolsResponse> listIPPools(
          $pb.ClientContext? ctx, ListIPPoolsRequest request) =>
      _client.invoke<ListIPPoolsResponse>(ctx, 'DeliverabilityService',
          'ListIPPools', request, ListIPPoolsResponse());
  $async.Future<AddIPToPoolResponse> addIPToPool(
          $pb.ClientContext? ctx, AddIPToPoolRequest request) =>
      _client.invoke<AddIPToPoolResponse>(ctx, 'DeliverabilityService',
          'AddIPToPool', request, AddIPToPoolResponse());
  $async.Future<RemoveIPFromPoolResponse> removeIPFromPool(
          $pb.ClientContext? ctx, RemoveIPFromPoolRequest request) =>
      _client.invoke<RemoveIPFromPoolResponse>(ctx, 'DeliverabilityService',
          'RemoveIPFromPool', request, RemoveIPFromPoolResponse());

  /// Warmup
  $async.Future<CreateWarmupPlanResponse> createWarmupPlan(
          $pb.ClientContext? ctx, CreateWarmupPlanRequest request) =>
      _client.invoke<CreateWarmupPlanResponse>(ctx, 'DeliverabilityService',
          'CreateWarmupPlan', request, CreateWarmupPlanResponse());
  $async.Future<GetWarmupPlanResponse> getWarmupPlan(
          $pb.ClientContext? ctx, GetWarmupPlanRequest request) =>
      _client.invoke<GetWarmupPlanResponse>(ctx, 'DeliverabilityService',
          'GetWarmupPlan', request, GetWarmupPlanResponse());
  $async.Future<PauseWarmupResponse> pauseWarmup(
          $pb.ClientContext? ctx, PauseWarmupRequest request) =>
      _client.invoke<PauseWarmupResponse>(ctx, 'DeliverabilityService',
          'PauseWarmup', request, PauseWarmupResponse());
  $async.Future<ResumeWarmupResponse> resumeWarmup(
          $pb.ClientContext? ctx, ResumeWarmupRequest request) =>
      _client.invoke<ResumeWarmupResponse>(ctx, 'DeliverabilityService',
          'ResumeWarmup', request, ResumeWarmupResponse());

  /// Policies
  $async.Future<CreatePolicyResponse> createPolicy(
          $pb.ClientContext? ctx, CreatePolicyRequest request) =>
      _client.invoke<CreatePolicyResponse>(ctx, 'DeliverabilityService',
          'CreatePolicy', request, CreatePolicyResponse());
  $async.Future<UpdatePolicyResponse> updatePolicy(
          $pb.ClientContext? ctx, UpdatePolicyRequest request) =>
      _client.invoke<UpdatePolicyResponse>(ctx, 'DeliverabilityService',
          'UpdatePolicy', request, UpdatePolicyResponse());
  $async.Future<ListPoliciesResponse> listPolicies(
          $pb.ClientContext? ctx, ListPoliciesRequest request) =>
      _client.invoke<ListPoliciesResponse>(ctx, 'DeliverabilityService',
          'ListPolicies', request, ListPoliciesResponse());
  $async.Future<DeletePolicyResponse> deletePolicy(
          $pb.ClientContext? ctx, DeletePolicyRequest request) =>
      _client.invoke<DeletePolicyResponse>(ctx, 'DeliverabilityService',
          'DeletePolicy', request, DeletePolicyResponse());

  /// Reputation
  $async.Future<GetReputationResponse> getReputation(
          $pb.ClientContext? ctx, GetReputationRequest request) =>
      _client.invoke<GetReputationResponse>(ctx, 'DeliverabilityService',
          'GetReputation', request, GetReputationResponse());
  $async.Future<GetReputationHistoryResponse> getReputationHistory(
          $pb.ClientContext? ctx, GetReputationHistoryRequest request) =>
      _client.invoke<GetReputationHistoryResponse>(ctx, 'DeliverabilityService',
          'GetReputationHistory', request, GetReputationHistoryResponse());

  /// MTA Nodes
  $async.Future<RegisterNodeResponse> registerNode(
          $pb.ClientContext? ctx, RegisterNodeRequest request) =>
      _client.invoke<RegisterNodeResponse>(ctx, 'DeliverabilityService',
          'RegisterNode', request, RegisterNodeResponse());
  $async.Future<ListNodesResponse> listNodes(
          $pb.ClientContext? ctx, ListNodesRequest request) =>
      _client.invoke<ListNodesResponse>(ctx, 'DeliverabilityService',
          'ListNodes', request, ListNodesResponse());
  $async.Future<NodeHeartbeatResponse> nodeHeartbeat(
          $pb.ClientContext? ctx, NodeHeartbeatRequest request) =>
      _client.invoke<NodeHeartbeatResponse>(ctx, 'DeliverabilityService',
          'NodeHeartbeat', request, NodeHeartbeatResponse());

  /// Operations
  $async.Future<PauseDomainResponse> pauseDomain(
          $pb.ClientContext? ctx, PauseDomainRequest request) =>
      _client.invoke<PauseDomainResponse>(ctx, 'DeliverabilityService',
          'PauseDomain', request, PauseDomainResponse());
  $async.Future<ResumeDomainResponse> resumeDomain(
          $pb.ClientContext? ctx, ResumeDomainRequest request) =>
      _client.invoke<ResumeDomainResponse>(ctx, 'DeliverabilityService',
          'ResumeDomain', request, ResumeDomainResponse());
  $async.Future<PausePoolResponse> pausePool(
          $pb.ClientContext? ctx, PausePoolRequest request) =>
      _client.invoke<PausePoolResponse>(ctx, 'DeliverabilityService',
          'PausePool', request, PausePoolResponse());
  $async.Future<ResumePoolResponse> resumePool(
          $pb.ClientContext? ctx, ResumePoolRequest request) =>
      _client.invoke<ResumePoolResponse>(ctx, 'DeliverabilityService',
          'ResumePool', request, ResumePoolResponse());

  /// Suppression
  $async.Future<CheckSuppressionResponse> checkSuppression(
          $pb.ClientContext? ctx, CheckSuppressionRequest request) =>
      _client.invoke<CheckSuppressionResponse>(ctx, 'DeliverabilityService',
          'CheckSuppression', request, CheckSuppressionResponse());

  /// Health
  $async.Future<GetDomainHealthResponse> getDomainHealth(
          $pb.ClientContext? ctx, GetDomainHealthRequest request) =>
      _client.invoke<GetDomainHealthResponse>(ctx, 'DeliverabilityService',
          'GetDomainHealth', request, GetDomainHealthResponse());
  $async.Future<GetSystemHealthResponse> getSystemHealth(
          $pb.ClientContext? ctx, GetSystemHealthRequest request) =>
      _client.invoke<GetSystemHealthResponse>(ctx, 'DeliverabilityService',
          'GetSystemHealth', request, GetSystemHealthResponse());
}

class AgentServiceApi {
  final $pb.RpcClient _client;

  AgentServiceApi(this._client);

  $async.Future<PolicyCheckResponse> policyCheck(
          $pb.ClientContext? ctx, PolicyCheckRequest request) =>
      _client.invoke<PolicyCheckResponse>(
          ctx, 'AgentService', 'PolicyCheck', request, PolicyCheckResponse());
  $async.Future<ReportDeliveryResponse> reportDelivery(
          $pb.ClientContext? ctx, ReportDeliveryRequest request) =>
      _client.invoke<ReportDeliveryResponse>(ctx, 'AgentService',
          'ReportDelivery', request, ReportDeliveryResponse());
  $async.Future<GetRoutingResponse> getRouting(
          $pb.ClientContext? ctx, GetRoutingRequest request) =>
      _client.invoke<GetRoutingResponse>(
          ctx, 'AgentService', 'GetRouting', request, GetRoutingResponse());
  $async.Future<NodeHeartbeatResponse> heartbeat(
          $pb.ClientContext? ctx, NodeHeartbeatRequest request) =>
      _client.invoke<NodeHeartbeatResponse>(
          ctx, 'AgentService', 'Heartbeat', request, NodeHeartbeatResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
