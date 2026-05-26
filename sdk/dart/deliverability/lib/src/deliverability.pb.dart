//
//  Generated code. Do not modify.
//  source: deliverability.proto
//
// @dart = 2.12

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_final_fields
// ignore_for_file: unnecessary_import, unnecessary_this, unused_import

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'deliverability.pbenum.dart';
import 'google/protobuf/struct.pb.dart' as $4;
import 'google/protobuf/timestamp.pb.dart' as $2;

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
    $2.Timestamp? createdAt,
    $2.Timestamp? modifiedAt,
    $4.Struct? extras,
  }) {
    final $result = create();
    if (id != null) {
      $result.id = id;
    }
    if (tenantId != null) {
      $result.tenantId = tenantId;
    }
    if (domain != null) {
      $result.domain = domain;
    }
    if (state != null) {
      $result.state = state;
    }
    if (spfRecord != null) {
      $result.spfRecord = spfRecord;
    }
    if (spfLookupCount != null) {
      $result.spfLookupCount = spfLookupCount;
    }
    if (spfVerified != null) {
      $result.spfVerified = spfVerified;
    }
    if (dmarcPolicy != null) {
      $result.dmarcPolicy = dmarcPolicy;
    }
    if (dmarcPct != null) {
      $result.dmarcPct = dmarcPct;
    }
    if (dmarcRua != null) {
      $result.dmarcRua = dmarcRua;
    }
    if (dmarcVerified != null) {
      $result.dmarcVerified = dmarcVerified;
    }
    if (dkimVerified != null) {
      $result.dkimVerified = dkimVerified;
    }
    if (healthScore != null) {
      $result.healthScore = healthScore;
    }
    if (reputationBand != null) {
      $result.reputationBand = reputationBand;
    }
    if (createdAt != null) {
      $result.createdAt = createdAt;
    }
    if (modifiedAt != null) {
      $result.modifiedAt = modifiedAt;
    }
    if (extras != null) {
      $result.extras = extras;
    }
    return $result;
  }
  SendingDomain._() : super();
  factory SendingDomain.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory SendingDomain.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'SendingDomain', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'tenantId')
    ..aOS(3, _omitFieldNames ? '' : 'domain')
    ..e<DomainState>(4, _omitFieldNames ? '' : 'state', $pb.PbFieldType.OE, defaultOrMaker: DomainState.DOMAIN_STATE_UNSPECIFIED, valueOf: DomainState.valueOf, enumValues: DomainState.values)
    ..aOS(10, _omitFieldNames ? '' : 'spfRecord')
    ..a<$core.int>(11, _omitFieldNames ? '' : 'spfLookupCount', $pb.PbFieldType.O3)
    ..aOB(12, _omitFieldNames ? '' : 'spfVerified')
    ..aOS(20, _omitFieldNames ? '' : 'dmarcPolicy')
    ..a<$core.int>(21, _omitFieldNames ? '' : 'dmarcPct', $pb.PbFieldType.O3)
    ..aOS(22, _omitFieldNames ? '' : 'dmarcRua')
    ..aOB(23, _omitFieldNames ? '' : 'dmarcVerified')
    ..aOB(30, _omitFieldNames ? '' : 'dkimVerified')
    ..a<$core.double>(40, _omitFieldNames ? '' : 'healthScore', $pb.PbFieldType.OF)
    ..e<ReputationBand>(41, _omitFieldNames ? '' : 'reputationBand', $pb.PbFieldType.OE, defaultOrMaker: ReputationBand.REPUTATION_BAND_UNSPECIFIED, valueOf: ReputationBand.valueOf, enumValues: ReputationBand.values)
    ..aOM<$2.Timestamp>(90, _omitFieldNames ? '' : 'createdAt', subBuilder: $2.Timestamp.create)
    ..aOM<$2.Timestamp>(91, _omitFieldNames ? '' : 'modifiedAt', subBuilder: $2.Timestamp.create)
    ..aOM<$4.Struct>(100, _omitFieldNames ? '' : 'extras', subBuilder: $4.Struct.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  SendingDomain clone() => SendingDomain()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  SendingDomain copyWith(void Function(SendingDomain) updates) => super.copyWith((message) => updates(message as SendingDomain)) as SendingDomain;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SendingDomain create() => SendingDomain._();
  SendingDomain createEmptyInstance() => create();
  static $pb.PbList<SendingDomain> createRepeated() => $pb.PbList<SendingDomain>();
  @$core.pragma('dart2js:noInline')
  static SendingDomain getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SendingDomain>(create);
  static SendingDomain? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => clearField(1);

  @$pb.TagNumber(2)
  $core.String get tenantId => $_getSZ(1);
  @$pb.TagNumber(2)
  set tenantId($core.String v) { $_setString(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasTenantId() => $_has(1);
  @$pb.TagNumber(2)
  void clearTenantId() => clearField(2);

  @$pb.TagNumber(3)
  $core.String get domain => $_getSZ(2);
  @$pb.TagNumber(3)
  set domain($core.String v) { $_setString(2, v); }
  @$pb.TagNumber(3)
  $core.bool hasDomain() => $_has(2);
  @$pb.TagNumber(3)
  void clearDomain() => clearField(3);

  @$pb.TagNumber(4)
  DomainState get state => $_getN(3);
  @$pb.TagNumber(4)
  set state(DomainState v) { setField(4, v); }
  @$pb.TagNumber(4)
  $core.bool hasState() => $_has(3);
  @$pb.TagNumber(4)
  void clearState() => clearField(4);

  /// SPF
  @$pb.TagNumber(10)
  $core.String get spfRecord => $_getSZ(4);
  @$pb.TagNumber(10)
  set spfRecord($core.String v) { $_setString(4, v); }
  @$pb.TagNumber(10)
  $core.bool hasSpfRecord() => $_has(4);
  @$pb.TagNumber(10)
  void clearSpfRecord() => clearField(10);

  @$pb.TagNumber(11)
  $core.int get spfLookupCount => $_getIZ(5);
  @$pb.TagNumber(11)
  set spfLookupCount($core.int v) { $_setSignedInt32(5, v); }
  @$pb.TagNumber(11)
  $core.bool hasSpfLookupCount() => $_has(5);
  @$pb.TagNumber(11)
  void clearSpfLookupCount() => clearField(11);

  @$pb.TagNumber(12)
  $core.bool get spfVerified => $_getBF(6);
  @$pb.TagNumber(12)
  set spfVerified($core.bool v) { $_setBool(6, v); }
  @$pb.TagNumber(12)
  $core.bool hasSpfVerified() => $_has(6);
  @$pb.TagNumber(12)
  void clearSpfVerified() => clearField(12);

  /// DMARC
  @$pb.TagNumber(20)
  $core.String get dmarcPolicy => $_getSZ(7);
  @$pb.TagNumber(20)
  set dmarcPolicy($core.String v) { $_setString(7, v); }
  @$pb.TagNumber(20)
  $core.bool hasDmarcPolicy() => $_has(7);
  @$pb.TagNumber(20)
  void clearDmarcPolicy() => clearField(20);

  @$pb.TagNumber(21)
  $core.int get dmarcPct => $_getIZ(8);
  @$pb.TagNumber(21)
  set dmarcPct($core.int v) { $_setSignedInt32(8, v); }
  @$pb.TagNumber(21)
  $core.bool hasDmarcPct() => $_has(8);
  @$pb.TagNumber(21)
  void clearDmarcPct() => clearField(21);

  @$pb.TagNumber(22)
  $core.String get dmarcRua => $_getSZ(9);
  @$pb.TagNumber(22)
  set dmarcRua($core.String v) { $_setString(9, v); }
  @$pb.TagNumber(22)
  $core.bool hasDmarcRua() => $_has(9);
  @$pb.TagNumber(22)
  void clearDmarcRua() => clearField(22);

  @$pb.TagNumber(23)
  $core.bool get dmarcVerified => $_getBF(10);
  @$pb.TagNumber(23)
  set dmarcVerified($core.bool v) { $_setBool(10, v); }
  @$pb.TagNumber(23)
  $core.bool hasDmarcVerified() => $_has(10);
  @$pb.TagNumber(23)
  void clearDmarcVerified() => clearField(23);

  /// DKIM
  @$pb.TagNumber(30)
  $core.bool get dkimVerified => $_getBF(11);
  @$pb.TagNumber(30)
  set dkimVerified($core.bool v) { $_setBool(11, v); }
  @$pb.TagNumber(30)
  $core.bool hasDkimVerified() => $_has(11);
  @$pb.TagNumber(30)
  void clearDkimVerified() => clearField(30);

  /// Health
  @$pb.TagNumber(40)
  $core.double get healthScore => $_getN(12);
  @$pb.TagNumber(40)
  set healthScore($core.double v) { $_setFloat(12, v); }
  @$pb.TagNumber(40)
  $core.bool hasHealthScore() => $_has(12);
  @$pb.TagNumber(40)
  void clearHealthScore() => clearField(40);

  @$pb.TagNumber(41)
  ReputationBand get reputationBand => $_getN(13);
  @$pb.TagNumber(41)
  set reputationBand(ReputationBand v) { setField(41, v); }
  @$pb.TagNumber(41)
  $core.bool hasReputationBand() => $_has(13);
  @$pb.TagNumber(41)
  void clearReputationBand() => clearField(41);

  @$pb.TagNumber(90)
  $2.Timestamp get createdAt => $_getN(14);
  @$pb.TagNumber(90)
  set createdAt($2.Timestamp v) { setField(90, v); }
  @$pb.TagNumber(90)
  $core.bool hasCreatedAt() => $_has(14);
  @$pb.TagNumber(90)
  void clearCreatedAt() => clearField(90);
  @$pb.TagNumber(90)
  $2.Timestamp ensureCreatedAt() => $_ensure(14);

  @$pb.TagNumber(91)
  $2.Timestamp get modifiedAt => $_getN(15);
  @$pb.TagNumber(91)
  set modifiedAt($2.Timestamp v) { setField(91, v); }
  @$pb.TagNumber(91)
  $core.bool hasModifiedAt() => $_has(15);
  @$pb.TagNumber(91)
  void clearModifiedAt() => clearField(91);
  @$pb.TagNumber(91)
  $2.Timestamp ensureModifiedAt() => $_ensure(15);

  @$pb.TagNumber(100)
  $4.Struct get extras => $_getN(16);
  @$pb.TagNumber(100)
  set extras($4.Struct v) { setField(100, v); }
  @$pb.TagNumber(100)
  $core.bool hasExtras() => $_has(16);
  @$pb.TagNumber(100)
  void clearExtras() => clearField(100);
  @$pb.TagNumber(100)
  $4.Struct ensureExtras() => $_ensure(16);
}

class DKIMKey extends $pb.GeneratedMessage {
  factory DKIMKey({
    $core.String? id,
    $core.String? domainId,
    $core.String? selector,
    $core.String? algorithm,
    DKIMKeyState? state,
    $core.String? publicKey,
    $2.Timestamp? activatedAt,
    $2.Timestamp? retiredAt,
    $2.Timestamp? createdAt,
  }) {
    final $result = create();
    if (id != null) {
      $result.id = id;
    }
    if (domainId != null) {
      $result.domainId = domainId;
    }
    if (selector != null) {
      $result.selector = selector;
    }
    if (algorithm != null) {
      $result.algorithm = algorithm;
    }
    if (state != null) {
      $result.state = state;
    }
    if (publicKey != null) {
      $result.publicKey = publicKey;
    }
    if (activatedAt != null) {
      $result.activatedAt = activatedAt;
    }
    if (retiredAt != null) {
      $result.retiredAt = retiredAt;
    }
    if (createdAt != null) {
      $result.createdAt = createdAt;
    }
    return $result;
  }
  DKIMKey._() : super();
  factory DKIMKey.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory DKIMKey.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'DKIMKey', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'domainId')
    ..aOS(3, _omitFieldNames ? '' : 'selector')
    ..aOS(4, _omitFieldNames ? '' : 'algorithm')
    ..e<DKIMKeyState>(5, _omitFieldNames ? '' : 'state', $pb.PbFieldType.OE, defaultOrMaker: DKIMKeyState.DKIM_KEY_STATE_UNSPECIFIED, valueOf: DKIMKeyState.valueOf, enumValues: DKIMKeyState.values)
    ..aOS(6, _omitFieldNames ? '' : 'publicKey')
    ..aOM<$2.Timestamp>(10, _omitFieldNames ? '' : 'activatedAt', subBuilder: $2.Timestamp.create)
    ..aOM<$2.Timestamp>(11, _omitFieldNames ? '' : 'retiredAt', subBuilder: $2.Timestamp.create)
    ..aOM<$2.Timestamp>(90, _omitFieldNames ? '' : 'createdAt', subBuilder: $2.Timestamp.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  DKIMKey clone() => DKIMKey()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  DKIMKey copyWith(void Function(DKIMKey) updates) => super.copyWith((message) => updates(message as DKIMKey)) as DKIMKey;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static DKIMKey create() => DKIMKey._();
  DKIMKey createEmptyInstance() => create();
  static $pb.PbList<DKIMKey> createRepeated() => $pb.PbList<DKIMKey>();
  @$core.pragma('dart2js:noInline')
  static DKIMKey getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DKIMKey>(create);
  static DKIMKey? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => clearField(1);

  @$pb.TagNumber(2)
  $core.String get domainId => $_getSZ(1);
  @$pb.TagNumber(2)
  set domainId($core.String v) { $_setString(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasDomainId() => $_has(1);
  @$pb.TagNumber(2)
  void clearDomainId() => clearField(2);

  @$pb.TagNumber(3)
  $core.String get selector => $_getSZ(2);
  @$pb.TagNumber(3)
  set selector($core.String v) { $_setString(2, v); }
  @$pb.TagNumber(3)
  $core.bool hasSelector() => $_has(2);
  @$pb.TagNumber(3)
  void clearSelector() => clearField(3);

  @$pb.TagNumber(4)
  $core.String get algorithm => $_getSZ(3);
  @$pb.TagNumber(4)
  set algorithm($core.String v) { $_setString(3, v); }
  @$pb.TagNumber(4)
  $core.bool hasAlgorithm() => $_has(3);
  @$pb.TagNumber(4)
  void clearAlgorithm() => clearField(4);

  @$pb.TagNumber(5)
  DKIMKeyState get state => $_getN(4);
  @$pb.TagNumber(5)
  set state(DKIMKeyState v) { setField(5, v); }
  @$pb.TagNumber(5)
  $core.bool hasState() => $_has(4);
  @$pb.TagNumber(5)
  void clearState() => clearField(5);

  @$pb.TagNumber(6)
  $core.String get publicKey => $_getSZ(5);
  @$pb.TagNumber(6)
  set publicKey($core.String v) { $_setString(5, v); }
  @$pb.TagNumber(6)
  $core.bool hasPublicKey() => $_has(5);
  @$pb.TagNumber(6)
  void clearPublicKey() => clearField(6);

  @$pb.TagNumber(10)
  $2.Timestamp get activatedAt => $_getN(6);
  @$pb.TagNumber(10)
  set activatedAt($2.Timestamp v) { setField(10, v); }
  @$pb.TagNumber(10)
  $core.bool hasActivatedAt() => $_has(6);
  @$pb.TagNumber(10)
  void clearActivatedAt() => clearField(10);
  @$pb.TagNumber(10)
  $2.Timestamp ensureActivatedAt() => $_ensure(6);

  @$pb.TagNumber(11)
  $2.Timestamp get retiredAt => $_getN(7);
  @$pb.TagNumber(11)
  set retiredAt($2.Timestamp v) { setField(11, v); }
  @$pb.TagNumber(11)
  $core.bool hasRetiredAt() => $_has(7);
  @$pb.TagNumber(11)
  void clearRetiredAt() => clearField(11);
  @$pb.TagNumber(11)
  $2.Timestamp ensureRetiredAt() => $_ensure(7);

  @$pb.TagNumber(90)
  $2.Timestamp get createdAt => $_getN(8);
  @$pb.TagNumber(90)
  set createdAt($2.Timestamp v) { setField(90, v); }
  @$pb.TagNumber(90)
  $core.bool hasCreatedAt() => $_has(8);
  @$pb.TagNumber(90)
  void clearCreatedAt() => clearField(90);
  @$pb.TagNumber(90)
  $2.Timestamp ensureCreatedAt() => $_ensure(8);
}

class IPPool extends $pb.GeneratedMessage {
  factory IPPool({
    $core.String? id,
    $core.String? tenantId,
    $core.String? name,
    $core.String? purpose,
    $core.String? state,
    $core.Iterable<IPAddress>? addresses,
    $2.Timestamp? createdAt,
    $4.Struct? extras,
  }) {
    final $result = create();
    if (id != null) {
      $result.id = id;
    }
    if (tenantId != null) {
      $result.tenantId = tenantId;
    }
    if (name != null) {
      $result.name = name;
    }
    if (purpose != null) {
      $result.purpose = purpose;
    }
    if (state != null) {
      $result.state = state;
    }
    if (addresses != null) {
      $result.addresses.addAll(addresses);
    }
    if (createdAt != null) {
      $result.createdAt = createdAt;
    }
    if (extras != null) {
      $result.extras = extras;
    }
    return $result;
  }
  IPPool._() : super();
  factory IPPool.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory IPPool.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'IPPool', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'tenantId')
    ..aOS(3, _omitFieldNames ? '' : 'name')
    ..aOS(4, _omitFieldNames ? '' : 'purpose')
    ..aOS(5, _omitFieldNames ? '' : 'state')
    ..pc<IPAddress>(10, _omitFieldNames ? '' : 'addresses', $pb.PbFieldType.PM, subBuilder: IPAddress.create)
    ..aOM<$2.Timestamp>(90, _omitFieldNames ? '' : 'createdAt', subBuilder: $2.Timestamp.create)
    ..aOM<$4.Struct>(100, _omitFieldNames ? '' : 'extras', subBuilder: $4.Struct.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  IPPool clone() => IPPool()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  IPPool copyWith(void Function(IPPool) updates) => super.copyWith((message) => updates(message as IPPool)) as IPPool;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static IPPool create() => IPPool._();
  IPPool createEmptyInstance() => create();
  static $pb.PbList<IPPool> createRepeated() => $pb.PbList<IPPool>();
  @$core.pragma('dart2js:noInline')
  static IPPool getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<IPPool>(create);
  static IPPool? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => clearField(1);

  @$pb.TagNumber(2)
  $core.String get tenantId => $_getSZ(1);
  @$pb.TagNumber(2)
  set tenantId($core.String v) { $_setString(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasTenantId() => $_has(1);
  @$pb.TagNumber(2)
  void clearTenantId() => clearField(2);

  @$pb.TagNumber(3)
  $core.String get name => $_getSZ(2);
  @$pb.TagNumber(3)
  set name($core.String v) { $_setString(2, v); }
  @$pb.TagNumber(3)
  $core.bool hasName() => $_has(2);
  @$pb.TagNumber(3)
  void clearName() => clearField(3);

  @$pb.TagNumber(4)
  $core.String get purpose => $_getSZ(3);
  @$pb.TagNumber(4)
  set purpose($core.String v) { $_setString(3, v); }
  @$pb.TagNumber(4)
  $core.bool hasPurpose() => $_has(3);
  @$pb.TagNumber(4)
  void clearPurpose() => clearField(4);

  @$pb.TagNumber(5)
  $core.String get state => $_getSZ(4);
  @$pb.TagNumber(5)
  set state($core.String v) { $_setString(4, v); }
  @$pb.TagNumber(5)
  $core.bool hasState() => $_has(4);
  @$pb.TagNumber(5)
  void clearState() => clearField(5);

  @$pb.TagNumber(10)
  $core.List<IPAddress> get addresses => $_getList(5);

  @$pb.TagNumber(90)
  $2.Timestamp get createdAt => $_getN(6);
  @$pb.TagNumber(90)
  set createdAt($2.Timestamp v) { setField(90, v); }
  @$pb.TagNumber(90)
  $core.bool hasCreatedAt() => $_has(6);
  @$pb.TagNumber(90)
  void clearCreatedAt() => clearField(90);
  @$pb.TagNumber(90)
  $2.Timestamp ensureCreatedAt() => $_ensure(6);

  @$pb.TagNumber(100)
  $4.Struct get extras => $_getN(7);
  @$pb.TagNumber(100)
  set extras($4.Struct v) { setField(100, v); }
  @$pb.TagNumber(100)
  $core.bool hasExtras() => $_has(7);
  @$pb.TagNumber(100)
  void clearExtras() => clearField(100);
  @$pb.TagNumber(100)
  $4.Struct ensureExtras() => $_ensure(7);
}

class IPAddress extends $pb.GeneratedMessage {
  factory IPAddress({
    $core.String? id,
    $core.String? poolId,
    $core.String? ip,
    $core.String? ptrRecord,
    WarmupState? warmupState,
    $core.int? warmupDay,
    $2.Timestamp? lastUsed,
    $2.Timestamp? createdAt,
  }) {
    final $result = create();
    if (id != null) {
      $result.id = id;
    }
    if (poolId != null) {
      $result.poolId = poolId;
    }
    if (ip != null) {
      $result.ip = ip;
    }
    if (ptrRecord != null) {
      $result.ptrRecord = ptrRecord;
    }
    if (warmupState != null) {
      $result.warmupState = warmupState;
    }
    if (warmupDay != null) {
      $result.warmupDay = warmupDay;
    }
    if (lastUsed != null) {
      $result.lastUsed = lastUsed;
    }
    if (createdAt != null) {
      $result.createdAt = createdAt;
    }
    return $result;
  }
  IPAddress._() : super();
  factory IPAddress.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory IPAddress.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'IPAddress', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'poolId')
    ..aOS(3, _omitFieldNames ? '' : 'ip')
    ..aOS(4, _omitFieldNames ? '' : 'ptrRecord')
    ..e<WarmupState>(5, _omitFieldNames ? '' : 'warmupState', $pb.PbFieldType.OE, defaultOrMaker: WarmupState.WARMUP_STATE_UNSPECIFIED, valueOf: WarmupState.valueOf, enumValues: WarmupState.values)
    ..a<$core.int>(6, _omitFieldNames ? '' : 'warmupDay', $pb.PbFieldType.O3)
    ..aOM<$2.Timestamp>(10, _omitFieldNames ? '' : 'lastUsed', subBuilder: $2.Timestamp.create)
    ..aOM<$2.Timestamp>(90, _omitFieldNames ? '' : 'createdAt', subBuilder: $2.Timestamp.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  IPAddress clone() => IPAddress()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  IPAddress copyWith(void Function(IPAddress) updates) => super.copyWith((message) => updates(message as IPAddress)) as IPAddress;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static IPAddress create() => IPAddress._();
  IPAddress createEmptyInstance() => create();
  static $pb.PbList<IPAddress> createRepeated() => $pb.PbList<IPAddress>();
  @$core.pragma('dart2js:noInline')
  static IPAddress getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<IPAddress>(create);
  static IPAddress? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => clearField(1);

  @$pb.TagNumber(2)
  $core.String get poolId => $_getSZ(1);
  @$pb.TagNumber(2)
  set poolId($core.String v) { $_setString(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasPoolId() => $_has(1);
  @$pb.TagNumber(2)
  void clearPoolId() => clearField(2);

  @$pb.TagNumber(3)
  $core.String get ip => $_getSZ(2);
  @$pb.TagNumber(3)
  set ip($core.String v) { $_setString(2, v); }
  @$pb.TagNumber(3)
  $core.bool hasIp() => $_has(2);
  @$pb.TagNumber(3)
  void clearIp() => clearField(3);

  @$pb.TagNumber(4)
  $core.String get ptrRecord => $_getSZ(3);
  @$pb.TagNumber(4)
  set ptrRecord($core.String v) { $_setString(3, v); }
  @$pb.TagNumber(4)
  $core.bool hasPtrRecord() => $_has(3);
  @$pb.TagNumber(4)
  void clearPtrRecord() => clearField(4);

  @$pb.TagNumber(5)
  WarmupState get warmupState => $_getN(4);
  @$pb.TagNumber(5)
  set warmupState(WarmupState v) { setField(5, v); }
  @$pb.TagNumber(5)
  $core.bool hasWarmupState() => $_has(4);
  @$pb.TagNumber(5)
  void clearWarmupState() => clearField(5);

  @$pb.TagNumber(6)
  $core.int get warmupDay => $_getIZ(5);
  @$pb.TagNumber(6)
  set warmupDay($core.int v) { $_setSignedInt32(5, v); }
  @$pb.TagNumber(6)
  $core.bool hasWarmupDay() => $_has(5);
  @$pb.TagNumber(6)
  void clearWarmupDay() => clearField(6);

  @$pb.TagNumber(10)
  $2.Timestamp get lastUsed => $_getN(6);
  @$pb.TagNumber(10)
  set lastUsed($2.Timestamp v) { setField(10, v); }
  @$pb.TagNumber(10)
  $core.bool hasLastUsed() => $_has(6);
  @$pb.TagNumber(10)
  void clearLastUsed() => clearField(10);
  @$pb.TagNumber(10)
  $2.Timestamp ensureLastUsed() => $_ensure(6);

  @$pb.TagNumber(90)
  $2.Timestamp get createdAt => $_getN(7);
  @$pb.TagNumber(90)
  set createdAt($2.Timestamp v) { setField(90, v); }
  @$pb.TagNumber(90)
  $core.bool hasCreatedAt() => $_has(7);
  @$pb.TagNumber(90)
  void clearCreatedAt() => clearField(90);
  @$pb.TagNumber(90)
  $2.Timestamp ensureCreatedAt() => $_ensure(7);
}

class Policy extends $pb.GeneratedMessage {
  factory Policy({
    $core.String? id,
    $core.String? tenantId,
    $core.String? name,
    $core.String? description,
    $core.int? priority,
    $core.bool? enabled,
    $4.Struct? conditions,
    $4.Struct? actions,
    $core.int? cooldownSeconds,
    $2.Timestamp? lastFired,
    $2.Timestamp? createdAt,
    $4.Struct? extras,
  }) {
    final $result = create();
    if (id != null) {
      $result.id = id;
    }
    if (tenantId != null) {
      $result.tenantId = tenantId;
    }
    if (name != null) {
      $result.name = name;
    }
    if (description != null) {
      $result.description = description;
    }
    if (priority != null) {
      $result.priority = priority;
    }
    if (enabled != null) {
      $result.enabled = enabled;
    }
    if (conditions != null) {
      $result.conditions = conditions;
    }
    if (actions != null) {
      $result.actions = actions;
    }
    if (cooldownSeconds != null) {
      $result.cooldownSeconds = cooldownSeconds;
    }
    if (lastFired != null) {
      $result.lastFired = lastFired;
    }
    if (createdAt != null) {
      $result.createdAt = createdAt;
    }
    if (extras != null) {
      $result.extras = extras;
    }
    return $result;
  }
  Policy._() : super();
  factory Policy.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory Policy.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'Policy', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'tenantId')
    ..aOS(3, _omitFieldNames ? '' : 'name')
    ..aOS(4, _omitFieldNames ? '' : 'description')
    ..a<$core.int>(5, _omitFieldNames ? '' : 'priority', $pb.PbFieldType.O3)
    ..aOB(6, _omitFieldNames ? '' : 'enabled')
    ..aOM<$4.Struct>(10, _omitFieldNames ? '' : 'conditions', subBuilder: $4.Struct.create)
    ..aOM<$4.Struct>(11, _omitFieldNames ? '' : 'actions', subBuilder: $4.Struct.create)
    ..a<$core.int>(12, _omitFieldNames ? '' : 'cooldownSeconds', $pb.PbFieldType.O3)
    ..aOM<$2.Timestamp>(13, _omitFieldNames ? '' : 'lastFired', subBuilder: $2.Timestamp.create)
    ..aOM<$2.Timestamp>(90, _omitFieldNames ? '' : 'createdAt', subBuilder: $2.Timestamp.create)
    ..aOM<$4.Struct>(100, _omitFieldNames ? '' : 'extras', subBuilder: $4.Struct.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  Policy clone() => Policy()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  Policy copyWith(void Function(Policy) updates) => super.copyWith((message) => updates(message as Policy)) as Policy;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Policy create() => Policy._();
  Policy createEmptyInstance() => create();
  static $pb.PbList<Policy> createRepeated() => $pb.PbList<Policy>();
  @$core.pragma('dart2js:noInline')
  static Policy getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Policy>(create);
  static Policy? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => clearField(1);

  @$pb.TagNumber(2)
  $core.String get tenantId => $_getSZ(1);
  @$pb.TagNumber(2)
  set tenantId($core.String v) { $_setString(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasTenantId() => $_has(1);
  @$pb.TagNumber(2)
  void clearTenantId() => clearField(2);

  @$pb.TagNumber(3)
  $core.String get name => $_getSZ(2);
  @$pb.TagNumber(3)
  set name($core.String v) { $_setString(2, v); }
  @$pb.TagNumber(3)
  $core.bool hasName() => $_has(2);
  @$pb.TagNumber(3)
  void clearName() => clearField(3);

  @$pb.TagNumber(4)
  $core.String get description => $_getSZ(3);
  @$pb.TagNumber(4)
  set description($core.String v) { $_setString(3, v); }
  @$pb.TagNumber(4)
  $core.bool hasDescription() => $_has(3);
  @$pb.TagNumber(4)
  void clearDescription() => clearField(4);

  @$pb.TagNumber(5)
  $core.int get priority => $_getIZ(4);
  @$pb.TagNumber(5)
  set priority($core.int v) { $_setSignedInt32(4, v); }
  @$pb.TagNumber(5)
  $core.bool hasPriority() => $_has(4);
  @$pb.TagNumber(5)
  void clearPriority() => clearField(5);

  @$pb.TagNumber(6)
  $core.bool get enabled => $_getBF(5);
  @$pb.TagNumber(6)
  set enabled($core.bool v) { $_setBool(5, v); }
  @$pb.TagNumber(6)
  $core.bool hasEnabled() => $_has(5);
  @$pb.TagNumber(6)
  void clearEnabled() => clearField(6);

  @$pb.TagNumber(10)
  $4.Struct get conditions => $_getN(6);
  @$pb.TagNumber(10)
  set conditions($4.Struct v) { setField(10, v); }
  @$pb.TagNumber(10)
  $core.bool hasConditions() => $_has(6);
  @$pb.TagNumber(10)
  void clearConditions() => clearField(10);
  @$pb.TagNumber(10)
  $4.Struct ensureConditions() => $_ensure(6);

  @$pb.TagNumber(11)
  $4.Struct get actions => $_getN(7);
  @$pb.TagNumber(11)
  set actions($4.Struct v) { setField(11, v); }
  @$pb.TagNumber(11)
  $core.bool hasActions() => $_has(7);
  @$pb.TagNumber(11)
  void clearActions() => clearField(11);
  @$pb.TagNumber(11)
  $4.Struct ensureActions() => $_ensure(7);

  @$pb.TagNumber(12)
  $core.int get cooldownSeconds => $_getIZ(8);
  @$pb.TagNumber(12)
  set cooldownSeconds($core.int v) { $_setSignedInt32(8, v); }
  @$pb.TagNumber(12)
  $core.bool hasCooldownSeconds() => $_has(8);
  @$pb.TagNumber(12)
  void clearCooldownSeconds() => clearField(12);

  @$pb.TagNumber(13)
  $2.Timestamp get lastFired => $_getN(9);
  @$pb.TagNumber(13)
  set lastFired($2.Timestamp v) { setField(13, v); }
  @$pb.TagNumber(13)
  $core.bool hasLastFired() => $_has(9);
  @$pb.TagNumber(13)
  void clearLastFired() => clearField(13);
  @$pb.TagNumber(13)
  $2.Timestamp ensureLastFired() => $_ensure(9);

  @$pb.TagNumber(90)
  $2.Timestamp get createdAt => $_getN(10);
  @$pb.TagNumber(90)
  set createdAt($2.Timestamp v) { setField(90, v); }
  @$pb.TagNumber(90)
  $core.bool hasCreatedAt() => $_has(10);
  @$pb.TagNumber(90)
  void clearCreatedAt() => clearField(90);
  @$pb.TagNumber(90)
  $2.Timestamp ensureCreatedAt() => $_ensure(10);

  @$pb.TagNumber(100)
  $4.Struct get extras => $_getN(11);
  @$pb.TagNumber(100)
  set extras($4.Struct v) { setField(100, v); }
  @$pb.TagNumber(100)
  $core.bool hasExtras() => $_has(11);
  @$pb.TagNumber(100)
  void clearExtras() => clearField(100);
  @$pb.TagNumber(100)
  $4.Struct ensureExtras() => $_ensure(11);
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
    $2.Timestamp? computedAt,
  }) {
    final $result = create();
    if (domain != null) {
      $result.domain = domain;
    }
    if (ip != null) {
      $result.ip = ip;
    }
    if (isp != null) {
      $result.isp = isp;
    }
    if (score != null) {
      $result.score = score;
    }
    if (band != null) {
      $result.band = band;
    }
    if (bounceRate != null) {
      $result.bounceRate = bounceRate;
    }
    if (deferralRate != null) {
      $result.deferralRate = deferralRate;
    }
    if (complaintRate != null) {
      $result.complaintRate = complaintRate;
    }
    if (dkimPassRate != null) {
      $result.dkimPassRate = dkimPassRate;
    }
    if (spfPassRate != null) {
      $result.spfPassRate = spfPassRate;
    }
    if (blocklistCount != null) {
      $result.blocklistCount = blocklistCount;
    }
    if (computedAt != null) {
      $result.computedAt = computedAt;
    }
    return $result;
  }
  ReputationSnapshot._() : super();
  factory ReputationSnapshot.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory ReputationSnapshot.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'ReputationSnapshot', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'domain')
    ..aOS(2, _omitFieldNames ? '' : 'ip')
    ..aOS(3, _omitFieldNames ? '' : 'isp')
    ..a<$core.double>(4, _omitFieldNames ? '' : 'score', $pb.PbFieldType.OF)
    ..e<ReputationBand>(5, _omitFieldNames ? '' : 'band', $pb.PbFieldType.OE, defaultOrMaker: ReputationBand.REPUTATION_BAND_UNSPECIFIED, valueOf: ReputationBand.valueOf, enumValues: ReputationBand.values)
    ..a<$core.double>(10, _omitFieldNames ? '' : 'bounceRate', $pb.PbFieldType.OF)
    ..a<$core.double>(11, _omitFieldNames ? '' : 'deferralRate', $pb.PbFieldType.OF)
    ..a<$core.double>(12, _omitFieldNames ? '' : 'complaintRate', $pb.PbFieldType.OF)
    ..a<$core.double>(13, _omitFieldNames ? '' : 'dkimPassRate', $pb.PbFieldType.OF)
    ..a<$core.double>(14, _omitFieldNames ? '' : 'spfPassRate', $pb.PbFieldType.OF)
    ..a<$core.int>(15, _omitFieldNames ? '' : 'blocklistCount', $pb.PbFieldType.O3)
    ..aOM<$2.Timestamp>(20, _omitFieldNames ? '' : 'computedAt', subBuilder: $2.Timestamp.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  ReputationSnapshot clone() => ReputationSnapshot()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  ReputationSnapshot copyWith(void Function(ReputationSnapshot) updates) => super.copyWith((message) => updates(message as ReputationSnapshot)) as ReputationSnapshot;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ReputationSnapshot create() => ReputationSnapshot._();
  ReputationSnapshot createEmptyInstance() => create();
  static $pb.PbList<ReputationSnapshot> createRepeated() => $pb.PbList<ReputationSnapshot>();
  @$core.pragma('dart2js:noInline')
  static ReputationSnapshot getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ReputationSnapshot>(create);
  static ReputationSnapshot? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get domain => $_getSZ(0);
  @$pb.TagNumber(1)
  set domain($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasDomain() => $_has(0);
  @$pb.TagNumber(1)
  void clearDomain() => clearField(1);

  @$pb.TagNumber(2)
  $core.String get ip => $_getSZ(1);
  @$pb.TagNumber(2)
  set ip($core.String v) { $_setString(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasIp() => $_has(1);
  @$pb.TagNumber(2)
  void clearIp() => clearField(2);

  @$pb.TagNumber(3)
  $core.String get isp => $_getSZ(2);
  @$pb.TagNumber(3)
  set isp($core.String v) { $_setString(2, v); }
  @$pb.TagNumber(3)
  $core.bool hasIsp() => $_has(2);
  @$pb.TagNumber(3)
  void clearIsp() => clearField(3);

  @$pb.TagNumber(4)
  $core.double get score => $_getN(3);
  @$pb.TagNumber(4)
  set score($core.double v) { $_setFloat(3, v); }
  @$pb.TagNumber(4)
  $core.bool hasScore() => $_has(3);
  @$pb.TagNumber(4)
  void clearScore() => clearField(4);

  @$pb.TagNumber(5)
  ReputationBand get band => $_getN(4);
  @$pb.TagNumber(5)
  set band(ReputationBand v) { setField(5, v); }
  @$pb.TagNumber(5)
  $core.bool hasBand() => $_has(4);
  @$pb.TagNumber(5)
  void clearBand() => clearField(5);

  @$pb.TagNumber(10)
  $core.double get bounceRate => $_getN(5);
  @$pb.TagNumber(10)
  set bounceRate($core.double v) { $_setFloat(5, v); }
  @$pb.TagNumber(10)
  $core.bool hasBounceRate() => $_has(5);
  @$pb.TagNumber(10)
  void clearBounceRate() => clearField(10);

  @$pb.TagNumber(11)
  $core.double get deferralRate => $_getN(6);
  @$pb.TagNumber(11)
  set deferralRate($core.double v) { $_setFloat(6, v); }
  @$pb.TagNumber(11)
  $core.bool hasDeferralRate() => $_has(6);
  @$pb.TagNumber(11)
  void clearDeferralRate() => clearField(11);

  @$pb.TagNumber(12)
  $core.double get complaintRate => $_getN(7);
  @$pb.TagNumber(12)
  set complaintRate($core.double v) { $_setFloat(7, v); }
  @$pb.TagNumber(12)
  $core.bool hasComplaintRate() => $_has(7);
  @$pb.TagNumber(12)
  void clearComplaintRate() => clearField(12);

  @$pb.TagNumber(13)
  $core.double get dkimPassRate => $_getN(8);
  @$pb.TagNumber(13)
  set dkimPassRate($core.double v) { $_setFloat(8, v); }
  @$pb.TagNumber(13)
  $core.bool hasDkimPassRate() => $_has(8);
  @$pb.TagNumber(13)
  void clearDkimPassRate() => clearField(13);

  @$pb.TagNumber(14)
  $core.double get spfPassRate => $_getN(9);
  @$pb.TagNumber(14)
  set spfPassRate($core.double v) { $_setFloat(9, v); }
  @$pb.TagNumber(14)
  $core.bool hasSpfPassRate() => $_has(9);
  @$pb.TagNumber(14)
  void clearSpfPassRate() => clearField(14);

  @$pb.TagNumber(15)
  $core.int get blocklistCount => $_getIZ(10);
  @$pb.TagNumber(15)
  set blocklistCount($core.int v) { $_setSignedInt32(10, v); }
  @$pb.TagNumber(15)
  $core.bool hasBlocklistCount() => $_has(10);
  @$pb.TagNumber(15)
  void clearBlocklistCount() => clearField(15);

  @$pb.TagNumber(20)
  $2.Timestamp get computedAt => $_getN(11);
  @$pb.TagNumber(20)
  set computedAt($2.Timestamp v) { setField(20, v); }
  @$pb.TagNumber(20)
  $core.bool hasComputedAt() => $_has(11);
  @$pb.TagNumber(20)
  void clearComputedAt() => clearField(20);
  @$pb.TagNumber(20)
  $2.Timestamp ensureComputedAt() => $_ensure(11);
}

class WarmupPlan extends $pb.GeneratedMessage {
  factory WarmupPlan({
    $core.String? id,
    $core.String? poolId,
    $core.String? domainId,
    WarmupState? state,
    $core.int? currentDay,
    $4.Struct? schedule,
    $2.Timestamp? startedAt,
    $2.Timestamp? createdAt,
  }) {
    final $result = create();
    if (id != null) {
      $result.id = id;
    }
    if (poolId != null) {
      $result.poolId = poolId;
    }
    if (domainId != null) {
      $result.domainId = domainId;
    }
    if (state != null) {
      $result.state = state;
    }
    if (currentDay != null) {
      $result.currentDay = currentDay;
    }
    if (schedule != null) {
      $result.schedule = schedule;
    }
    if (startedAt != null) {
      $result.startedAt = startedAt;
    }
    if (createdAt != null) {
      $result.createdAt = createdAt;
    }
    return $result;
  }
  WarmupPlan._() : super();
  factory WarmupPlan.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory WarmupPlan.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'WarmupPlan', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'poolId')
    ..aOS(3, _omitFieldNames ? '' : 'domainId')
    ..e<WarmupState>(4, _omitFieldNames ? '' : 'state', $pb.PbFieldType.OE, defaultOrMaker: WarmupState.WARMUP_STATE_UNSPECIFIED, valueOf: WarmupState.valueOf, enumValues: WarmupState.values)
    ..a<$core.int>(5, _omitFieldNames ? '' : 'currentDay', $pb.PbFieldType.O3)
    ..aOM<$4.Struct>(10, _omitFieldNames ? '' : 'schedule', subBuilder: $4.Struct.create)
    ..aOM<$2.Timestamp>(11, _omitFieldNames ? '' : 'startedAt', subBuilder: $2.Timestamp.create)
    ..aOM<$2.Timestamp>(90, _omitFieldNames ? '' : 'createdAt', subBuilder: $2.Timestamp.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  WarmupPlan clone() => WarmupPlan()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  WarmupPlan copyWith(void Function(WarmupPlan) updates) => super.copyWith((message) => updates(message as WarmupPlan)) as WarmupPlan;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static WarmupPlan create() => WarmupPlan._();
  WarmupPlan createEmptyInstance() => create();
  static $pb.PbList<WarmupPlan> createRepeated() => $pb.PbList<WarmupPlan>();
  @$core.pragma('dart2js:noInline')
  static WarmupPlan getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<WarmupPlan>(create);
  static WarmupPlan? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => clearField(1);

  @$pb.TagNumber(2)
  $core.String get poolId => $_getSZ(1);
  @$pb.TagNumber(2)
  set poolId($core.String v) { $_setString(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasPoolId() => $_has(1);
  @$pb.TagNumber(2)
  void clearPoolId() => clearField(2);

  @$pb.TagNumber(3)
  $core.String get domainId => $_getSZ(2);
  @$pb.TagNumber(3)
  set domainId($core.String v) { $_setString(2, v); }
  @$pb.TagNumber(3)
  $core.bool hasDomainId() => $_has(2);
  @$pb.TagNumber(3)
  void clearDomainId() => clearField(3);

  @$pb.TagNumber(4)
  WarmupState get state => $_getN(3);
  @$pb.TagNumber(4)
  set state(WarmupState v) { setField(4, v); }
  @$pb.TagNumber(4)
  $core.bool hasState() => $_has(3);
  @$pb.TagNumber(4)
  void clearState() => clearField(4);

  @$pb.TagNumber(5)
  $core.int get currentDay => $_getIZ(4);
  @$pb.TagNumber(5)
  set currentDay($core.int v) { $_setSignedInt32(4, v); }
  @$pb.TagNumber(5)
  $core.bool hasCurrentDay() => $_has(4);
  @$pb.TagNumber(5)
  void clearCurrentDay() => clearField(5);

  @$pb.TagNumber(10)
  $4.Struct get schedule => $_getN(5);
  @$pb.TagNumber(10)
  set schedule($4.Struct v) { setField(10, v); }
  @$pb.TagNumber(10)
  $core.bool hasSchedule() => $_has(5);
  @$pb.TagNumber(10)
  void clearSchedule() => clearField(10);
  @$pb.TagNumber(10)
  $4.Struct ensureSchedule() => $_ensure(5);

  @$pb.TagNumber(11)
  $2.Timestamp get startedAt => $_getN(6);
  @$pb.TagNumber(11)
  set startedAt($2.Timestamp v) { setField(11, v); }
  @$pb.TagNumber(11)
  $core.bool hasStartedAt() => $_has(6);
  @$pb.TagNumber(11)
  void clearStartedAt() => clearField(11);
  @$pb.TagNumber(11)
  $2.Timestamp ensureStartedAt() => $_ensure(6);

  @$pb.TagNumber(90)
  $2.Timestamp get createdAt => $_getN(7);
  @$pb.TagNumber(90)
  set createdAt($2.Timestamp v) { setField(90, v); }
  @$pb.TagNumber(90)
  $core.bool hasCreatedAt() => $_has(7);
  @$pb.TagNumber(90)
  void clearCreatedAt() => clearField(90);
  @$pb.TagNumber(90)
  $2.Timestamp ensureCreatedAt() => $_ensure(7);
}

class MTANode extends $pb.GeneratedMessage {
  factory MTANode({
    $core.String? id,
    $core.String? tenantId,
    $core.String? nodeType,
    $core.String? hostname,
    $core.String? state,
    $2.Timestamp? lastSeen,
    $4.Struct? extras,
  }) {
    final $result = create();
    if (id != null) {
      $result.id = id;
    }
    if (tenantId != null) {
      $result.tenantId = tenantId;
    }
    if (nodeType != null) {
      $result.nodeType = nodeType;
    }
    if (hostname != null) {
      $result.hostname = hostname;
    }
    if (state != null) {
      $result.state = state;
    }
    if (lastSeen != null) {
      $result.lastSeen = lastSeen;
    }
    if (extras != null) {
      $result.extras = extras;
    }
    return $result;
  }
  MTANode._() : super();
  factory MTANode.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory MTANode.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'MTANode', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'tenantId')
    ..aOS(3, _omitFieldNames ? '' : 'nodeType')
    ..aOS(4, _omitFieldNames ? '' : 'hostname')
    ..aOS(5, _omitFieldNames ? '' : 'state')
    ..aOM<$2.Timestamp>(10, _omitFieldNames ? '' : 'lastSeen', subBuilder: $2.Timestamp.create)
    ..aOM<$4.Struct>(100, _omitFieldNames ? '' : 'extras', subBuilder: $4.Struct.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  MTANode clone() => MTANode()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  MTANode copyWith(void Function(MTANode) updates) => super.copyWith((message) => updates(message as MTANode)) as MTANode;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static MTANode create() => MTANode._();
  MTANode createEmptyInstance() => create();
  static $pb.PbList<MTANode> createRepeated() => $pb.PbList<MTANode>();
  @$core.pragma('dart2js:noInline')
  static MTANode getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<MTANode>(create);
  static MTANode? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => clearField(1);

  @$pb.TagNumber(2)
  $core.String get tenantId => $_getSZ(1);
  @$pb.TagNumber(2)
  set tenantId($core.String v) { $_setString(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasTenantId() => $_has(1);
  @$pb.TagNumber(2)
  void clearTenantId() => clearField(2);

  @$pb.TagNumber(3)
  $core.String get nodeType => $_getSZ(2);
  @$pb.TagNumber(3)
  set nodeType($core.String v) { $_setString(2, v); }
  @$pb.TagNumber(3)
  $core.bool hasNodeType() => $_has(2);
  @$pb.TagNumber(3)
  void clearNodeType() => clearField(3);

  @$pb.TagNumber(4)
  $core.String get hostname => $_getSZ(3);
  @$pb.TagNumber(4)
  set hostname($core.String v) { $_setString(3, v); }
  @$pb.TagNumber(4)
  $core.bool hasHostname() => $_has(3);
  @$pb.TagNumber(4)
  void clearHostname() => clearField(4);

  @$pb.TagNumber(5)
  $core.String get state => $_getSZ(4);
  @$pb.TagNumber(5)
  set state($core.String v) { $_setString(4, v); }
  @$pb.TagNumber(5)
  $core.bool hasState() => $_has(4);
  @$pb.TagNumber(5)
  void clearState() => clearField(5);

  @$pb.TagNumber(10)
  $2.Timestamp get lastSeen => $_getN(5);
  @$pb.TagNumber(10)
  set lastSeen($2.Timestamp v) { setField(10, v); }
  @$pb.TagNumber(10)
  $core.bool hasLastSeen() => $_has(5);
  @$pb.TagNumber(10)
  void clearLastSeen() => clearField(10);
  @$pb.TagNumber(10)
  $2.Timestamp ensureLastSeen() => $_ensure(5);

  @$pb.TagNumber(100)
  $4.Struct get extras => $_getN(6);
  @$pb.TagNumber(100)
  set extras($4.Struct v) { setField(100, v); }
  @$pb.TagNumber(100)
  $core.bool hasExtras() => $_has(6);
  @$pb.TagNumber(100)
  void clearExtras() => clearField(100);
  @$pb.TagNumber(100)
  $4.Struct ensureExtras() => $_ensure(6);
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
    $2.Timestamp? timestamp,
  }) {
    final $result = create();
    if (mtaNodeId != null) {
      $result.mtaNodeId = mtaNodeId;
    }
    if (queueId != null) {
      $result.queueId = queueId;
    }
    if (senderDomain != null) {
      $result.senderDomain = senderDomain;
    }
    if (recipientDomain != null) {
      $result.recipientDomain = recipientDomain;
    }
    if (ip != null) {
      $result.ip = ip;
    }
    if (poolId != null) {
      $result.poolId = poolId;
    }
    if (status != null) {
      $result.status = status;
    }
    if (dsnCode != null) {
      $result.dsnCode = dsnCode;
    }
    if (dsnClass != null) {
      $result.dsnClass = dsnClass;
    }
    if (responseText != null) {
      $result.responseText = responseText;
    }
    if (timestamp != null) {
      $result.timestamp = timestamp;
    }
    return $result;
  }
  DeliveryEvent._() : super();
  factory DeliveryEvent.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory DeliveryEvent.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'DeliveryEvent', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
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
    ..aOM<$2.Timestamp>(20, _omitFieldNames ? '' : 'timestamp', subBuilder: $2.Timestamp.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  DeliveryEvent clone() => DeliveryEvent()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  DeliveryEvent copyWith(void Function(DeliveryEvent) updates) => super.copyWith((message) => updates(message as DeliveryEvent)) as DeliveryEvent;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static DeliveryEvent create() => DeliveryEvent._();
  DeliveryEvent createEmptyInstance() => create();
  static $pb.PbList<DeliveryEvent> createRepeated() => $pb.PbList<DeliveryEvent>();
  @$core.pragma('dart2js:noInline')
  static DeliveryEvent getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DeliveryEvent>(create);
  static DeliveryEvent? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get mtaNodeId => $_getSZ(0);
  @$pb.TagNumber(1)
  set mtaNodeId($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasMtaNodeId() => $_has(0);
  @$pb.TagNumber(1)
  void clearMtaNodeId() => clearField(1);

  @$pb.TagNumber(2)
  $core.String get queueId => $_getSZ(1);
  @$pb.TagNumber(2)
  set queueId($core.String v) { $_setString(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasQueueId() => $_has(1);
  @$pb.TagNumber(2)
  void clearQueueId() => clearField(2);

  @$pb.TagNumber(3)
  $core.String get senderDomain => $_getSZ(2);
  @$pb.TagNumber(3)
  set senderDomain($core.String v) { $_setString(2, v); }
  @$pb.TagNumber(3)
  $core.bool hasSenderDomain() => $_has(2);
  @$pb.TagNumber(3)
  void clearSenderDomain() => clearField(3);

  @$pb.TagNumber(4)
  $core.String get recipientDomain => $_getSZ(3);
  @$pb.TagNumber(4)
  set recipientDomain($core.String v) { $_setString(3, v); }
  @$pb.TagNumber(4)
  $core.bool hasRecipientDomain() => $_has(3);
  @$pb.TagNumber(4)
  void clearRecipientDomain() => clearField(4);

  @$pb.TagNumber(5)
  $core.String get ip => $_getSZ(4);
  @$pb.TagNumber(5)
  set ip($core.String v) { $_setString(4, v); }
  @$pb.TagNumber(5)
  $core.bool hasIp() => $_has(4);
  @$pb.TagNumber(5)
  void clearIp() => clearField(5);

  @$pb.TagNumber(6)
  $core.String get poolId => $_getSZ(5);
  @$pb.TagNumber(6)
  set poolId($core.String v) { $_setString(5, v); }
  @$pb.TagNumber(6)
  $core.bool hasPoolId() => $_has(5);
  @$pb.TagNumber(6)
  void clearPoolId() => clearField(6);

  @$pb.TagNumber(7)
  $core.String get status => $_getSZ(6);
  @$pb.TagNumber(7)
  set status($core.String v) { $_setString(6, v); }
  @$pb.TagNumber(7)
  $core.bool hasStatus() => $_has(6);
  @$pb.TagNumber(7)
  void clearStatus() => clearField(7);

  @$pb.TagNumber(8)
  $core.String get dsnCode => $_getSZ(7);
  @$pb.TagNumber(8)
  set dsnCode($core.String v) { $_setString(7, v); }
  @$pb.TagNumber(8)
  $core.bool hasDsnCode() => $_has(7);
  @$pb.TagNumber(8)
  void clearDsnCode() => clearField(8);

  @$pb.TagNumber(9)
  $core.String get dsnClass => $_getSZ(8);
  @$pb.TagNumber(9)
  set dsnClass($core.String v) { $_setString(8, v); }
  @$pb.TagNumber(9)
  $core.bool hasDsnClass() => $_has(8);
  @$pb.TagNumber(9)
  void clearDsnClass() => clearField(9);

  @$pb.TagNumber(10)
  $core.String get responseText => $_getSZ(9);
  @$pb.TagNumber(10)
  set responseText($core.String v) { $_setString(9, v); }
  @$pb.TagNumber(10)
  $core.bool hasResponseText() => $_has(9);
  @$pb.TagNumber(10)
  void clearResponseText() => clearField(10);

  @$pb.TagNumber(20)
  $2.Timestamp get timestamp => $_getN(10);
  @$pb.TagNumber(20)
  set timestamp($2.Timestamp v) { setField(20, v); }
  @$pb.TagNumber(20)
  $core.bool hasTimestamp() => $_has(10);
  @$pb.TagNumber(20)
  void clearTimestamp() => clearField(20);
  @$pb.TagNumber(20)
  $2.Timestamp ensureTimestamp() => $_ensure(10);
}

/// --- Domain ---
class CreateDomainRequest extends $pb.GeneratedMessage {
  factory CreateDomainRequest({
    $core.String? domain,
    $core.String? dnsProviderId,
    $4.Struct? extras,
  }) {
    final $result = create();
    if (domain != null) {
      $result.domain = domain;
    }
    if (dnsProviderId != null) {
      $result.dnsProviderId = dnsProviderId;
    }
    if (extras != null) {
      $result.extras = extras;
    }
    return $result;
  }
  CreateDomainRequest._() : super();
  factory CreateDomainRequest.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory CreateDomainRequest.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'CreateDomainRequest', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'domain')
    ..aOS(2, _omitFieldNames ? '' : 'dnsProviderId')
    ..aOM<$4.Struct>(100, _omitFieldNames ? '' : 'extras', subBuilder: $4.Struct.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  CreateDomainRequest clone() => CreateDomainRequest()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  CreateDomainRequest copyWith(void Function(CreateDomainRequest) updates) => super.copyWith((message) => updates(message as CreateDomainRequest)) as CreateDomainRequest;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CreateDomainRequest create() => CreateDomainRequest._();
  CreateDomainRequest createEmptyInstance() => create();
  static $pb.PbList<CreateDomainRequest> createRepeated() => $pb.PbList<CreateDomainRequest>();
  @$core.pragma('dart2js:noInline')
  static CreateDomainRequest getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CreateDomainRequest>(create);
  static CreateDomainRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get domain => $_getSZ(0);
  @$pb.TagNumber(1)
  set domain($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasDomain() => $_has(0);
  @$pb.TagNumber(1)
  void clearDomain() => clearField(1);

  @$pb.TagNumber(2)
  $core.String get dnsProviderId => $_getSZ(1);
  @$pb.TagNumber(2)
  set dnsProviderId($core.String v) { $_setString(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasDnsProviderId() => $_has(1);
  @$pb.TagNumber(2)
  void clearDnsProviderId() => clearField(2);

  @$pb.TagNumber(100)
  $4.Struct get extras => $_getN(2);
  @$pb.TagNumber(100)
  set extras($4.Struct v) { setField(100, v); }
  @$pb.TagNumber(100)
  $core.bool hasExtras() => $_has(2);
  @$pb.TagNumber(100)
  void clearExtras() => clearField(100);
  @$pb.TagNumber(100)
  $4.Struct ensureExtras() => $_ensure(2);
}

class CreateDomainResponse extends $pb.GeneratedMessage {
  factory CreateDomainResponse({
    SendingDomain? data,
  }) {
    final $result = create();
    if (data != null) {
      $result.data = data;
    }
    return $result;
  }
  CreateDomainResponse._() : super();
  factory CreateDomainResponse.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory CreateDomainResponse.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'CreateDomainResponse', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOM<SendingDomain>(1, _omitFieldNames ? '' : 'data', subBuilder: SendingDomain.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  CreateDomainResponse clone() => CreateDomainResponse()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  CreateDomainResponse copyWith(void Function(CreateDomainResponse) updates) => super.copyWith((message) => updates(message as CreateDomainResponse)) as CreateDomainResponse;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CreateDomainResponse create() => CreateDomainResponse._();
  CreateDomainResponse createEmptyInstance() => create();
  static $pb.PbList<CreateDomainResponse> createRepeated() => $pb.PbList<CreateDomainResponse>();
  @$core.pragma('dart2js:noInline')
  static CreateDomainResponse getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CreateDomainResponse>(create);
  static CreateDomainResponse? _defaultInstance;

  @$pb.TagNumber(1)
  SendingDomain get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(SendingDomain v) { setField(1, v); }
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => clearField(1);
  @$pb.TagNumber(1)
  SendingDomain ensureData() => $_ensure(0);
}

class GetDomainRequest extends $pb.GeneratedMessage {
  factory GetDomainRequest({
    $core.String? id,
  }) {
    final $result = create();
    if (id != null) {
      $result.id = id;
    }
    return $result;
  }
  GetDomainRequest._() : super();
  factory GetDomainRequest.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory GetDomainRequest.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'GetDomainRequest', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  GetDomainRequest clone() => GetDomainRequest()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  GetDomainRequest copyWith(void Function(GetDomainRequest) updates) => super.copyWith((message) => updates(message as GetDomainRequest)) as GetDomainRequest;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetDomainRequest create() => GetDomainRequest._();
  GetDomainRequest createEmptyInstance() => create();
  static $pb.PbList<GetDomainRequest> createRepeated() => $pb.PbList<GetDomainRequest>();
  @$core.pragma('dart2js:noInline')
  static GetDomainRequest getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetDomainRequest>(create);
  static GetDomainRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => clearField(1);
}

class GetDomainResponse extends $pb.GeneratedMessage {
  factory GetDomainResponse({
    SendingDomain? data,
  }) {
    final $result = create();
    if (data != null) {
      $result.data = data;
    }
    return $result;
  }
  GetDomainResponse._() : super();
  factory GetDomainResponse.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory GetDomainResponse.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'GetDomainResponse', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOM<SendingDomain>(1, _omitFieldNames ? '' : 'data', subBuilder: SendingDomain.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  GetDomainResponse clone() => GetDomainResponse()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  GetDomainResponse copyWith(void Function(GetDomainResponse) updates) => super.copyWith((message) => updates(message as GetDomainResponse)) as GetDomainResponse;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetDomainResponse create() => GetDomainResponse._();
  GetDomainResponse createEmptyInstance() => create();
  static $pb.PbList<GetDomainResponse> createRepeated() => $pb.PbList<GetDomainResponse>();
  @$core.pragma('dart2js:noInline')
  static GetDomainResponse getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetDomainResponse>(create);
  static GetDomainResponse? _defaultInstance;

  @$pb.TagNumber(1)
  SendingDomain get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(SendingDomain v) { setField(1, v); }
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => clearField(1);
  @$pb.TagNumber(1)
  SendingDomain ensureData() => $_ensure(0);
}

class ListDomainsRequest extends $pb.GeneratedMessage {
  factory ListDomainsRequest({
    $core.String? query,
    $core.int? pageSize,
    $core.String? pageToken,
  }) {
    final $result = create();
    if (query != null) {
      $result.query = query;
    }
    if (pageSize != null) {
      $result.pageSize = pageSize;
    }
    if (pageToken != null) {
      $result.pageToken = pageToken;
    }
    return $result;
  }
  ListDomainsRequest._() : super();
  factory ListDomainsRequest.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory ListDomainsRequest.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'ListDomainsRequest', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'query')
    ..a<$core.int>(2, _omitFieldNames ? '' : 'pageSize', $pb.PbFieldType.O3)
    ..aOS(3, _omitFieldNames ? '' : 'pageToken')
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  ListDomainsRequest clone() => ListDomainsRequest()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  ListDomainsRequest copyWith(void Function(ListDomainsRequest) updates) => super.copyWith((message) => updates(message as ListDomainsRequest)) as ListDomainsRequest;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ListDomainsRequest create() => ListDomainsRequest._();
  ListDomainsRequest createEmptyInstance() => create();
  static $pb.PbList<ListDomainsRequest> createRepeated() => $pb.PbList<ListDomainsRequest>();
  @$core.pragma('dart2js:noInline')
  static ListDomainsRequest getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ListDomainsRequest>(create);
  static ListDomainsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get query => $_getSZ(0);
  @$pb.TagNumber(1)
  set query($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasQuery() => $_has(0);
  @$pb.TagNumber(1)
  void clearQuery() => clearField(1);

  @$pb.TagNumber(2)
  $core.int get pageSize => $_getIZ(1);
  @$pb.TagNumber(2)
  set pageSize($core.int v) { $_setSignedInt32(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasPageSize() => $_has(1);
  @$pb.TagNumber(2)
  void clearPageSize() => clearField(2);

  @$pb.TagNumber(3)
  $core.String get pageToken => $_getSZ(2);
  @$pb.TagNumber(3)
  set pageToken($core.String v) { $_setString(2, v); }
  @$pb.TagNumber(3)
  $core.bool hasPageToken() => $_has(2);
  @$pb.TagNumber(3)
  void clearPageToken() => clearField(3);
}

class ListDomainsResponse extends $pb.GeneratedMessage {
  factory ListDomainsResponse({
    $core.Iterable<SendingDomain>? data,
    $core.String? nextPageToken,
  }) {
    final $result = create();
    if (data != null) {
      $result.data.addAll(data);
    }
    if (nextPageToken != null) {
      $result.nextPageToken = nextPageToken;
    }
    return $result;
  }
  ListDomainsResponse._() : super();
  factory ListDomainsResponse.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory ListDomainsResponse.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'ListDomainsResponse', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..pc<SendingDomain>(1, _omitFieldNames ? '' : 'data', $pb.PbFieldType.PM, subBuilder: SendingDomain.create)
    ..aOS(2, _omitFieldNames ? '' : 'nextPageToken')
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  ListDomainsResponse clone() => ListDomainsResponse()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  ListDomainsResponse copyWith(void Function(ListDomainsResponse) updates) => super.copyWith((message) => updates(message as ListDomainsResponse)) as ListDomainsResponse;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ListDomainsResponse create() => ListDomainsResponse._();
  ListDomainsResponse createEmptyInstance() => create();
  static $pb.PbList<ListDomainsResponse> createRepeated() => $pb.PbList<ListDomainsResponse>();
  @$core.pragma('dart2js:noInline')
  static ListDomainsResponse getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ListDomainsResponse>(create);
  static ListDomainsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<SendingDomain> get data => $_getList(0);

  @$pb.TagNumber(2)
  $core.String get nextPageToken => $_getSZ(1);
  @$pb.TagNumber(2)
  set nextPageToken($core.String v) { $_setString(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasNextPageToken() => $_has(1);
  @$pb.TagNumber(2)
  void clearNextPageToken() => clearField(2);
}

class VerifyDomainRequest extends $pb.GeneratedMessage {
  factory VerifyDomainRequest({
    $core.String? id,
  }) {
    final $result = create();
    if (id != null) {
      $result.id = id;
    }
    return $result;
  }
  VerifyDomainRequest._() : super();
  factory VerifyDomainRequest.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory VerifyDomainRequest.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'VerifyDomainRequest', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  VerifyDomainRequest clone() => VerifyDomainRequest()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  VerifyDomainRequest copyWith(void Function(VerifyDomainRequest) updates) => super.copyWith((message) => updates(message as VerifyDomainRequest)) as VerifyDomainRequest;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static VerifyDomainRequest create() => VerifyDomainRequest._();
  VerifyDomainRequest createEmptyInstance() => create();
  static $pb.PbList<VerifyDomainRequest> createRepeated() => $pb.PbList<VerifyDomainRequest>();
  @$core.pragma('dart2js:noInline')
  static VerifyDomainRequest getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<VerifyDomainRequest>(create);
  static VerifyDomainRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => clearField(1);
}

class VerifyDomainResponse extends $pb.GeneratedMessage {
  factory VerifyDomainResponse({
    SendingDomain? data,
    $core.bool? spfOk,
    $core.bool? dkimOk,
    $core.bool? dmarcOk,
    $core.Iterable<$core.String>? issues,
  }) {
    final $result = create();
    if (data != null) {
      $result.data = data;
    }
    if (spfOk != null) {
      $result.spfOk = spfOk;
    }
    if (dkimOk != null) {
      $result.dkimOk = dkimOk;
    }
    if (dmarcOk != null) {
      $result.dmarcOk = dmarcOk;
    }
    if (issues != null) {
      $result.issues.addAll(issues);
    }
    return $result;
  }
  VerifyDomainResponse._() : super();
  factory VerifyDomainResponse.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory VerifyDomainResponse.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'VerifyDomainResponse', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOM<SendingDomain>(1, _omitFieldNames ? '' : 'data', subBuilder: SendingDomain.create)
    ..aOB(2, _omitFieldNames ? '' : 'spfOk')
    ..aOB(3, _omitFieldNames ? '' : 'dkimOk')
    ..aOB(4, _omitFieldNames ? '' : 'dmarcOk')
    ..pPS(5, _omitFieldNames ? '' : 'issues')
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  VerifyDomainResponse clone() => VerifyDomainResponse()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  VerifyDomainResponse copyWith(void Function(VerifyDomainResponse) updates) => super.copyWith((message) => updates(message as VerifyDomainResponse)) as VerifyDomainResponse;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static VerifyDomainResponse create() => VerifyDomainResponse._();
  VerifyDomainResponse createEmptyInstance() => create();
  static $pb.PbList<VerifyDomainResponse> createRepeated() => $pb.PbList<VerifyDomainResponse>();
  @$core.pragma('dart2js:noInline')
  static VerifyDomainResponse getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<VerifyDomainResponse>(create);
  static VerifyDomainResponse? _defaultInstance;

  @$pb.TagNumber(1)
  SendingDomain get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(SendingDomain v) { setField(1, v); }
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => clearField(1);
  @$pb.TagNumber(1)
  SendingDomain ensureData() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.bool get spfOk => $_getBF(1);
  @$pb.TagNumber(2)
  set spfOk($core.bool v) { $_setBool(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasSpfOk() => $_has(1);
  @$pb.TagNumber(2)
  void clearSpfOk() => clearField(2);

  @$pb.TagNumber(3)
  $core.bool get dkimOk => $_getBF(2);
  @$pb.TagNumber(3)
  set dkimOk($core.bool v) { $_setBool(2, v); }
  @$pb.TagNumber(3)
  $core.bool hasDkimOk() => $_has(2);
  @$pb.TagNumber(3)
  void clearDkimOk() => clearField(3);

  @$pb.TagNumber(4)
  $core.bool get dmarcOk => $_getBF(3);
  @$pb.TagNumber(4)
  set dmarcOk($core.bool v) { $_setBool(3, v); }
  @$pb.TagNumber(4)
  $core.bool hasDmarcOk() => $_has(3);
  @$pb.TagNumber(4)
  void clearDmarcOk() => clearField(4);

  @$pb.TagNumber(5)
  $core.List<$core.String> get issues => $_getList(4);
}

class DeleteDomainRequest extends $pb.GeneratedMessage {
  factory DeleteDomainRequest({
    $core.String? id,
  }) {
    final $result = create();
    if (id != null) {
      $result.id = id;
    }
    return $result;
  }
  DeleteDomainRequest._() : super();
  factory DeleteDomainRequest.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory DeleteDomainRequest.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'DeleteDomainRequest', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  DeleteDomainRequest clone() => DeleteDomainRequest()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  DeleteDomainRequest copyWith(void Function(DeleteDomainRequest) updates) => super.copyWith((message) => updates(message as DeleteDomainRequest)) as DeleteDomainRequest;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static DeleteDomainRequest create() => DeleteDomainRequest._();
  DeleteDomainRequest createEmptyInstance() => create();
  static $pb.PbList<DeleteDomainRequest> createRepeated() => $pb.PbList<DeleteDomainRequest>();
  @$core.pragma('dart2js:noInline')
  static DeleteDomainRequest getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DeleteDomainRequest>(create);
  static DeleteDomainRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => clearField(1);
}

class DeleteDomainResponse extends $pb.GeneratedMessage {
  factory DeleteDomainResponse() => create();
  DeleteDomainResponse._() : super();
  factory DeleteDomainResponse.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory DeleteDomainResponse.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'DeleteDomainResponse', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  DeleteDomainResponse clone() => DeleteDomainResponse()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  DeleteDomainResponse copyWith(void Function(DeleteDomainResponse) updates) => super.copyWith((message) => updates(message as DeleteDomainResponse)) as DeleteDomainResponse;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static DeleteDomainResponse create() => DeleteDomainResponse._();
  DeleteDomainResponse createEmptyInstance() => create();
  static $pb.PbList<DeleteDomainResponse> createRepeated() => $pb.PbList<DeleteDomainResponse>();
  @$core.pragma('dart2js:noInline')
  static DeleteDomainResponse getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DeleteDomainResponse>(create);
  static DeleteDomainResponse? _defaultInstance;
}

/// --- DKIM ---
class RotateDKIMRequest extends $pb.GeneratedMessage {
  factory RotateDKIMRequest({
    $core.String? domainId,
    $core.String? algorithm,
  }) {
    final $result = create();
    if (domainId != null) {
      $result.domainId = domainId;
    }
    if (algorithm != null) {
      $result.algorithm = algorithm;
    }
    return $result;
  }
  RotateDKIMRequest._() : super();
  factory RotateDKIMRequest.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory RotateDKIMRequest.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'RotateDKIMRequest', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'domainId')
    ..aOS(2, _omitFieldNames ? '' : 'algorithm')
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  RotateDKIMRequest clone() => RotateDKIMRequest()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  RotateDKIMRequest copyWith(void Function(RotateDKIMRequest) updates) => super.copyWith((message) => updates(message as RotateDKIMRequest)) as RotateDKIMRequest;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RotateDKIMRequest create() => RotateDKIMRequest._();
  RotateDKIMRequest createEmptyInstance() => create();
  static $pb.PbList<RotateDKIMRequest> createRepeated() => $pb.PbList<RotateDKIMRequest>();
  @$core.pragma('dart2js:noInline')
  static RotateDKIMRequest getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RotateDKIMRequest>(create);
  static RotateDKIMRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get domainId => $_getSZ(0);
  @$pb.TagNumber(1)
  set domainId($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasDomainId() => $_has(0);
  @$pb.TagNumber(1)
  void clearDomainId() => clearField(1);

  @$pb.TagNumber(2)
  $core.String get algorithm => $_getSZ(1);
  @$pb.TagNumber(2)
  set algorithm($core.String v) { $_setString(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasAlgorithm() => $_has(1);
  @$pb.TagNumber(2)
  void clearAlgorithm() => clearField(2);
}

class RotateDKIMResponse extends $pb.GeneratedMessage {
  factory RotateDKIMResponse({
    DKIMKey? data,
  }) {
    final $result = create();
    if (data != null) {
      $result.data = data;
    }
    return $result;
  }
  RotateDKIMResponse._() : super();
  factory RotateDKIMResponse.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory RotateDKIMResponse.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'RotateDKIMResponse', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOM<DKIMKey>(1, _omitFieldNames ? '' : 'data', subBuilder: DKIMKey.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  RotateDKIMResponse clone() => RotateDKIMResponse()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  RotateDKIMResponse copyWith(void Function(RotateDKIMResponse) updates) => super.copyWith((message) => updates(message as RotateDKIMResponse)) as RotateDKIMResponse;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RotateDKIMResponse create() => RotateDKIMResponse._();
  RotateDKIMResponse createEmptyInstance() => create();
  static $pb.PbList<RotateDKIMResponse> createRepeated() => $pb.PbList<RotateDKIMResponse>();
  @$core.pragma('dart2js:noInline')
  static RotateDKIMResponse getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RotateDKIMResponse>(create);
  static RotateDKIMResponse? _defaultInstance;

  @$pb.TagNumber(1)
  DKIMKey get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(DKIMKey v) { setField(1, v); }
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => clearField(1);
  @$pb.TagNumber(1)
  DKIMKey ensureData() => $_ensure(0);
}

class ListDKIMKeysRequest extends $pb.GeneratedMessage {
  factory ListDKIMKeysRequest({
    $core.String? domainId,
  }) {
    final $result = create();
    if (domainId != null) {
      $result.domainId = domainId;
    }
    return $result;
  }
  ListDKIMKeysRequest._() : super();
  factory ListDKIMKeysRequest.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory ListDKIMKeysRequest.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'ListDKIMKeysRequest', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'domainId')
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  ListDKIMKeysRequest clone() => ListDKIMKeysRequest()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  ListDKIMKeysRequest copyWith(void Function(ListDKIMKeysRequest) updates) => super.copyWith((message) => updates(message as ListDKIMKeysRequest)) as ListDKIMKeysRequest;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ListDKIMKeysRequest create() => ListDKIMKeysRequest._();
  ListDKIMKeysRequest createEmptyInstance() => create();
  static $pb.PbList<ListDKIMKeysRequest> createRepeated() => $pb.PbList<ListDKIMKeysRequest>();
  @$core.pragma('dart2js:noInline')
  static ListDKIMKeysRequest getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ListDKIMKeysRequest>(create);
  static ListDKIMKeysRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get domainId => $_getSZ(0);
  @$pb.TagNumber(1)
  set domainId($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasDomainId() => $_has(0);
  @$pb.TagNumber(1)
  void clearDomainId() => clearField(1);
}

class ListDKIMKeysResponse extends $pb.GeneratedMessage {
  factory ListDKIMKeysResponse({
    $core.Iterable<DKIMKey>? data,
  }) {
    final $result = create();
    if (data != null) {
      $result.data.addAll(data);
    }
    return $result;
  }
  ListDKIMKeysResponse._() : super();
  factory ListDKIMKeysResponse.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory ListDKIMKeysResponse.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'ListDKIMKeysResponse', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..pc<DKIMKey>(1, _omitFieldNames ? '' : 'data', $pb.PbFieldType.PM, subBuilder: DKIMKey.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  ListDKIMKeysResponse clone() => ListDKIMKeysResponse()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  ListDKIMKeysResponse copyWith(void Function(ListDKIMKeysResponse) updates) => super.copyWith((message) => updates(message as ListDKIMKeysResponse)) as ListDKIMKeysResponse;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ListDKIMKeysResponse create() => ListDKIMKeysResponse._();
  ListDKIMKeysResponse createEmptyInstance() => create();
  static $pb.PbList<ListDKIMKeysResponse> createRepeated() => $pb.PbList<ListDKIMKeysResponse>();
  @$core.pragma('dart2js:noInline')
  static ListDKIMKeysResponse getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ListDKIMKeysResponse>(create);
  static ListDKIMKeysResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<DKIMKey> get data => $_getList(0);
}

/// --- IP Pool ---
class CreateIPPoolRequest extends $pb.GeneratedMessage {
  factory CreateIPPoolRequest({
    $core.String? name,
    $core.String? purpose,
    $4.Struct? extras,
  }) {
    final $result = create();
    if (name != null) {
      $result.name = name;
    }
    if (purpose != null) {
      $result.purpose = purpose;
    }
    if (extras != null) {
      $result.extras = extras;
    }
    return $result;
  }
  CreateIPPoolRequest._() : super();
  factory CreateIPPoolRequest.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory CreateIPPoolRequest.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'CreateIPPoolRequest', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aOS(2, _omitFieldNames ? '' : 'purpose')
    ..aOM<$4.Struct>(100, _omitFieldNames ? '' : 'extras', subBuilder: $4.Struct.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  CreateIPPoolRequest clone() => CreateIPPoolRequest()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  CreateIPPoolRequest copyWith(void Function(CreateIPPoolRequest) updates) => super.copyWith((message) => updates(message as CreateIPPoolRequest)) as CreateIPPoolRequest;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CreateIPPoolRequest create() => CreateIPPoolRequest._();
  CreateIPPoolRequest createEmptyInstance() => create();
  static $pb.PbList<CreateIPPoolRequest> createRepeated() => $pb.PbList<CreateIPPoolRequest>();
  @$core.pragma('dart2js:noInline')
  static CreateIPPoolRequest getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CreateIPPoolRequest>(create);
  static CreateIPPoolRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => clearField(1);

  @$pb.TagNumber(2)
  $core.String get purpose => $_getSZ(1);
  @$pb.TagNumber(2)
  set purpose($core.String v) { $_setString(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasPurpose() => $_has(1);
  @$pb.TagNumber(2)
  void clearPurpose() => clearField(2);

  @$pb.TagNumber(100)
  $4.Struct get extras => $_getN(2);
  @$pb.TagNumber(100)
  set extras($4.Struct v) { setField(100, v); }
  @$pb.TagNumber(100)
  $core.bool hasExtras() => $_has(2);
  @$pb.TagNumber(100)
  void clearExtras() => clearField(100);
  @$pb.TagNumber(100)
  $4.Struct ensureExtras() => $_ensure(2);
}

class CreateIPPoolResponse extends $pb.GeneratedMessage {
  factory CreateIPPoolResponse({
    IPPool? data,
  }) {
    final $result = create();
    if (data != null) {
      $result.data = data;
    }
    return $result;
  }
  CreateIPPoolResponse._() : super();
  factory CreateIPPoolResponse.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory CreateIPPoolResponse.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'CreateIPPoolResponse', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOM<IPPool>(1, _omitFieldNames ? '' : 'data', subBuilder: IPPool.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  CreateIPPoolResponse clone() => CreateIPPoolResponse()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  CreateIPPoolResponse copyWith(void Function(CreateIPPoolResponse) updates) => super.copyWith((message) => updates(message as CreateIPPoolResponse)) as CreateIPPoolResponse;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CreateIPPoolResponse create() => CreateIPPoolResponse._();
  CreateIPPoolResponse createEmptyInstance() => create();
  static $pb.PbList<CreateIPPoolResponse> createRepeated() => $pb.PbList<CreateIPPoolResponse>();
  @$core.pragma('dart2js:noInline')
  static CreateIPPoolResponse getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CreateIPPoolResponse>(create);
  static CreateIPPoolResponse? _defaultInstance;

  @$pb.TagNumber(1)
  IPPool get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(IPPool v) { setField(1, v); }
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => clearField(1);
  @$pb.TagNumber(1)
  IPPool ensureData() => $_ensure(0);
}

class GetIPPoolRequest extends $pb.GeneratedMessage {
  factory GetIPPoolRequest({
    $core.String? id,
  }) {
    final $result = create();
    if (id != null) {
      $result.id = id;
    }
    return $result;
  }
  GetIPPoolRequest._() : super();
  factory GetIPPoolRequest.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory GetIPPoolRequest.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'GetIPPoolRequest', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  GetIPPoolRequest clone() => GetIPPoolRequest()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  GetIPPoolRequest copyWith(void Function(GetIPPoolRequest) updates) => super.copyWith((message) => updates(message as GetIPPoolRequest)) as GetIPPoolRequest;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetIPPoolRequest create() => GetIPPoolRequest._();
  GetIPPoolRequest createEmptyInstance() => create();
  static $pb.PbList<GetIPPoolRequest> createRepeated() => $pb.PbList<GetIPPoolRequest>();
  @$core.pragma('dart2js:noInline')
  static GetIPPoolRequest getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetIPPoolRequest>(create);
  static GetIPPoolRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => clearField(1);
}

class GetIPPoolResponse extends $pb.GeneratedMessage {
  factory GetIPPoolResponse({
    IPPool? data,
  }) {
    final $result = create();
    if (data != null) {
      $result.data = data;
    }
    return $result;
  }
  GetIPPoolResponse._() : super();
  factory GetIPPoolResponse.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory GetIPPoolResponse.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'GetIPPoolResponse', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOM<IPPool>(1, _omitFieldNames ? '' : 'data', subBuilder: IPPool.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  GetIPPoolResponse clone() => GetIPPoolResponse()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  GetIPPoolResponse copyWith(void Function(GetIPPoolResponse) updates) => super.copyWith((message) => updates(message as GetIPPoolResponse)) as GetIPPoolResponse;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetIPPoolResponse create() => GetIPPoolResponse._();
  GetIPPoolResponse createEmptyInstance() => create();
  static $pb.PbList<GetIPPoolResponse> createRepeated() => $pb.PbList<GetIPPoolResponse>();
  @$core.pragma('dart2js:noInline')
  static GetIPPoolResponse getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetIPPoolResponse>(create);
  static GetIPPoolResponse? _defaultInstance;

  @$pb.TagNumber(1)
  IPPool get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(IPPool v) { setField(1, v); }
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => clearField(1);
  @$pb.TagNumber(1)
  IPPool ensureData() => $_ensure(0);
}

class ListIPPoolsRequest extends $pb.GeneratedMessage {
  factory ListIPPoolsRequest({
    $core.String? query,
    $core.int? pageSize,
    $core.String? pageToken,
  }) {
    final $result = create();
    if (query != null) {
      $result.query = query;
    }
    if (pageSize != null) {
      $result.pageSize = pageSize;
    }
    if (pageToken != null) {
      $result.pageToken = pageToken;
    }
    return $result;
  }
  ListIPPoolsRequest._() : super();
  factory ListIPPoolsRequest.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory ListIPPoolsRequest.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'ListIPPoolsRequest', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'query')
    ..a<$core.int>(2, _omitFieldNames ? '' : 'pageSize', $pb.PbFieldType.O3)
    ..aOS(3, _omitFieldNames ? '' : 'pageToken')
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  ListIPPoolsRequest clone() => ListIPPoolsRequest()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  ListIPPoolsRequest copyWith(void Function(ListIPPoolsRequest) updates) => super.copyWith((message) => updates(message as ListIPPoolsRequest)) as ListIPPoolsRequest;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ListIPPoolsRequest create() => ListIPPoolsRequest._();
  ListIPPoolsRequest createEmptyInstance() => create();
  static $pb.PbList<ListIPPoolsRequest> createRepeated() => $pb.PbList<ListIPPoolsRequest>();
  @$core.pragma('dart2js:noInline')
  static ListIPPoolsRequest getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ListIPPoolsRequest>(create);
  static ListIPPoolsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get query => $_getSZ(0);
  @$pb.TagNumber(1)
  set query($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasQuery() => $_has(0);
  @$pb.TagNumber(1)
  void clearQuery() => clearField(1);

  @$pb.TagNumber(2)
  $core.int get pageSize => $_getIZ(1);
  @$pb.TagNumber(2)
  set pageSize($core.int v) { $_setSignedInt32(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasPageSize() => $_has(1);
  @$pb.TagNumber(2)
  void clearPageSize() => clearField(2);

  @$pb.TagNumber(3)
  $core.String get pageToken => $_getSZ(2);
  @$pb.TagNumber(3)
  set pageToken($core.String v) { $_setString(2, v); }
  @$pb.TagNumber(3)
  $core.bool hasPageToken() => $_has(2);
  @$pb.TagNumber(3)
  void clearPageToken() => clearField(3);
}

class ListIPPoolsResponse extends $pb.GeneratedMessage {
  factory ListIPPoolsResponse({
    $core.Iterable<IPPool>? data,
    $core.String? nextPageToken,
  }) {
    final $result = create();
    if (data != null) {
      $result.data.addAll(data);
    }
    if (nextPageToken != null) {
      $result.nextPageToken = nextPageToken;
    }
    return $result;
  }
  ListIPPoolsResponse._() : super();
  factory ListIPPoolsResponse.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory ListIPPoolsResponse.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'ListIPPoolsResponse', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..pc<IPPool>(1, _omitFieldNames ? '' : 'data', $pb.PbFieldType.PM, subBuilder: IPPool.create)
    ..aOS(2, _omitFieldNames ? '' : 'nextPageToken')
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  ListIPPoolsResponse clone() => ListIPPoolsResponse()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  ListIPPoolsResponse copyWith(void Function(ListIPPoolsResponse) updates) => super.copyWith((message) => updates(message as ListIPPoolsResponse)) as ListIPPoolsResponse;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ListIPPoolsResponse create() => ListIPPoolsResponse._();
  ListIPPoolsResponse createEmptyInstance() => create();
  static $pb.PbList<ListIPPoolsResponse> createRepeated() => $pb.PbList<ListIPPoolsResponse>();
  @$core.pragma('dart2js:noInline')
  static ListIPPoolsResponse getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ListIPPoolsResponse>(create);
  static ListIPPoolsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<IPPool> get data => $_getList(0);

  @$pb.TagNumber(2)
  $core.String get nextPageToken => $_getSZ(1);
  @$pb.TagNumber(2)
  set nextPageToken($core.String v) { $_setString(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasNextPageToken() => $_has(1);
  @$pb.TagNumber(2)
  void clearNextPageToken() => clearField(2);
}

class AddIPToPoolRequest extends $pb.GeneratedMessage {
  factory AddIPToPoolRequest({
    $core.String? poolId,
    $core.String? ip,
    $core.String? ptrRecord,
  }) {
    final $result = create();
    if (poolId != null) {
      $result.poolId = poolId;
    }
    if (ip != null) {
      $result.ip = ip;
    }
    if (ptrRecord != null) {
      $result.ptrRecord = ptrRecord;
    }
    return $result;
  }
  AddIPToPoolRequest._() : super();
  factory AddIPToPoolRequest.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory AddIPToPoolRequest.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'AddIPToPoolRequest', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'poolId')
    ..aOS(2, _omitFieldNames ? '' : 'ip')
    ..aOS(3, _omitFieldNames ? '' : 'ptrRecord')
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  AddIPToPoolRequest clone() => AddIPToPoolRequest()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  AddIPToPoolRequest copyWith(void Function(AddIPToPoolRequest) updates) => super.copyWith((message) => updates(message as AddIPToPoolRequest)) as AddIPToPoolRequest;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static AddIPToPoolRequest create() => AddIPToPoolRequest._();
  AddIPToPoolRequest createEmptyInstance() => create();
  static $pb.PbList<AddIPToPoolRequest> createRepeated() => $pb.PbList<AddIPToPoolRequest>();
  @$core.pragma('dart2js:noInline')
  static AddIPToPoolRequest getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<AddIPToPoolRequest>(create);
  static AddIPToPoolRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get poolId => $_getSZ(0);
  @$pb.TagNumber(1)
  set poolId($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasPoolId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPoolId() => clearField(1);

  @$pb.TagNumber(2)
  $core.String get ip => $_getSZ(1);
  @$pb.TagNumber(2)
  set ip($core.String v) { $_setString(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasIp() => $_has(1);
  @$pb.TagNumber(2)
  void clearIp() => clearField(2);

  @$pb.TagNumber(3)
  $core.String get ptrRecord => $_getSZ(2);
  @$pb.TagNumber(3)
  set ptrRecord($core.String v) { $_setString(2, v); }
  @$pb.TagNumber(3)
  $core.bool hasPtrRecord() => $_has(2);
  @$pb.TagNumber(3)
  void clearPtrRecord() => clearField(3);
}

class AddIPToPoolResponse extends $pb.GeneratedMessage {
  factory AddIPToPoolResponse({
    IPAddress? data,
  }) {
    final $result = create();
    if (data != null) {
      $result.data = data;
    }
    return $result;
  }
  AddIPToPoolResponse._() : super();
  factory AddIPToPoolResponse.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory AddIPToPoolResponse.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'AddIPToPoolResponse', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOM<IPAddress>(1, _omitFieldNames ? '' : 'data', subBuilder: IPAddress.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  AddIPToPoolResponse clone() => AddIPToPoolResponse()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  AddIPToPoolResponse copyWith(void Function(AddIPToPoolResponse) updates) => super.copyWith((message) => updates(message as AddIPToPoolResponse)) as AddIPToPoolResponse;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static AddIPToPoolResponse create() => AddIPToPoolResponse._();
  AddIPToPoolResponse createEmptyInstance() => create();
  static $pb.PbList<AddIPToPoolResponse> createRepeated() => $pb.PbList<AddIPToPoolResponse>();
  @$core.pragma('dart2js:noInline')
  static AddIPToPoolResponse getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<AddIPToPoolResponse>(create);
  static AddIPToPoolResponse? _defaultInstance;

  @$pb.TagNumber(1)
  IPAddress get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(IPAddress v) { setField(1, v); }
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => clearField(1);
  @$pb.TagNumber(1)
  IPAddress ensureData() => $_ensure(0);
}

class RemoveIPFromPoolRequest extends $pb.GeneratedMessage {
  factory RemoveIPFromPoolRequest({
    $core.String? poolId,
    $core.String? ipId,
  }) {
    final $result = create();
    if (poolId != null) {
      $result.poolId = poolId;
    }
    if (ipId != null) {
      $result.ipId = ipId;
    }
    return $result;
  }
  RemoveIPFromPoolRequest._() : super();
  factory RemoveIPFromPoolRequest.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory RemoveIPFromPoolRequest.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'RemoveIPFromPoolRequest', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'poolId')
    ..aOS(2, _omitFieldNames ? '' : 'ipId')
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  RemoveIPFromPoolRequest clone() => RemoveIPFromPoolRequest()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  RemoveIPFromPoolRequest copyWith(void Function(RemoveIPFromPoolRequest) updates) => super.copyWith((message) => updates(message as RemoveIPFromPoolRequest)) as RemoveIPFromPoolRequest;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RemoveIPFromPoolRequest create() => RemoveIPFromPoolRequest._();
  RemoveIPFromPoolRequest createEmptyInstance() => create();
  static $pb.PbList<RemoveIPFromPoolRequest> createRepeated() => $pb.PbList<RemoveIPFromPoolRequest>();
  @$core.pragma('dart2js:noInline')
  static RemoveIPFromPoolRequest getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RemoveIPFromPoolRequest>(create);
  static RemoveIPFromPoolRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get poolId => $_getSZ(0);
  @$pb.TagNumber(1)
  set poolId($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasPoolId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPoolId() => clearField(1);

  @$pb.TagNumber(2)
  $core.String get ipId => $_getSZ(1);
  @$pb.TagNumber(2)
  set ipId($core.String v) { $_setString(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasIpId() => $_has(1);
  @$pb.TagNumber(2)
  void clearIpId() => clearField(2);
}

class RemoveIPFromPoolResponse extends $pb.GeneratedMessage {
  factory RemoveIPFromPoolResponse() => create();
  RemoveIPFromPoolResponse._() : super();
  factory RemoveIPFromPoolResponse.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory RemoveIPFromPoolResponse.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'RemoveIPFromPoolResponse', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  RemoveIPFromPoolResponse clone() => RemoveIPFromPoolResponse()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  RemoveIPFromPoolResponse copyWith(void Function(RemoveIPFromPoolResponse) updates) => super.copyWith((message) => updates(message as RemoveIPFromPoolResponse)) as RemoveIPFromPoolResponse;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RemoveIPFromPoolResponse create() => RemoveIPFromPoolResponse._();
  RemoveIPFromPoolResponse createEmptyInstance() => create();
  static $pb.PbList<RemoveIPFromPoolResponse> createRepeated() => $pb.PbList<RemoveIPFromPoolResponse>();
  @$core.pragma('dart2js:noInline')
  static RemoveIPFromPoolResponse getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RemoveIPFromPoolResponse>(create);
  static RemoveIPFromPoolResponse? _defaultInstance;
}

/// --- Warmup ---
class CreateWarmupPlanRequest extends $pb.GeneratedMessage {
  factory CreateWarmupPlanRequest({
    $core.String? poolId,
    $core.String? domainId,
    $4.Struct? schedule,
  }) {
    final $result = create();
    if (poolId != null) {
      $result.poolId = poolId;
    }
    if (domainId != null) {
      $result.domainId = domainId;
    }
    if (schedule != null) {
      $result.schedule = schedule;
    }
    return $result;
  }
  CreateWarmupPlanRequest._() : super();
  factory CreateWarmupPlanRequest.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory CreateWarmupPlanRequest.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'CreateWarmupPlanRequest', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'poolId')
    ..aOS(2, _omitFieldNames ? '' : 'domainId')
    ..aOM<$4.Struct>(3, _omitFieldNames ? '' : 'schedule', subBuilder: $4.Struct.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  CreateWarmupPlanRequest clone() => CreateWarmupPlanRequest()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  CreateWarmupPlanRequest copyWith(void Function(CreateWarmupPlanRequest) updates) => super.copyWith((message) => updates(message as CreateWarmupPlanRequest)) as CreateWarmupPlanRequest;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CreateWarmupPlanRequest create() => CreateWarmupPlanRequest._();
  CreateWarmupPlanRequest createEmptyInstance() => create();
  static $pb.PbList<CreateWarmupPlanRequest> createRepeated() => $pb.PbList<CreateWarmupPlanRequest>();
  @$core.pragma('dart2js:noInline')
  static CreateWarmupPlanRequest getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CreateWarmupPlanRequest>(create);
  static CreateWarmupPlanRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get poolId => $_getSZ(0);
  @$pb.TagNumber(1)
  set poolId($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasPoolId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPoolId() => clearField(1);

  @$pb.TagNumber(2)
  $core.String get domainId => $_getSZ(1);
  @$pb.TagNumber(2)
  set domainId($core.String v) { $_setString(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasDomainId() => $_has(1);
  @$pb.TagNumber(2)
  void clearDomainId() => clearField(2);

  @$pb.TagNumber(3)
  $4.Struct get schedule => $_getN(2);
  @$pb.TagNumber(3)
  set schedule($4.Struct v) { setField(3, v); }
  @$pb.TagNumber(3)
  $core.bool hasSchedule() => $_has(2);
  @$pb.TagNumber(3)
  void clearSchedule() => clearField(3);
  @$pb.TagNumber(3)
  $4.Struct ensureSchedule() => $_ensure(2);
}

class CreateWarmupPlanResponse extends $pb.GeneratedMessage {
  factory CreateWarmupPlanResponse({
    WarmupPlan? data,
  }) {
    final $result = create();
    if (data != null) {
      $result.data = data;
    }
    return $result;
  }
  CreateWarmupPlanResponse._() : super();
  factory CreateWarmupPlanResponse.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory CreateWarmupPlanResponse.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'CreateWarmupPlanResponse', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOM<WarmupPlan>(1, _omitFieldNames ? '' : 'data', subBuilder: WarmupPlan.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  CreateWarmupPlanResponse clone() => CreateWarmupPlanResponse()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  CreateWarmupPlanResponse copyWith(void Function(CreateWarmupPlanResponse) updates) => super.copyWith((message) => updates(message as CreateWarmupPlanResponse)) as CreateWarmupPlanResponse;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CreateWarmupPlanResponse create() => CreateWarmupPlanResponse._();
  CreateWarmupPlanResponse createEmptyInstance() => create();
  static $pb.PbList<CreateWarmupPlanResponse> createRepeated() => $pb.PbList<CreateWarmupPlanResponse>();
  @$core.pragma('dart2js:noInline')
  static CreateWarmupPlanResponse getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CreateWarmupPlanResponse>(create);
  static CreateWarmupPlanResponse? _defaultInstance;

  @$pb.TagNumber(1)
  WarmupPlan get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(WarmupPlan v) { setField(1, v); }
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => clearField(1);
  @$pb.TagNumber(1)
  WarmupPlan ensureData() => $_ensure(0);
}

class GetWarmupPlanRequest extends $pb.GeneratedMessage {
  factory GetWarmupPlanRequest({
    $core.String? id,
  }) {
    final $result = create();
    if (id != null) {
      $result.id = id;
    }
    return $result;
  }
  GetWarmupPlanRequest._() : super();
  factory GetWarmupPlanRequest.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory GetWarmupPlanRequest.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'GetWarmupPlanRequest', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  GetWarmupPlanRequest clone() => GetWarmupPlanRequest()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  GetWarmupPlanRequest copyWith(void Function(GetWarmupPlanRequest) updates) => super.copyWith((message) => updates(message as GetWarmupPlanRequest)) as GetWarmupPlanRequest;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetWarmupPlanRequest create() => GetWarmupPlanRequest._();
  GetWarmupPlanRequest createEmptyInstance() => create();
  static $pb.PbList<GetWarmupPlanRequest> createRepeated() => $pb.PbList<GetWarmupPlanRequest>();
  @$core.pragma('dart2js:noInline')
  static GetWarmupPlanRequest getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetWarmupPlanRequest>(create);
  static GetWarmupPlanRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => clearField(1);
}

class GetWarmupPlanResponse extends $pb.GeneratedMessage {
  factory GetWarmupPlanResponse({
    WarmupPlan? data,
  }) {
    final $result = create();
    if (data != null) {
      $result.data = data;
    }
    return $result;
  }
  GetWarmupPlanResponse._() : super();
  factory GetWarmupPlanResponse.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory GetWarmupPlanResponse.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'GetWarmupPlanResponse', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOM<WarmupPlan>(1, _omitFieldNames ? '' : 'data', subBuilder: WarmupPlan.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  GetWarmupPlanResponse clone() => GetWarmupPlanResponse()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  GetWarmupPlanResponse copyWith(void Function(GetWarmupPlanResponse) updates) => super.copyWith((message) => updates(message as GetWarmupPlanResponse)) as GetWarmupPlanResponse;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetWarmupPlanResponse create() => GetWarmupPlanResponse._();
  GetWarmupPlanResponse createEmptyInstance() => create();
  static $pb.PbList<GetWarmupPlanResponse> createRepeated() => $pb.PbList<GetWarmupPlanResponse>();
  @$core.pragma('dart2js:noInline')
  static GetWarmupPlanResponse getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetWarmupPlanResponse>(create);
  static GetWarmupPlanResponse? _defaultInstance;

  @$pb.TagNumber(1)
  WarmupPlan get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(WarmupPlan v) { setField(1, v); }
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => clearField(1);
  @$pb.TagNumber(1)
  WarmupPlan ensureData() => $_ensure(0);
}

class PauseWarmupRequest extends $pb.GeneratedMessage {
  factory PauseWarmupRequest({
    $core.String? id,
  }) {
    final $result = create();
    if (id != null) {
      $result.id = id;
    }
    return $result;
  }
  PauseWarmupRequest._() : super();
  factory PauseWarmupRequest.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory PauseWarmupRequest.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'PauseWarmupRequest', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  PauseWarmupRequest clone() => PauseWarmupRequest()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  PauseWarmupRequest copyWith(void Function(PauseWarmupRequest) updates) => super.copyWith((message) => updates(message as PauseWarmupRequest)) as PauseWarmupRequest;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static PauseWarmupRequest create() => PauseWarmupRequest._();
  PauseWarmupRequest createEmptyInstance() => create();
  static $pb.PbList<PauseWarmupRequest> createRepeated() => $pb.PbList<PauseWarmupRequest>();
  @$core.pragma('dart2js:noInline')
  static PauseWarmupRequest getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PauseWarmupRequest>(create);
  static PauseWarmupRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => clearField(1);
}

class PauseWarmupResponse extends $pb.GeneratedMessage {
  factory PauseWarmupResponse({
    WarmupPlan? data,
  }) {
    final $result = create();
    if (data != null) {
      $result.data = data;
    }
    return $result;
  }
  PauseWarmupResponse._() : super();
  factory PauseWarmupResponse.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory PauseWarmupResponse.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'PauseWarmupResponse', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOM<WarmupPlan>(1, _omitFieldNames ? '' : 'data', subBuilder: WarmupPlan.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  PauseWarmupResponse clone() => PauseWarmupResponse()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  PauseWarmupResponse copyWith(void Function(PauseWarmupResponse) updates) => super.copyWith((message) => updates(message as PauseWarmupResponse)) as PauseWarmupResponse;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static PauseWarmupResponse create() => PauseWarmupResponse._();
  PauseWarmupResponse createEmptyInstance() => create();
  static $pb.PbList<PauseWarmupResponse> createRepeated() => $pb.PbList<PauseWarmupResponse>();
  @$core.pragma('dart2js:noInline')
  static PauseWarmupResponse getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PauseWarmupResponse>(create);
  static PauseWarmupResponse? _defaultInstance;

  @$pb.TagNumber(1)
  WarmupPlan get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(WarmupPlan v) { setField(1, v); }
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => clearField(1);
  @$pb.TagNumber(1)
  WarmupPlan ensureData() => $_ensure(0);
}

class ResumeWarmupRequest extends $pb.GeneratedMessage {
  factory ResumeWarmupRequest({
    $core.String? id,
  }) {
    final $result = create();
    if (id != null) {
      $result.id = id;
    }
    return $result;
  }
  ResumeWarmupRequest._() : super();
  factory ResumeWarmupRequest.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory ResumeWarmupRequest.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'ResumeWarmupRequest', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  ResumeWarmupRequest clone() => ResumeWarmupRequest()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  ResumeWarmupRequest copyWith(void Function(ResumeWarmupRequest) updates) => super.copyWith((message) => updates(message as ResumeWarmupRequest)) as ResumeWarmupRequest;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ResumeWarmupRequest create() => ResumeWarmupRequest._();
  ResumeWarmupRequest createEmptyInstance() => create();
  static $pb.PbList<ResumeWarmupRequest> createRepeated() => $pb.PbList<ResumeWarmupRequest>();
  @$core.pragma('dart2js:noInline')
  static ResumeWarmupRequest getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ResumeWarmupRequest>(create);
  static ResumeWarmupRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => clearField(1);
}

class ResumeWarmupResponse extends $pb.GeneratedMessage {
  factory ResumeWarmupResponse({
    WarmupPlan? data,
  }) {
    final $result = create();
    if (data != null) {
      $result.data = data;
    }
    return $result;
  }
  ResumeWarmupResponse._() : super();
  factory ResumeWarmupResponse.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory ResumeWarmupResponse.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'ResumeWarmupResponse', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOM<WarmupPlan>(1, _omitFieldNames ? '' : 'data', subBuilder: WarmupPlan.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  ResumeWarmupResponse clone() => ResumeWarmupResponse()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  ResumeWarmupResponse copyWith(void Function(ResumeWarmupResponse) updates) => super.copyWith((message) => updates(message as ResumeWarmupResponse)) as ResumeWarmupResponse;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ResumeWarmupResponse create() => ResumeWarmupResponse._();
  ResumeWarmupResponse createEmptyInstance() => create();
  static $pb.PbList<ResumeWarmupResponse> createRepeated() => $pb.PbList<ResumeWarmupResponse>();
  @$core.pragma('dart2js:noInline')
  static ResumeWarmupResponse getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ResumeWarmupResponse>(create);
  static ResumeWarmupResponse? _defaultInstance;

  @$pb.TagNumber(1)
  WarmupPlan get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(WarmupPlan v) { setField(1, v); }
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => clearField(1);
  @$pb.TagNumber(1)
  WarmupPlan ensureData() => $_ensure(0);
}

/// --- Policy ---
class CreatePolicyRequest extends $pb.GeneratedMessage {
  factory CreatePolicyRequest({
    $core.String? name,
    $core.String? description,
    $core.int? priority,
    $4.Struct? conditions,
    $4.Struct? actions,
    $core.int? cooldownSeconds,
  }) {
    final $result = create();
    if (name != null) {
      $result.name = name;
    }
    if (description != null) {
      $result.description = description;
    }
    if (priority != null) {
      $result.priority = priority;
    }
    if (conditions != null) {
      $result.conditions = conditions;
    }
    if (actions != null) {
      $result.actions = actions;
    }
    if (cooldownSeconds != null) {
      $result.cooldownSeconds = cooldownSeconds;
    }
    return $result;
  }
  CreatePolicyRequest._() : super();
  factory CreatePolicyRequest.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory CreatePolicyRequest.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'CreatePolicyRequest', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aOS(2, _omitFieldNames ? '' : 'description')
    ..a<$core.int>(3, _omitFieldNames ? '' : 'priority', $pb.PbFieldType.O3)
    ..aOM<$4.Struct>(10, _omitFieldNames ? '' : 'conditions', subBuilder: $4.Struct.create)
    ..aOM<$4.Struct>(11, _omitFieldNames ? '' : 'actions', subBuilder: $4.Struct.create)
    ..a<$core.int>(12, _omitFieldNames ? '' : 'cooldownSeconds', $pb.PbFieldType.O3)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  CreatePolicyRequest clone() => CreatePolicyRequest()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  CreatePolicyRequest copyWith(void Function(CreatePolicyRequest) updates) => super.copyWith((message) => updates(message as CreatePolicyRequest)) as CreatePolicyRequest;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CreatePolicyRequest create() => CreatePolicyRequest._();
  CreatePolicyRequest createEmptyInstance() => create();
  static $pb.PbList<CreatePolicyRequest> createRepeated() => $pb.PbList<CreatePolicyRequest>();
  @$core.pragma('dart2js:noInline')
  static CreatePolicyRequest getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CreatePolicyRequest>(create);
  static CreatePolicyRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => clearField(1);

  @$pb.TagNumber(2)
  $core.String get description => $_getSZ(1);
  @$pb.TagNumber(2)
  set description($core.String v) { $_setString(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasDescription() => $_has(1);
  @$pb.TagNumber(2)
  void clearDescription() => clearField(2);

  @$pb.TagNumber(3)
  $core.int get priority => $_getIZ(2);
  @$pb.TagNumber(3)
  set priority($core.int v) { $_setSignedInt32(2, v); }
  @$pb.TagNumber(3)
  $core.bool hasPriority() => $_has(2);
  @$pb.TagNumber(3)
  void clearPriority() => clearField(3);

  @$pb.TagNumber(10)
  $4.Struct get conditions => $_getN(3);
  @$pb.TagNumber(10)
  set conditions($4.Struct v) { setField(10, v); }
  @$pb.TagNumber(10)
  $core.bool hasConditions() => $_has(3);
  @$pb.TagNumber(10)
  void clearConditions() => clearField(10);
  @$pb.TagNumber(10)
  $4.Struct ensureConditions() => $_ensure(3);

  @$pb.TagNumber(11)
  $4.Struct get actions => $_getN(4);
  @$pb.TagNumber(11)
  set actions($4.Struct v) { setField(11, v); }
  @$pb.TagNumber(11)
  $core.bool hasActions() => $_has(4);
  @$pb.TagNumber(11)
  void clearActions() => clearField(11);
  @$pb.TagNumber(11)
  $4.Struct ensureActions() => $_ensure(4);

  @$pb.TagNumber(12)
  $core.int get cooldownSeconds => $_getIZ(5);
  @$pb.TagNumber(12)
  set cooldownSeconds($core.int v) { $_setSignedInt32(5, v); }
  @$pb.TagNumber(12)
  $core.bool hasCooldownSeconds() => $_has(5);
  @$pb.TagNumber(12)
  void clearCooldownSeconds() => clearField(12);
}

class CreatePolicyResponse extends $pb.GeneratedMessage {
  factory CreatePolicyResponse({
    Policy? data,
  }) {
    final $result = create();
    if (data != null) {
      $result.data = data;
    }
    return $result;
  }
  CreatePolicyResponse._() : super();
  factory CreatePolicyResponse.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory CreatePolicyResponse.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'CreatePolicyResponse', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOM<Policy>(1, _omitFieldNames ? '' : 'data', subBuilder: Policy.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  CreatePolicyResponse clone() => CreatePolicyResponse()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  CreatePolicyResponse copyWith(void Function(CreatePolicyResponse) updates) => super.copyWith((message) => updates(message as CreatePolicyResponse)) as CreatePolicyResponse;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CreatePolicyResponse create() => CreatePolicyResponse._();
  CreatePolicyResponse createEmptyInstance() => create();
  static $pb.PbList<CreatePolicyResponse> createRepeated() => $pb.PbList<CreatePolicyResponse>();
  @$core.pragma('dart2js:noInline')
  static CreatePolicyResponse getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CreatePolicyResponse>(create);
  static CreatePolicyResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Policy get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(Policy v) { setField(1, v); }
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => clearField(1);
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
    $4.Struct? conditions,
    $4.Struct? actions,
    $core.int? cooldownSeconds,
  }) {
    final $result = create();
    if (id != null) {
      $result.id = id;
    }
    if (name != null) {
      $result.name = name;
    }
    if (description != null) {
      $result.description = description;
    }
    if (priority != null) {
      $result.priority = priority;
    }
    if (enabled != null) {
      $result.enabled = enabled;
    }
    if (conditions != null) {
      $result.conditions = conditions;
    }
    if (actions != null) {
      $result.actions = actions;
    }
    if (cooldownSeconds != null) {
      $result.cooldownSeconds = cooldownSeconds;
    }
    return $result;
  }
  UpdatePolicyRequest._() : super();
  factory UpdatePolicyRequest.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory UpdatePolicyRequest.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'UpdatePolicyRequest', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'description')
    ..a<$core.int>(4, _omitFieldNames ? '' : 'priority', $pb.PbFieldType.O3)
    ..aOB(5, _omitFieldNames ? '' : 'enabled')
    ..aOM<$4.Struct>(10, _omitFieldNames ? '' : 'conditions', subBuilder: $4.Struct.create)
    ..aOM<$4.Struct>(11, _omitFieldNames ? '' : 'actions', subBuilder: $4.Struct.create)
    ..a<$core.int>(12, _omitFieldNames ? '' : 'cooldownSeconds', $pb.PbFieldType.O3)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  UpdatePolicyRequest clone() => UpdatePolicyRequest()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  UpdatePolicyRequest copyWith(void Function(UpdatePolicyRequest) updates) => super.copyWith((message) => updates(message as UpdatePolicyRequest)) as UpdatePolicyRequest;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static UpdatePolicyRequest create() => UpdatePolicyRequest._();
  UpdatePolicyRequest createEmptyInstance() => create();
  static $pb.PbList<UpdatePolicyRequest> createRepeated() => $pb.PbList<UpdatePolicyRequest>();
  @$core.pragma('dart2js:noInline')
  static UpdatePolicyRequest getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<UpdatePolicyRequest>(create);
  static UpdatePolicyRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String v) { $_setString(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => clearField(2);

  @$pb.TagNumber(3)
  $core.String get description => $_getSZ(2);
  @$pb.TagNumber(3)
  set description($core.String v) { $_setString(2, v); }
  @$pb.TagNumber(3)
  $core.bool hasDescription() => $_has(2);
  @$pb.TagNumber(3)
  void clearDescription() => clearField(3);

  @$pb.TagNumber(4)
  $core.int get priority => $_getIZ(3);
  @$pb.TagNumber(4)
  set priority($core.int v) { $_setSignedInt32(3, v); }
  @$pb.TagNumber(4)
  $core.bool hasPriority() => $_has(3);
  @$pb.TagNumber(4)
  void clearPriority() => clearField(4);

  @$pb.TagNumber(5)
  $core.bool get enabled => $_getBF(4);
  @$pb.TagNumber(5)
  set enabled($core.bool v) { $_setBool(4, v); }
  @$pb.TagNumber(5)
  $core.bool hasEnabled() => $_has(4);
  @$pb.TagNumber(5)
  void clearEnabled() => clearField(5);

  @$pb.TagNumber(10)
  $4.Struct get conditions => $_getN(5);
  @$pb.TagNumber(10)
  set conditions($4.Struct v) { setField(10, v); }
  @$pb.TagNumber(10)
  $core.bool hasConditions() => $_has(5);
  @$pb.TagNumber(10)
  void clearConditions() => clearField(10);
  @$pb.TagNumber(10)
  $4.Struct ensureConditions() => $_ensure(5);

  @$pb.TagNumber(11)
  $4.Struct get actions => $_getN(6);
  @$pb.TagNumber(11)
  set actions($4.Struct v) { setField(11, v); }
  @$pb.TagNumber(11)
  $core.bool hasActions() => $_has(6);
  @$pb.TagNumber(11)
  void clearActions() => clearField(11);
  @$pb.TagNumber(11)
  $4.Struct ensureActions() => $_ensure(6);

  @$pb.TagNumber(12)
  $core.int get cooldownSeconds => $_getIZ(7);
  @$pb.TagNumber(12)
  set cooldownSeconds($core.int v) { $_setSignedInt32(7, v); }
  @$pb.TagNumber(12)
  $core.bool hasCooldownSeconds() => $_has(7);
  @$pb.TagNumber(12)
  void clearCooldownSeconds() => clearField(12);
}

class UpdatePolicyResponse extends $pb.GeneratedMessage {
  factory UpdatePolicyResponse({
    Policy? data,
  }) {
    final $result = create();
    if (data != null) {
      $result.data = data;
    }
    return $result;
  }
  UpdatePolicyResponse._() : super();
  factory UpdatePolicyResponse.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory UpdatePolicyResponse.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'UpdatePolicyResponse', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOM<Policy>(1, _omitFieldNames ? '' : 'data', subBuilder: Policy.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  UpdatePolicyResponse clone() => UpdatePolicyResponse()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  UpdatePolicyResponse copyWith(void Function(UpdatePolicyResponse) updates) => super.copyWith((message) => updates(message as UpdatePolicyResponse)) as UpdatePolicyResponse;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static UpdatePolicyResponse create() => UpdatePolicyResponse._();
  UpdatePolicyResponse createEmptyInstance() => create();
  static $pb.PbList<UpdatePolicyResponse> createRepeated() => $pb.PbList<UpdatePolicyResponse>();
  @$core.pragma('dart2js:noInline')
  static UpdatePolicyResponse getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<UpdatePolicyResponse>(create);
  static UpdatePolicyResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Policy get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(Policy v) { setField(1, v); }
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => clearField(1);
  @$pb.TagNumber(1)
  Policy ensureData() => $_ensure(0);
}

class ListPoliciesRequest extends $pb.GeneratedMessage {
  factory ListPoliciesRequest({
    $core.String? query,
    $core.int? pageSize,
    $core.String? pageToken,
  }) {
    final $result = create();
    if (query != null) {
      $result.query = query;
    }
    if (pageSize != null) {
      $result.pageSize = pageSize;
    }
    if (pageToken != null) {
      $result.pageToken = pageToken;
    }
    return $result;
  }
  ListPoliciesRequest._() : super();
  factory ListPoliciesRequest.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory ListPoliciesRequest.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'ListPoliciesRequest', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'query')
    ..a<$core.int>(2, _omitFieldNames ? '' : 'pageSize', $pb.PbFieldType.O3)
    ..aOS(3, _omitFieldNames ? '' : 'pageToken')
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  ListPoliciesRequest clone() => ListPoliciesRequest()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  ListPoliciesRequest copyWith(void Function(ListPoliciesRequest) updates) => super.copyWith((message) => updates(message as ListPoliciesRequest)) as ListPoliciesRequest;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ListPoliciesRequest create() => ListPoliciesRequest._();
  ListPoliciesRequest createEmptyInstance() => create();
  static $pb.PbList<ListPoliciesRequest> createRepeated() => $pb.PbList<ListPoliciesRequest>();
  @$core.pragma('dart2js:noInline')
  static ListPoliciesRequest getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ListPoliciesRequest>(create);
  static ListPoliciesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get query => $_getSZ(0);
  @$pb.TagNumber(1)
  set query($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasQuery() => $_has(0);
  @$pb.TagNumber(1)
  void clearQuery() => clearField(1);

  @$pb.TagNumber(2)
  $core.int get pageSize => $_getIZ(1);
  @$pb.TagNumber(2)
  set pageSize($core.int v) { $_setSignedInt32(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasPageSize() => $_has(1);
  @$pb.TagNumber(2)
  void clearPageSize() => clearField(2);

  @$pb.TagNumber(3)
  $core.String get pageToken => $_getSZ(2);
  @$pb.TagNumber(3)
  set pageToken($core.String v) { $_setString(2, v); }
  @$pb.TagNumber(3)
  $core.bool hasPageToken() => $_has(2);
  @$pb.TagNumber(3)
  void clearPageToken() => clearField(3);
}

class ListPoliciesResponse extends $pb.GeneratedMessage {
  factory ListPoliciesResponse({
    $core.Iterable<Policy>? data,
    $core.String? nextPageToken,
  }) {
    final $result = create();
    if (data != null) {
      $result.data.addAll(data);
    }
    if (nextPageToken != null) {
      $result.nextPageToken = nextPageToken;
    }
    return $result;
  }
  ListPoliciesResponse._() : super();
  factory ListPoliciesResponse.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory ListPoliciesResponse.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'ListPoliciesResponse', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..pc<Policy>(1, _omitFieldNames ? '' : 'data', $pb.PbFieldType.PM, subBuilder: Policy.create)
    ..aOS(2, _omitFieldNames ? '' : 'nextPageToken')
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  ListPoliciesResponse clone() => ListPoliciesResponse()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  ListPoliciesResponse copyWith(void Function(ListPoliciesResponse) updates) => super.copyWith((message) => updates(message as ListPoliciesResponse)) as ListPoliciesResponse;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ListPoliciesResponse create() => ListPoliciesResponse._();
  ListPoliciesResponse createEmptyInstance() => create();
  static $pb.PbList<ListPoliciesResponse> createRepeated() => $pb.PbList<ListPoliciesResponse>();
  @$core.pragma('dart2js:noInline')
  static ListPoliciesResponse getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ListPoliciesResponse>(create);
  static ListPoliciesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<Policy> get data => $_getList(0);

  @$pb.TagNumber(2)
  $core.String get nextPageToken => $_getSZ(1);
  @$pb.TagNumber(2)
  set nextPageToken($core.String v) { $_setString(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasNextPageToken() => $_has(1);
  @$pb.TagNumber(2)
  void clearNextPageToken() => clearField(2);
}

class DeletePolicyRequest extends $pb.GeneratedMessage {
  factory DeletePolicyRequest({
    $core.String? id,
  }) {
    final $result = create();
    if (id != null) {
      $result.id = id;
    }
    return $result;
  }
  DeletePolicyRequest._() : super();
  factory DeletePolicyRequest.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory DeletePolicyRequest.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'DeletePolicyRequest', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  DeletePolicyRequest clone() => DeletePolicyRequest()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  DeletePolicyRequest copyWith(void Function(DeletePolicyRequest) updates) => super.copyWith((message) => updates(message as DeletePolicyRequest)) as DeletePolicyRequest;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static DeletePolicyRequest create() => DeletePolicyRequest._();
  DeletePolicyRequest createEmptyInstance() => create();
  static $pb.PbList<DeletePolicyRequest> createRepeated() => $pb.PbList<DeletePolicyRequest>();
  @$core.pragma('dart2js:noInline')
  static DeletePolicyRequest getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DeletePolicyRequest>(create);
  static DeletePolicyRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => clearField(1);
}

class DeletePolicyResponse extends $pb.GeneratedMessage {
  factory DeletePolicyResponse() => create();
  DeletePolicyResponse._() : super();
  factory DeletePolicyResponse.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory DeletePolicyResponse.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'DeletePolicyResponse', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  DeletePolicyResponse clone() => DeletePolicyResponse()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  DeletePolicyResponse copyWith(void Function(DeletePolicyResponse) updates) => super.copyWith((message) => updates(message as DeletePolicyResponse)) as DeletePolicyResponse;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static DeletePolicyResponse create() => DeletePolicyResponse._();
  DeletePolicyResponse createEmptyInstance() => create();
  static $pb.PbList<DeletePolicyResponse> createRepeated() => $pb.PbList<DeletePolicyResponse>();
  @$core.pragma('dart2js:noInline')
  static DeletePolicyResponse getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DeletePolicyResponse>(create);
  static DeletePolicyResponse? _defaultInstance;
}

/// --- Reputation ---
class GetReputationRequest extends $pb.GeneratedMessage {
  factory GetReputationRequest({
    $core.String? domain,
    $core.String? ip,
    $core.String? isp,
  }) {
    final $result = create();
    if (domain != null) {
      $result.domain = domain;
    }
    if (ip != null) {
      $result.ip = ip;
    }
    if (isp != null) {
      $result.isp = isp;
    }
    return $result;
  }
  GetReputationRequest._() : super();
  factory GetReputationRequest.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory GetReputationRequest.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'GetReputationRequest', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'domain')
    ..aOS(2, _omitFieldNames ? '' : 'ip')
    ..aOS(3, _omitFieldNames ? '' : 'isp')
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  GetReputationRequest clone() => GetReputationRequest()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  GetReputationRequest copyWith(void Function(GetReputationRequest) updates) => super.copyWith((message) => updates(message as GetReputationRequest)) as GetReputationRequest;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetReputationRequest create() => GetReputationRequest._();
  GetReputationRequest createEmptyInstance() => create();
  static $pb.PbList<GetReputationRequest> createRepeated() => $pb.PbList<GetReputationRequest>();
  @$core.pragma('dart2js:noInline')
  static GetReputationRequest getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetReputationRequest>(create);
  static GetReputationRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get domain => $_getSZ(0);
  @$pb.TagNumber(1)
  set domain($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasDomain() => $_has(0);
  @$pb.TagNumber(1)
  void clearDomain() => clearField(1);

  @$pb.TagNumber(2)
  $core.String get ip => $_getSZ(1);
  @$pb.TagNumber(2)
  set ip($core.String v) { $_setString(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasIp() => $_has(1);
  @$pb.TagNumber(2)
  void clearIp() => clearField(2);

  @$pb.TagNumber(3)
  $core.String get isp => $_getSZ(2);
  @$pb.TagNumber(3)
  set isp($core.String v) { $_setString(2, v); }
  @$pb.TagNumber(3)
  $core.bool hasIsp() => $_has(2);
  @$pb.TagNumber(3)
  void clearIsp() => clearField(3);
}

class GetReputationResponse extends $pb.GeneratedMessage {
  factory GetReputationResponse({
    ReputationSnapshot? data,
  }) {
    final $result = create();
    if (data != null) {
      $result.data = data;
    }
    return $result;
  }
  GetReputationResponse._() : super();
  factory GetReputationResponse.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory GetReputationResponse.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'GetReputationResponse', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOM<ReputationSnapshot>(1, _omitFieldNames ? '' : 'data', subBuilder: ReputationSnapshot.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  GetReputationResponse clone() => GetReputationResponse()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  GetReputationResponse copyWith(void Function(GetReputationResponse) updates) => super.copyWith((message) => updates(message as GetReputationResponse)) as GetReputationResponse;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetReputationResponse create() => GetReputationResponse._();
  GetReputationResponse createEmptyInstance() => create();
  static $pb.PbList<GetReputationResponse> createRepeated() => $pb.PbList<GetReputationResponse>();
  @$core.pragma('dart2js:noInline')
  static GetReputationResponse getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetReputationResponse>(create);
  static GetReputationResponse? _defaultInstance;

  @$pb.TagNumber(1)
  ReputationSnapshot get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(ReputationSnapshot v) { setField(1, v); }
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => clearField(1);
  @$pb.TagNumber(1)
  ReputationSnapshot ensureData() => $_ensure(0);
}

class GetReputationHistoryRequest extends $pb.GeneratedMessage {
  factory GetReputationHistoryRequest({
    $core.String? domain,
    $core.String? ip,
    $core.String? isp,
    $2.Timestamp? start,
    $2.Timestamp? end,
  }) {
    final $result = create();
    if (domain != null) {
      $result.domain = domain;
    }
    if (ip != null) {
      $result.ip = ip;
    }
    if (isp != null) {
      $result.isp = isp;
    }
    if (start != null) {
      $result.start = start;
    }
    if (end != null) {
      $result.end = end;
    }
    return $result;
  }
  GetReputationHistoryRequest._() : super();
  factory GetReputationHistoryRequest.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory GetReputationHistoryRequest.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'GetReputationHistoryRequest', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'domain')
    ..aOS(2, _omitFieldNames ? '' : 'ip')
    ..aOS(3, _omitFieldNames ? '' : 'isp')
    ..aOM<$2.Timestamp>(10, _omitFieldNames ? '' : 'start', subBuilder: $2.Timestamp.create)
    ..aOM<$2.Timestamp>(11, _omitFieldNames ? '' : 'end', subBuilder: $2.Timestamp.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  GetReputationHistoryRequest clone() => GetReputationHistoryRequest()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  GetReputationHistoryRequest copyWith(void Function(GetReputationHistoryRequest) updates) => super.copyWith((message) => updates(message as GetReputationHistoryRequest)) as GetReputationHistoryRequest;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetReputationHistoryRequest create() => GetReputationHistoryRequest._();
  GetReputationHistoryRequest createEmptyInstance() => create();
  static $pb.PbList<GetReputationHistoryRequest> createRepeated() => $pb.PbList<GetReputationHistoryRequest>();
  @$core.pragma('dart2js:noInline')
  static GetReputationHistoryRequest getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetReputationHistoryRequest>(create);
  static GetReputationHistoryRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get domain => $_getSZ(0);
  @$pb.TagNumber(1)
  set domain($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasDomain() => $_has(0);
  @$pb.TagNumber(1)
  void clearDomain() => clearField(1);

  @$pb.TagNumber(2)
  $core.String get ip => $_getSZ(1);
  @$pb.TagNumber(2)
  set ip($core.String v) { $_setString(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasIp() => $_has(1);
  @$pb.TagNumber(2)
  void clearIp() => clearField(2);

  @$pb.TagNumber(3)
  $core.String get isp => $_getSZ(2);
  @$pb.TagNumber(3)
  set isp($core.String v) { $_setString(2, v); }
  @$pb.TagNumber(3)
  $core.bool hasIsp() => $_has(2);
  @$pb.TagNumber(3)
  void clearIsp() => clearField(3);

  @$pb.TagNumber(10)
  $2.Timestamp get start => $_getN(3);
  @$pb.TagNumber(10)
  set start($2.Timestamp v) { setField(10, v); }
  @$pb.TagNumber(10)
  $core.bool hasStart() => $_has(3);
  @$pb.TagNumber(10)
  void clearStart() => clearField(10);
  @$pb.TagNumber(10)
  $2.Timestamp ensureStart() => $_ensure(3);

  @$pb.TagNumber(11)
  $2.Timestamp get end => $_getN(4);
  @$pb.TagNumber(11)
  set end($2.Timestamp v) { setField(11, v); }
  @$pb.TagNumber(11)
  $core.bool hasEnd() => $_has(4);
  @$pb.TagNumber(11)
  void clearEnd() => clearField(11);
  @$pb.TagNumber(11)
  $2.Timestamp ensureEnd() => $_ensure(4);
}

class GetReputationHistoryResponse extends $pb.GeneratedMessage {
  factory GetReputationHistoryResponse({
    $core.Iterable<ReputationSnapshot>? data,
  }) {
    final $result = create();
    if (data != null) {
      $result.data.addAll(data);
    }
    return $result;
  }
  GetReputationHistoryResponse._() : super();
  factory GetReputationHistoryResponse.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory GetReputationHistoryResponse.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'GetReputationHistoryResponse', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..pc<ReputationSnapshot>(1, _omitFieldNames ? '' : 'data', $pb.PbFieldType.PM, subBuilder: ReputationSnapshot.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  GetReputationHistoryResponse clone() => GetReputationHistoryResponse()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  GetReputationHistoryResponse copyWith(void Function(GetReputationHistoryResponse) updates) => super.copyWith((message) => updates(message as GetReputationHistoryResponse)) as GetReputationHistoryResponse;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetReputationHistoryResponse create() => GetReputationHistoryResponse._();
  GetReputationHistoryResponse createEmptyInstance() => create();
  static $pb.PbList<GetReputationHistoryResponse> createRepeated() => $pb.PbList<GetReputationHistoryResponse>();
  @$core.pragma('dart2js:noInline')
  static GetReputationHistoryResponse getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetReputationHistoryResponse>(create);
  static GetReputationHistoryResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<ReputationSnapshot> get data => $_getList(0);
}

/// --- MTA Node ---
class RegisterNodeRequest extends $pb.GeneratedMessage {
  factory RegisterNodeRequest({
    $core.String? nodeType,
    $core.String? hostname,
    $core.int? agentPort,
    $4.Struct? extras,
  }) {
    final $result = create();
    if (nodeType != null) {
      $result.nodeType = nodeType;
    }
    if (hostname != null) {
      $result.hostname = hostname;
    }
    if (agentPort != null) {
      $result.agentPort = agentPort;
    }
    if (extras != null) {
      $result.extras = extras;
    }
    return $result;
  }
  RegisterNodeRequest._() : super();
  factory RegisterNodeRequest.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory RegisterNodeRequest.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'RegisterNodeRequest', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'nodeType')
    ..aOS(2, _omitFieldNames ? '' : 'hostname')
    ..a<$core.int>(3, _omitFieldNames ? '' : 'agentPort', $pb.PbFieldType.O3)
    ..aOM<$4.Struct>(100, _omitFieldNames ? '' : 'extras', subBuilder: $4.Struct.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  RegisterNodeRequest clone() => RegisterNodeRequest()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  RegisterNodeRequest copyWith(void Function(RegisterNodeRequest) updates) => super.copyWith((message) => updates(message as RegisterNodeRequest)) as RegisterNodeRequest;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RegisterNodeRequest create() => RegisterNodeRequest._();
  RegisterNodeRequest createEmptyInstance() => create();
  static $pb.PbList<RegisterNodeRequest> createRepeated() => $pb.PbList<RegisterNodeRequest>();
  @$core.pragma('dart2js:noInline')
  static RegisterNodeRequest getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RegisterNodeRequest>(create);
  static RegisterNodeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get nodeType => $_getSZ(0);
  @$pb.TagNumber(1)
  set nodeType($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasNodeType() => $_has(0);
  @$pb.TagNumber(1)
  void clearNodeType() => clearField(1);

  @$pb.TagNumber(2)
  $core.String get hostname => $_getSZ(1);
  @$pb.TagNumber(2)
  set hostname($core.String v) { $_setString(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasHostname() => $_has(1);
  @$pb.TagNumber(2)
  void clearHostname() => clearField(2);

  @$pb.TagNumber(3)
  $core.int get agentPort => $_getIZ(2);
  @$pb.TagNumber(3)
  set agentPort($core.int v) { $_setSignedInt32(2, v); }
  @$pb.TagNumber(3)
  $core.bool hasAgentPort() => $_has(2);
  @$pb.TagNumber(3)
  void clearAgentPort() => clearField(3);

  @$pb.TagNumber(100)
  $4.Struct get extras => $_getN(3);
  @$pb.TagNumber(100)
  set extras($4.Struct v) { setField(100, v); }
  @$pb.TagNumber(100)
  $core.bool hasExtras() => $_has(3);
  @$pb.TagNumber(100)
  void clearExtras() => clearField(100);
  @$pb.TagNumber(100)
  $4.Struct ensureExtras() => $_ensure(3);
}

class RegisterNodeResponse extends $pb.GeneratedMessage {
  factory RegisterNodeResponse({
    MTANode? data,
  }) {
    final $result = create();
    if (data != null) {
      $result.data = data;
    }
    return $result;
  }
  RegisterNodeResponse._() : super();
  factory RegisterNodeResponse.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory RegisterNodeResponse.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'RegisterNodeResponse', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOM<MTANode>(1, _omitFieldNames ? '' : 'data', subBuilder: MTANode.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  RegisterNodeResponse clone() => RegisterNodeResponse()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  RegisterNodeResponse copyWith(void Function(RegisterNodeResponse) updates) => super.copyWith((message) => updates(message as RegisterNodeResponse)) as RegisterNodeResponse;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RegisterNodeResponse create() => RegisterNodeResponse._();
  RegisterNodeResponse createEmptyInstance() => create();
  static $pb.PbList<RegisterNodeResponse> createRepeated() => $pb.PbList<RegisterNodeResponse>();
  @$core.pragma('dart2js:noInline')
  static RegisterNodeResponse getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RegisterNodeResponse>(create);
  static RegisterNodeResponse? _defaultInstance;

  @$pb.TagNumber(1)
  MTANode get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(MTANode v) { setField(1, v); }
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => clearField(1);
  @$pb.TagNumber(1)
  MTANode ensureData() => $_ensure(0);
}

class ListNodesRequest extends $pb.GeneratedMessage {
  factory ListNodesRequest({
    $core.String? query,
    $core.int? pageSize,
    $core.String? pageToken,
  }) {
    final $result = create();
    if (query != null) {
      $result.query = query;
    }
    if (pageSize != null) {
      $result.pageSize = pageSize;
    }
    if (pageToken != null) {
      $result.pageToken = pageToken;
    }
    return $result;
  }
  ListNodesRequest._() : super();
  factory ListNodesRequest.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory ListNodesRequest.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'ListNodesRequest', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'query')
    ..a<$core.int>(2, _omitFieldNames ? '' : 'pageSize', $pb.PbFieldType.O3)
    ..aOS(3, _omitFieldNames ? '' : 'pageToken')
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  ListNodesRequest clone() => ListNodesRequest()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  ListNodesRequest copyWith(void Function(ListNodesRequest) updates) => super.copyWith((message) => updates(message as ListNodesRequest)) as ListNodesRequest;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ListNodesRequest create() => ListNodesRequest._();
  ListNodesRequest createEmptyInstance() => create();
  static $pb.PbList<ListNodesRequest> createRepeated() => $pb.PbList<ListNodesRequest>();
  @$core.pragma('dart2js:noInline')
  static ListNodesRequest getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ListNodesRequest>(create);
  static ListNodesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get query => $_getSZ(0);
  @$pb.TagNumber(1)
  set query($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasQuery() => $_has(0);
  @$pb.TagNumber(1)
  void clearQuery() => clearField(1);

  @$pb.TagNumber(2)
  $core.int get pageSize => $_getIZ(1);
  @$pb.TagNumber(2)
  set pageSize($core.int v) { $_setSignedInt32(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasPageSize() => $_has(1);
  @$pb.TagNumber(2)
  void clearPageSize() => clearField(2);

  @$pb.TagNumber(3)
  $core.String get pageToken => $_getSZ(2);
  @$pb.TagNumber(3)
  set pageToken($core.String v) { $_setString(2, v); }
  @$pb.TagNumber(3)
  $core.bool hasPageToken() => $_has(2);
  @$pb.TagNumber(3)
  void clearPageToken() => clearField(3);
}

class ListNodesResponse extends $pb.GeneratedMessage {
  factory ListNodesResponse({
    $core.Iterable<MTANode>? data,
    $core.String? nextPageToken,
  }) {
    final $result = create();
    if (data != null) {
      $result.data.addAll(data);
    }
    if (nextPageToken != null) {
      $result.nextPageToken = nextPageToken;
    }
    return $result;
  }
  ListNodesResponse._() : super();
  factory ListNodesResponse.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory ListNodesResponse.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'ListNodesResponse', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..pc<MTANode>(1, _omitFieldNames ? '' : 'data', $pb.PbFieldType.PM, subBuilder: MTANode.create)
    ..aOS(2, _omitFieldNames ? '' : 'nextPageToken')
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  ListNodesResponse clone() => ListNodesResponse()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  ListNodesResponse copyWith(void Function(ListNodesResponse) updates) => super.copyWith((message) => updates(message as ListNodesResponse)) as ListNodesResponse;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ListNodesResponse create() => ListNodesResponse._();
  ListNodesResponse createEmptyInstance() => create();
  static $pb.PbList<ListNodesResponse> createRepeated() => $pb.PbList<ListNodesResponse>();
  @$core.pragma('dart2js:noInline')
  static ListNodesResponse getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ListNodesResponse>(create);
  static ListNodesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<MTANode> get data => $_getList(0);

  @$pb.TagNumber(2)
  $core.String get nextPageToken => $_getSZ(1);
  @$pb.TagNumber(2)
  set nextPageToken($core.String v) { $_setString(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasNextPageToken() => $_has(1);
  @$pb.TagNumber(2)
  void clearNextPageToken() => clearField(2);
}

class NodeHeartbeatRequest extends $pb.GeneratedMessage {
  factory NodeHeartbeatRequest({
    $core.String? nodeId,
    $4.Struct? stats,
  }) {
    final $result = create();
    if (nodeId != null) {
      $result.nodeId = nodeId;
    }
    if (stats != null) {
      $result.stats = stats;
    }
    return $result;
  }
  NodeHeartbeatRequest._() : super();
  factory NodeHeartbeatRequest.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory NodeHeartbeatRequest.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'NodeHeartbeatRequest', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'nodeId')
    ..aOM<$4.Struct>(2, _omitFieldNames ? '' : 'stats', subBuilder: $4.Struct.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  NodeHeartbeatRequest clone() => NodeHeartbeatRequest()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  NodeHeartbeatRequest copyWith(void Function(NodeHeartbeatRequest) updates) => super.copyWith((message) => updates(message as NodeHeartbeatRequest)) as NodeHeartbeatRequest;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static NodeHeartbeatRequest create() => NodeHeartbeatRequest._();
  NodeHeartbeatRequest createEmptyInstance() => create();
  static $pb.PbList<NodeHeartbeatRequest> createRepeated() => $pb.PbList<NodeHeartbeatRequest>();
  @$core.pragma('dart2js:noInline')
  static NodeHeartbeatRequest getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<NodeHeartbeatRequest>(create);
  static NodeHeartbeatRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get nodeId => $_getSZ(0);
  @$pb.TagNumber(1)
  set nodeId($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasNodeId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNodeId() => clearField(1);

  @$pb.TagNumber(2)
  $4.Struct get stats => $_getN(1);
  @$pb.TagNumber(2)
  set stats($4.Struct v) { setField(2, v); }
  @$pb.TagNumber(2)
  $core.bool hasStats() => $_has(1);
  @$pb.TagNumber(2)
  void clearStats() => clearField(2);
  @$pb.TagNumber(2)
  $4.Struct ensureStats() => $_ensure(1);
}

class NodeHeartbeatResponse extends $pb.GeneratedMessage {
  factory NodeHeartbeatResponse({
    $2.Timestamp? serverTime,
    $core.Iterable<$4.Struct>? pendingCommands,
  }) {
    final $result = create();
    if (serverTime != null) {
      $result.serverTime = serverTime;
    }
    if (pendingCommands != null) {
      $result.pendingCommands.addAll(pendingCommands);
    }
    return $result;
  }
  NodeHeartbeatResponse._() : super();
  factory NodeHeartbeatResponse.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory NodeHeartbeatResponse.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'NodeHeartbeatResponse', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOM<$2.Timestamp>(1, _omitFieldNames ? '' : 'serverTime', subBuilder: $2.Timestamp.create)
    ..pc<$4.Struct>(2, _omitFieldNames ? '' : 'pendingCommands', $pb.PbFieldType.PM, subBuilder: $4.Struct.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  NodeHeartbeatResponse clone() => NodeHeartbeatResponse()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  NodeHeartbeatResponse copyWith(void Function(NodeHeartbeatResponse) updates) => super.copyWith((message) => updates(message as NodeHeartbeatResponse)) as NodeHeartbeatResponse;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static NodeHeartbeatResponse create() => NodeHeartbeatResponse._();
  NodeHeartbeatResponse createEmptyInstance() => create();
  static $pb.PbList<NodeHeartbeatResponse> createRepeated() => $pb.PbList<NodeHeartbeatResponse>();
  @$core.pragma('dart2js:noInline')
  static NodeHeartbeatResponse getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<NodeHeartbeatResponse>(create);
  static NodeHeartbeatResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $2.Timestamp get serverTime => $_getN(0);
  @$pb.TagNumber(1)
  set serverTime($2.Timestamp v) { setField(1, v); }
  @$pb.TagNumber(1)
  $core.bool hasServerTime() => $_has(0);
  @$pb.TagNumber(1)
  void clearServerTime() => clearField(1);
  @$pb.TagNumber(1)
  $2.Timestamp ensureServerTime() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.List<$4.Struct> get pendingCommands => $_getList(1);
}

/// --- Operations ---
class PauseDomainRequest extends $pb.GeneratedMessage {
  factory PauseDomainRequest({
    $core.String? domainId,
    $core.String? reason,
  }) {
    final $result = create();
    if (domainId != null) {
      $result.domainId = domainId;
    }
    if (reason != null) {
      $result.reason = reason;
    }
    return $result;
  }
  PauseDomainRequest._() : super();
  factory PauseDomainRequest.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory PauseDomainRequest.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'PauseDomainRequest', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'domainId')
    ..aOS(2, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  PauseDomainRequest clone() => PauseDomainRequest()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  PauseDomainRequest copyWith(void Function(PauseDomainRequest) updates) => super.copyWith((message) => updates(message as PauseDomainRequest)) as PauseDomainRequest;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static PauseDomainRequest create() => PauseDomainRequest._();
  PauseDomainRequest createEmptyInstance() => create();
  static $pb.PbList<PauseDomainRequest> createRepeated() => $pb.PbList<PauseDomainRequest>();
  @$core.pragma('dart2js:noInline')
  static PauseDomainRequest getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PauseDomainRequest>(create);
  static PauseDomainRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get domainId => $_getSZ(0);
  @$pb.TagNumber(1)
  set domainId($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasDomainId() => $_has(0);
  @$pb.TagNumber(1)
  void clearDomainId() => clearField(1);

  @$pb.TagNumber(2)
  $core.String get reason => $_getSZ(1);
  @$pb.TagNumber(2)
  set reason($core.String v) { $_setString(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasReason() => $_has(1);
  @$pb.TagNumber(2)
  void clearReason() => clearField(2);
}

class PauseDomainResponse extends $pb.GeneratedMessage {
  factory PauseDomainResponse({
    SendingDomain? data,
  }) {
    final $result = create();
    if (data != null) {
      $result.data = data;
    }
    return $result;
  }
  PauseDomainResponse._() : super();
  factory PauseDomainResponse.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory PauseDomainResponse.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'PauseDomainResponse', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOM<SendingDomain>(1, _omitFieldNames ? '' : 'data', subBuilder: SendingDomain.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  PauseDomainResponse clone() => PauseDomainResponse()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  PauseDomainResponse copyWith(void Function(PauseDomainResponse) updates) => super.copyWith((message) => updates(message as PauseDomainResponse)) as PauseDomainResponse;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static PauseDomainResponse create() => PauseDomainResponse._();
  PauseDomainResponse createEmptyInstance() => create();
  static $pb.PbList<PauseDomainResponse> createRepeated() => $pb.PbList<PauseDomainResponse>();
  @$core.pragma('dart2js:noInline')
  static PauseDomainResponse getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PauseDomainResponse>(create);
  static PauseDomainResponse? _defaultInstance;

  @$pb.TagNumber(1)
  SendingDomain get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(SendingDomain v) { setField(1, v); }
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => clearField(1);
  @$pb.TagNumber(1)
  SendingDomain ensureData() => $_ensure(0);
}

class ResumeDomainRequest extends $pb.GeneratedMessage {
  factory ResumeDomainRequest({
    $core.String? domainId,
  }) {
    final $result = create();
    if (domainId != null) {
      $result.domainId = domainId;
    }
    return $result;
  }
  ResumeDomainRequest._() : super();
  factory ResumeDomainRequest.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory ResumeDomainRequest.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'ResumeDomainRequest', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'domainId')
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  ResumeDomainRequest clone() => ResumeDomainRequest()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  ResumeDomainRequest copyWith(void Function(ResumeDomainRequest) updates) => super.copyWith((message) => updates(message as ResumeDomainRequest)) as ResumeDomainRequest;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ResumeDomainRequest create() => ResumeDomainRequest._();
  ResumeDomainRequest createEmptyInstance() => create();
  static $pb.PbList<ResumeDomainRequest> createRepeated() => $pb.PbList<ResumeDomainRequest>();
  @$core.pragma('dart2js:noInline')
  static ResumeDomainRequest getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ResumeDomainRequest>(create);
  static ResumeDomainRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get domainId => $_getSZ(0);
  @$pb.TagNumber(1)
  set domainId($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasDomainId() => $_has(0);
  @$pb.TagNumber(1)
  void clearDomainId() => clearField(1);
}

class ResumeDomainResponse extends $pb.GeneratedMessage {
  factory ResumeDomainResponse({
    SendingDomain? data,
  }) {
    final $result = create();
    if (data != null) {
      $result.data = data;
    }
    return $result;
  }
  ResumeDomainResponse._() : super();
  factory ResumeDomainResponse.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory ResumeDomainResponse.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'ResumeDomainResponse', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOM<SendingDomain>(1, _omitFieldNames ? '' : 'data', subBuilder: SendingDomain.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  ResumeDomainResponse clone() => ResumeDomainResponse()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  ResumeDomainResponse copyWith(void Function(ResumeDomainResponse) updates) => super.copyWith((message) => updates(message as ResumeDomainResponse)) as ResumeDomainResponse;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ResumeDomainResponse create() => ResumeDomainResponse._();
  ResumeDomainResponse createEmptyInstance() => create();
  static $pb.PbList<ResumeDomainResponse> createRepeated() => $pb.PbList<ResumeDomainResponse>();
  @$core.pragma('dart2js:noInline')
  static ResumeDomainResponse getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ResumeDomainResponse>(create);
  static ResumeDomainResponse? _defaultInstance;

  @$pb.TagNumber(1)
  SendingDomain get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(SendingDomain v) { setField(1, v); }
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => clearField(1);
  @$pb.TagNumber(1)
  SendingDomain ensureData() => $_ensure(0);
}

class PausePoolRequest extends $pb.GeneratedMessage {
  factory PausePoolRequest({
    $core.String? poolId,
    $core.String? reason,
  }) {
    final $result = create();
    if (poolId != null) {
      $result.poolId = poolId;
    }
    if (reason != null) {
      $result.reason = reason;
    }
    return $result;
  }
  PausePoolRequest._() : super();
  factory PausePoolRequest.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory PausePoolRequest.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'PausePoolRequest', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'poolId')
    ..aOS(2, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  PausePoolRequest clone() => PausePoolRequest()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  PausePoolRequest copyWith(void Function(PausePoolRequest) updates) => super.copyWith((message) => updates(message as PausePoolRequest)) as PausePoolRequest;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static PausePoolRequest create() => PausePoolRequest._();
  PausePoolRequest createEmptyInstance() => create();
  static $pb.PbList<PausePoolRequest> createRepeated() => $pb.PbList<PausePoolRequest>();
  @$core.pragma('dart2js:noInline')
  static PausePoolRequest getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PausePoolRequest>(create);
  static PausePoolRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get poolId => $_getSZ(0);
  @$pb.TagNumber(1)
  set poolId($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasPoolId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPoolId() => clearField(1);

  @$pb.TagNumber(2)
  $core.String get reason => $_getSZ(1);
  @$pb.TagNumber(2)
  set reason($core.String v) { $_setString(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasReason() => $_has(1);
  @$pb.TagNumber(2)
  void clearReason() => clearField(2);
}

class PausePoolResponse extends $pb.GeneratedMessage {
  factory PausePoolResponse({
    IPPool? data,
  }) {
    final $result = create();
    if (data != null) {
      $result.data = data;
    }
    return $result;
  }
  PausePoolResponse._() : super();
  factory PausePoolResponse.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory PausePoolResponse.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'PausePoolResponse', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOM<IPPool>(1, _omitFieldNames ? '' : 'data', subBuilder: IPPool.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  PausePoolResponse clone() => PausePoolResponse()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  PausePoolResponse copyWith(void Function(PausePoolResponse) updates) => super.copyWith((message) => updates(message as PausePoolResponse)) as PausePoolResponse;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static PausePoolResponse create() => PausePoolResponse._();
  PausePoolResponse createEmptyInstance() => create();
  static $pb.PbList<PausePoolResponse> createRepeated() => $pb.PbList<PausePoolResponse>();
  @$core.pragma('dart2js:noInline')
  static PausePoolResponse getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PausePoolResponse>(create);
  static PausePoolResponse? _defaultInstance;

  @$pb.TagNumber(1)
  IPPool get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(IPPool v) { setField(1, v); }
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => clearField(1);
  @$pb.TagNumber(1)
  IPPool ensureData() => $_ensure(0);
}

class ResumePoolRequest extends $pb.GeneratedMessage {
  factory ResumePoolRequest({
    $core.String? poolId,
  }) {
    final $result = create();
    if (poolId != null) {
      $result.poolId = poolId;
    }
    return $result;
  }
  ResumePoolRequest._() : super();
  factory ResumePoolRequest.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory ResumePoolRequest.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'ResumePoolRequest', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'poolId')
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  ResumePoolRequest clone() => ResumePoolRequest()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  ResumePoolRequest copyWith(void Function(ResumePoolRequest) updates) => super.copyWith((message) => updates(message as ResumePoolRequest)) as ResumePoolRequest;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ResumePoolRequest create() => ResumePoolRequest._();
  ResumePoolRequest createEmptyInstance() => create();
  static $pb.PbList<ResumePoolRequest> createRepeated() => $pb.PbList<ResumePoolRequest>();
  @$core.pragma('dart2js:noInline')
  static ResumePoolRequest getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ResumePoolRequest>(create);
  static ResumePoolRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get poolId => $_getSZ(0);
  @$pb.TagNumber(1)
  set poolId($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasPoolId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPoolId() => clearField(1);
}

class ResumePoolResponse extends $pb.GeneratedMessage {
  factory ResumePoolResponse({
    IPPool? data,
  }) {
    final $result = create();
    if (data != null) {
      $result.data = data;
    }
    return $result;
  }
  ResumePoolResponse._() : super();
  factory ResumePoolResponse.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory ResumePoolResponse.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'ResumePoolResponse', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOM<IPPool>(1, _omitFieldNames ? '' : 'data', subBuilder: IPPool.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  ResumePoolResponse clone() => ResumePoolResponse()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  ResumePoolResponse copyWith(void Function(ResumePoolResponse) updates) => super.copyWith((message) => updates(message as ResumePoolResponse)) as ResumePoolResponse;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ResumePoolResponse create() => ResumePoolResponse._();
  ResumePoolResponse createEmptyInstance() => create();
  static $pb.PbList<ResumePoolResponse> createRepeated() => $pb.PbList<ResumePoolResponse>();
  @$core.pragma('dart2js:noInline')
  static ResumePoolResponse getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ResumePoolResponse>(create);
  static ResumePoolResponse? _defaultInstance;

  @$pb.TagNumber(1)
  IPPool get data => $_getN(0);
  @$pb.TagNumber(1)
  set data(IPPool v) { setField(1, v); }
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => clearField(1);
  @$pb.TagNumber(1)
  IPPool ensureData() => $_ensure(0);
}

/// --- Suppression ---
class CheckSuppressionRequest extends $pb.GeneratedMessage {
  factory CheckSuppressionRequest({
    $core.String? email,
  }) {
    final $result = create();
    if (email != null) {
      $result.email = email;
    }
    return $result;
  }
  CheckSuppressionRequest._() : super();
  factory CheckSuppressionRequest.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory CheckSuppressionRequest.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'CheckSuppressionRequest', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'email')
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  CheckSuppressionRequest clone() => CheckSuppressionRequest()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  CheckSuppressionRequest copyWith(void Function(CheckSuppressionRequest) updates) => super.copyWith((message) => updates(message as CheckSuppressionRequest)) as CheckSuppressionRequest;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CheckSuppressionRequest create() => CheckSuppressionRequest._();
  CheckSuppressionRequest createEmptyInstance() => create();
  static $pb.PbList<CheckSuppressionRequest> createRepeated() => $pb.PbList<CheckSuppressionRequest>();
  @$core.pragma('dart2js:noInline')
  static CheckSuppressionRequest getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CheckSuppressionRequest>(create);
  static CheckSuppressionRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get email => $_getSZ(0);
  @$pb.TagNumber(1)
  set email($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasEmail() => $_has(0);
  @$pb.TagNumber(1)
  void clearEmail() => clearField(1);
}

class CheckSuppressionResponse extends $pb.GeneratedMessage {
  factory CheckSuppressionResponse({
    $core.bool? suppressed,
    $core.String? reason,
  }) {
    final $result = create();
    if (suppressed != null) {
      $result.suppressed = suppressed;
    }
    if (reason != null) {
      $result.reason = reason;
    }
    return $result;
  }
  CheckSuppressionResponse._() : super();
  factory CheckSuppressionResponse.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory CheckSuppressionResponse.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'CheckSuppressionResponse', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOB(1, _omitFieldNames ? '' : 'suppressed')
    ..aOS(2, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  CheckSuppressionResponse clone() => CheckSuppressionResponse()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  CheckSuppressionResponse copyWith(void Function(CheckSuppressionResponse) updates) => super.copyWith((message) => updates(message as CheckSuppressionResponse)) as CheckSuppressionResponse;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CheckSuppressionResponse create() => CheckSuppressionResponse._();
  CheckSuppressionResponse createEmptyInstance() => create();
  static $pb.PbList<CheckSuppressionResponse> createRepeated() => $pb.PbList<CheckSuppressionResponse>();
  @$core.pragma('dart2js:noInline')
  static CheckSuppressionResponse getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CheckSuppressionResponse>(create);
  static CheckSuppressionResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get suppressed => $_getBF(0);
  @$pb.TagNumber(1)
  set suppressed($core.bool v) { $_setBool(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasSuppressed() => $_has(0);
  @$pb.TagNumber(1)
  void clearSuppressed() => clearField(1);

  @$pb.TagNumber(2)
  $core.String get reason => $_getSZ(1);
  @$pb.TagNumber(2)
  set reason($core.String v) { $_setString(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasReason() => $_has(1);
  @$pb.TagNumber(2)
  void clearReason() => clearField(2);
}

/// --- Health ---
class GetDomainHealthRequest extends $pb.GeneratedMessage {
  factory GetDomainHealthRequest({
    $core.String? domainId,
  }) {
    final $result = create();
    if (domainId != null) {
      $result.domainId = domainId;
    }
    return $result;
  }
  GetDomainHealthRequest._() : super();
  factory GetDomainHealthRequest.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory GetDomainHealthRequest.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'GetDomainHealthRequest', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'domainId')
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  GetDomainHealthRequest clone() => GetDomainHealthRequest()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  GetDomainHealthRequest copyWith(void Function(GetDomainHealthRequest) updates) => super.copyWith((message) => updates(message as GetDomainHealthRequest)) as GetDomainHealthRequest;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetDomainHealthRequest create() => GetDomainHealthRequest._();
  GetDomainHealthRequest createEmptyInstance() => create();
  static $pb.PbList<GetDomainHealthRequest> createRepeated() => $pb.PbList<GetDomainHealthRequest>();
  @$core.pragma('dart2js:noInline')
  static GetDomainHealthRequest getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetDomainHealthRequest>(create);
  static GetDomainHealthRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get domainId => $_getSZ(0);
  @$pb.TagNumber(1)
  set domainId($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasDomainId() => $_has(0);
  @$pb.TagNumber(1)
  void clearDomainId() => clearField(1);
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
    final $result = create();
    if (domain != null) {
      $result.domain = domain;
    }
    if (reputation != null) {
      $result.reputation = reputation;
    }
    if (dkimKeys != null) {
      $result.dkimKeys.addAll(dkimKeys);
    }
    if (spfValid != null) {
      $result.spfValid = spfValid;
    }
    if (dmarcValid != null) {
      $result.dmarcValid = dmarcValid;
    }
    if (warnings != null) {
      $result.warnings.addAll(warnings);
    }
    return $result;
  }
  GetDomainHealthResponse._() : super();
  factory GetDomainHealthResponse.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory GetDomainHealthResponse.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'GetDomainHealthResponse', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOM<SendingDomain>(1, _omitFieldNames ? '' : 'domain', subBuilder: SendingDomain.create)
    ..aOM<ReputationSnapshot>(2, _omitFieldNames ? '' : 'reputation', subBuilder: ReputationSnapshot.create)
    ..pc<DKIMKey>(3, _omitFieldNames ? '' : 'dkimKeys', $pb.PbFieldType.PM, subBuilder: DKIMKey.create)
    ..aOB(4, _omitFieldNames ? '' : 'spfValid')
    ..aOB(5, _omitFieldNames ? '' : 'dmarcValid')
    ..pPS(6, _omitFieldNames ? '' : 'warnings')
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  GetDomainHealthResponse clone() => GetDomainHealthResponse()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  GetDomainHealthResponse copyWith(void Function(GetDomainHealthResponse) updates) => super.copyWith((message) => updates(message as GetDomainHealthResponse)) as GetDomainHealthResponse;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetDomainHealthResponse create() => GetDomainHealthResponse._();
  GetDomainHealthResponse createEmptyInstance() => create();
  static $pb.PbList<GetDomainHealthResponse> createRepeated() => $pb.PbList<GetDomainHealthResponse>();
  @$core.pragma('dart2js:noInline')
  static GetDomainHealthResponse getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetDomainHealthResponse>(create);
  static GetDomainHealthResponse? _defaultInstance;

  @$pb.TagNumber(1)
  SendingDomain get domain => $_getN(0);
  @$pb.TagNumber(1)
  set domain(SendingDomain v) { setField(1, v); }
  @$pb.TagNumber(1)
  $core.bool hasDomain() => $_has(0);
  @$pb.TagNumber(1)
  void clearDomain() => clearField(1);
  @$pb.TagNumber(1)
  SendingDomain ensureDomain() => $_ensure(0);

  @$pb.TagNumber(2)
  ReputationSnapshot get reputation => $_getN(1);
  @$pb.TagNumber(2)
  set reputation(ReputationSnapshot v) { setField(2, v); }
  @$pb.TagNumber(2)
  $core.bool hasReputation() => $_has(1);
  @$pb.TagNumber(2)
  void clearReputation() => clearField(2);
  @$pb.TagNumber(2)
  ReputationSnapshot ensureReputation() => $_ensure(1);

  @$pb.TagNumber(3)
  $core.List<DKIMKey> get dkimKeys => $_getList(2);

  @$pb.TagNumber(4)
  $core.bool get spfValid => $_getBF(3);
  @$pb.TagNumber(4)
  set spfValid($core.bool v) { $_setBool(3, v); }
  @$pb.TagNumber(4)
  $core.bool hasSpfValid() => $_has(3);
  @$pb.TagNumber(4)
  void clearSpfValid() => clearField(4);

  @$pb.TagNumber(5)
  $core.bool get dmarcValid => $_getBF(4);
  @$pb.TagNumber(5)
  set dmarcValid($core.bool v) { $_setBool(4, v); }
  @$pb.TagNumber(5)
  $core.bool hasDmarcValid() => $_has(4);
  @$pb.TagNumber(5)
  void clearDmarcValid() => clearField(5);

  @$pb.TagNumber(6)
  $core.List<$core.String> get warnings => $_getList(5);
}

class GetSystemHealthRequest extends $pb.GeneratedMessage {
  factory GetSystemHealthRequest() => create();
  GetSystemHealthRequest._() : super();
  factory GetSystemHealthRequest.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory GetSystemHealthRequest.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'GetSystemHealthRequest', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  GetSystemHealthRequest clone() => GetSystemHealthRequest()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  GetSystemHealthRequest copyWith(void Function(GetSystemHealthRequest) updates) => super.copyWith((message) => updates(message as GetSystemHealthRequest)) as GetSystemHealthRequest;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetSystemHealthRequest create() => GetSystemHealthRequest._();
  GetSystemHealthRequest createEmptyInstance() => create();
  static $pb.PbList<GetSystemHealthRequest> createRepeated() => $pb.PbList<GetSystemHealthRequest>();
  @$core.pragma('dart2js:noInline')
  static GetSystemHealthRequest getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetSystemHealthRequest>(create);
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
    final $result = create();
    if (totalDomains != null) {
      $result.totalDomains = totalDomains;
    }
    if (activeDomains != null) {
      $result.activeDomains = activeDomains;
    }
    if (suspendedDomains != null) {
      $result.suspendedDomains = suspendedDomains;
    }
    if (totalMtaNodes != null) {
      $result.totalMtaNodes = totalMtaNodes;
    }
    if (healthyMtaNodes != null) {
      $result.healthyMtaNodes = healthyMtaNodes;
    }
    if (totalIpAddresses != null) {
      $result.totalIpAddresses = totalIpAddresses;
    }
    if (warmingIpAddresses != null) {
      $result.warmingIpAddresses = warmingIpAddresses;
    }
    if (activePolicies != null) {
      $result.activePolicies = activePolicies;
    }
    if (alerts != null) {
      $result.alerts.addAll(alerts);
    }
    return $result;
  }
  GetSystemHealthResponse._() : super();
  factory GetSystemHealthResponse.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory GetSystemHealthResponse.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'GetSystemHealthResponse', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..a<$core.int>(1, _omitFieldNames ? '' : 'totalDomains', $pb.PbFieldType.O3)
    ..a<$core.int>(2, _omitFieldNames ? '' : 'activeDomains', $pb.PbFieldType.O3)
    ..a<$core.int>(3, _omitFieldNames ? '' : 'suspendedDomains', $pb.PbFieldType.O3)
    ..a<$core.int>(4, _omitFieldNames ? '' : 'totalMtaNodes', $pb.PbFieldType.O3)
    ..a<$core.int>(5, _omitFieldNames ? '' : 'healthyMtaNodes', $pb.PbFieldType.O3)
    ..a<$core.int>(6, _omitFieldNames ? '' : 'totalIpAddresses', $pb.PbFieldType.O3)
    ..a<$core.int>(7, _omitFieldNames ? '' : 'warmingIpAddresses', $pb.PbFieldType.O3)
    ..a<$core.int>(8, _omitFieldNames ? '' : 'activePolicies', $pb.PbFieldType.O3)
    ..pPS(9, _omitFieldNames ? '' : 'alerts')
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  GetSystemHealthResponse clone() => GetSystemHealthResponse()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  GetSystemHealthResponse copyWith(void Function(GetSystemHealthResponse) updates) => super.copyWith((message) => updates(message as GetSystemHealthResponse)) as GetSystemHealthResponse;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetSystemHealthResponse create() => GetSystemHealthResponse._();
  GetSystemHealthResponse createEmptyInstance() => create();
  static $pb.PbList<GetSystemHealthResponse> createRepeated() => $pb.PbList<GetSystemHealthResponse>();
  @$core.pragma('dart2js:noInline')
  static GetSystemHealthResponse getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetSystemHealthResponse>(create);
  static GetSystemHealthResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get totalDomains => $_getIZ(0);
  @$pb.TagNumber(1)
  set totalDomains($core.int v) { $_setSignedInt32(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasTotalDomains() => $_has(0);
  @$pb.TagNumber(1)
  void clearTotalDomains() => clearField(1);

  @$pb.TagNumber(2)
  $core.int get activeDomains => $_getIZ(1);
  @$pb.TagNumber(2)
  set activeDomains($core.int v) { $_setSignedInt32(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasActiveDomains() => $_has(1);
  @$pb.TagNumber(2)
  void clearActiveDomains() => clearField(2);

  @$pb.TagNumber(3)
  $core.int get suspendedDomains => $_getIZ(2);
  @$pb.TagNumber(3)
  set suspendedDomains($core.int v) { $_setSignedInt32(2, v); }
  @$pb.TagNumber(3)
  $core.bool hasSuspendedDomains() => $_has(2);
  @$pb.TagNumber(3)
  void clearSuspendedDomains() => clearField(3);

  @$pb.TagNumber(4)
  $core.int get totalMtaNodes => $_getIZ(3);
  @$pb.TagNumber(4)
  set totalMtaNodes($core.int v) { $_setSignedInt32(3, v); }
  @$pb.TagNumber(4)
  $core.bool hasTotalMtaNodes() => $_has(3);
  @$pb.TagNumber(4)
  void clearTotalMtaNodes() => clearField(4);

  @$pb.TagNumber(5)
  $core.int get healthyMtaNodes => $_getIZ(4);
  @$pb.TagNumber(5)
  set healthyMtaNodes($core.int v) { $_setSignedInt32(4, v); }
  @$pb.TagNumber(5)
  $core.bool hasHealthyMtaNodes() => $_has(4);
  @$pb.TagNumber(5)
  void clearHealthyMtaNodes() => clearField(5);

  @$pb.TagNumber(6)
  $core.int get totalIpAddresses => $_getIZ(5);
  @$pb.TagNumber(6)
  set totalIpAddresses($core.int v) { $_setSignedInt32(5, v); }
  @$pb.TagNumber(6)
  $core.bool hasTotalIpAddresses() => $_has(5);
  @$pb.TagNumber(6)
  void clearTotalIpAddresses() => clearField(6);

  @$pb.TagNumber(7)
  $core.int get warmingIpAddresses => $_getIZ(6);
  @$pb.TagNumber(7)
  set warmingIpAddresses($core.int v) { $_setSignedInt32(6, v); }
  @$pb.TagNumber(7)
  $core.bool hasWarmingIpAddresses() => $_has(6);
  @$pb.TagNumber(7)
  void clearWarmingIpAddresses() => clearField(7);

  @$pb.TagNumber(8)
  $core.int get activePolicies => $_getIZ(7);
  @$pb.TagNumber(8)
  set activePolicies($core.int v) { $_setSignedInt32(7, v); }
  @$pb.TagNumber(8)
  $core.bool hasActivePolicies() => $_has(7);
  @$pb.TagNumber(8)
  void clearActivePolicies() => clearField(8);

  @$pb.TagNumber(9)
  $core.List<$core.String> get alerts => $_getList(8);
}

class PolicyCheckRequest extends $pb.GeneratedMessage {
  factory PolicyCheckRequest({
    $core.String? sender,
    $core.String? recipient,
    $core.String? clientAddress,
    $core.String? saslUsername,
    $core.String? queueId,
  }) {
    final $result = create();
    if (sender != null) {
      $result.sender = sender;
    }
    if (recipient != null) {
      $result.recipient = recipient;
    }
    if (clientAddress != null) {
      $result.clientAddress = clientAddress;
    }
    if (saslUsername != null) {
      $result.saslUsername = saslUsername;
    }
    if (queueId != null) {
      $result.queueId = queueId;
    }
    return $result;
  }
  PolicyCheckRequest._() : super();
  factory PolicyCheckRequest.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory PolicyCheckRequest.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'PolicyCheckRequest', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'sender')
    ..aOS(2, _omitFieldNames ? '' : 'recipient')
    ..aOS(3, _omitFieldNames ? '' : 'clientAddress')
    ..aOS(4, _omitFieldNames ? '' : 'saslUsername')
    ..aOS(5, _omitFieldNames ? '' : 'queueId')
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  PolicyCheckRequest clone() => PolicyCheckRequest()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  PolicyCheckRequest copyWith(void Function(PolicyCheckRequest) updates) => super.copyWith((message) => updates(message as PolicyCheckRequest)) as PolicyCheckRequest;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static PolicyCheckRequest create() => PolicyCheckRequest._();
  PolicyCheckRequest createEmptyInstance() => create();
  static $pb.PbList<PolicyCheckRequest> createRepeated() => $pb.PbList<PolicyCheckRequest>();
  @$core.pragma('dart2js:noInline')
  static PolicyCheckRequest getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PolicyCheckRequest>(create);
  static PolicyCheckRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get sender => $_getSZ(0);
  @$pb.TagNumber(1)
  set sender($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasSender() => $_has(0);
  @$pb.TagNumber(1)
  void clearSender() => clearField(1);

  @$pb.TagNumber(2)
  $core.String get recipient => $_getSZ(1);
  @$pb.TagNumber(2)
  set recipient($core.String v) { $_setString(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasRecipient() => $_has(1);
  @$pb.TagNumber(2)
  void clearRecipient() => clearField(2);

  @$pb.TagNumber(3)
  $core.String get clientAddress => $_getSZ(2);
  @$pb.TagNumber(3)
  set clientAddress($core.String v) { $_setString(2, v); }
  @$pb.TagNumber(3)
  $core.bool hasClientAddress() => $_has(2);
  @$pb.TagNumber(3)
  void clearClientAddress() => clearField(3);

  @$pb.TagNumber(4)
  $core.String get saslUsername => $_getSZ(3);
  @$pb.TagNumber(4)
  set saslUsername($core.String v) { $_setString(3, v); }
  @$pb.TagNumber(4)
  $core.bool hasSaslUsername() => $_has(3);
  @$pb.TagNumber(4)
  void clearSaslUsername() => clearField(4);

  @$pb.TagNumber(5)
  $core.String get queueId => $_getSZ(4);
  @$pb.TagNumber(5)
  set queueId($core.String v) { $_setString(4, v); }
  @$pb.TagNumber(5)
  $core.bool hasQueueId() => $_has(4);
  @$pb.TagNumber(5)
  void clearQueueId() => clearField(5);
}

class PolicyCheckResponse extends $pb.GeneratedMessage {
  factory PolicyCheckResponse({
    $core.String? action,
    $core.String? reason,
  }) {
    final $result = create();
    if (action != null) {
      $result.action = action;
    }
    if (reason != null) {
      $result.reason = reason;
    }
    return $result;
  }
  PolicyCheckResponse._() : super();
  factory PolicyCheckResponse.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory PolicyCheckResponse.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'PolicyCheckResponse', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'action')
    ..aOS(2, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  PolicyCheckResponse clone() => PolicyCheckResponse()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  PolicyCheckResponse copyWith(void Function(PolicyCheckResponse) updates) => super.copyWith((message) => updates(message as PolicyCheckResponse)) as PolicyCheckResponse;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static PolicyCheckResponse create() => PolicyCheckResponse._();
  PolicyCheckResponse createEmptyInstance() => create();
  static $pb.PbList<PolicyCheckResponse> createRepeated() => $pb.PbList<PolicyCheckResponse>();
  @$core.pragma('dart2js:noInline')
  static PolicyCheckResponse getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PolicyCheckResponse>(create);
  static PolicyCheckResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get action => $_getSZ(0);
  @$pb.TagNumber(1)
  set action($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasAction() => $_has(0);
  @$pb.TagNumber(1)
  void clearAction() => clearField(1);

  @$pb.TagNumber(2)
  $core.String get reason => $_getSZ(1);
  @$pb.TagNumber(2)
  set reason($core.String v) { $_setString(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasReason() => $_has(1);
  @$pb.TagNumber(2)
  void clearReason() => clearField(2);
}

class ReportDeliveryRequest extends $pb.GeneratedMessage {
  factory ReportDeliveryRequest({
    $core.Iterable<DeliveryEvent>? events,
  }) {
    final $result = create();
    if (events != null) {
      $result.events.addAll(events);
    }
    return $result;
  }
  ReportDeliveryRequest._() : super();
  factory ReportDeliveryRequest.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory ReportDeliveryRequest.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'ReportDeliveryRequest', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..pc<DeliveryEvent>(1, _omitFieldNames ? '' : 'events', $pb.PbFieldType.PM, subBuilder: DeliveryEvent.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  ReportDeliveryRequest clone() => ReportDeliveryRequest()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  ReportDeliveryRequest copyWith(void Function(ReportDeliveryRequest) updates) => super.copyWith((message) => updates(message as ReportDeliveryRequest)) as ReportDeliveryRequest;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ReportDeliveryRequest create() => ReportDeliveryRequest._();
  ReportDeliveryRequest createEmptyInstance() => create();
  static $pb.PbList<ReportDeliveryRequest> createRepeated() => $pb.PbList<ReportDeliveryRequest>();
  @$core.pragma('dart2js:noInline')
  static ReportDeliveryRequest getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ReportDeliveryRequest>(create);
  static ReportDeliveryRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<DeliveryEvent> get events => $_getList(0);
}

class ReportDeliveryResponse extends $pb.GeneratedMessage {
  factory ReportDeliveryResponse({
    $core.int? accepted,
  }) {
    final $result = create();
    if (accepted != null) {
      $result.accepted = accepted;
    }
    return $result;
  }
  ReportDeliveryResponse._() : super();
  factory ReportDeliveryResponse.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory ReportDeliveryResponse.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'ReportDeliveryResponse', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..a<$core.int>(1, _omitFieldNames ? '' : 'accepted', $pb.PbFieldType.O3)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  ReportDeliveryResponse clone() => ReportDeliveryResponse()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  ReportDeliveryResponse copyWith(void Function(ReportDeliveryResponse) updates) => super.copyWith((message) => updates(message as ReportDeliveryResponse)) as ReportDeliveryResponse;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ReportDeliveryResponse create() => ReportDeliveryResponse._();
  ReportDeliveryResponse createEmptyInstance() => create();
  static $pb.PbList<ReportDeliveryResponse> createRepeated() => $pb.PbList<ReportDeliveryResponse>();
  @$core.pragma('dart2js:noInline')
  static ReportDeliveryResponse getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ReportDeliveryResponse>(create);
  static ReportDeliveryResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get accepted => $_getIZ(0);
  @$pb.TagNumber(1)
  set accepted($core.int v) { $_setSignedInt32(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasAccepted() => $_has(0);
  @$pb.TagNumber(1)
  void clearAccepted() => clearField(1);
}

class GetRoutingRequest extends $pb.GeneratedMessage {
  factory GetRoutingRequest({
    $core.String? senderDomain,
    $core.String? recipientDomain,
  }) {
    final $result = create();
    if (senderDomain != null) {
      $result.senderDomain = senderDomain;
    }
    if (recipientDomain != null) {
      $result.recipientDomain = recipientDomain;
    }
    return $result;
  }
  GetRoutingRequest._() : super();
  factory GetRoutingRequest.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory GetRoutingRequest.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'GetRoutingRequest', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'senderDomain')
    ..aOS(2, _omitFieldNames ? '' : 'recipientDomain')
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  GetRoutingRequest clone() => GetRoutingRequest()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  GetRoutingRequest copyWith(void Function(GetRoutingRequest) updates) => super.copyWith((message) => updates(message as GetRoutingRequest)) as GetRoutingRequest;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetRoutingRequest create() => GetRoutingRequest._();
  GetRoutingRequest createEmptyInstance() => create();
  static $pb.PbList<GetRoutingRequest> createRepeated() => $pb.PbList<GetRoutingRequest>();
  @$core.pragma('dart2js:noInline')
  static GetRoutingRequest getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetRoutingRequest>(create);
  static GetRoutingRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get senderDomain => $_getSZ(0);
  @$pb.TagNumber(1)
  set senderDomain($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasSenderDomain() => $_has(0);
  @$pb.TagNumber(1)
  void clearSenderDomain() => clearField(1);

  @$pb.TagNumber(2)
  $core.String get recipientDomain => $_getSZ(1);
  @$pb.TagNumber(2)
  set recipientDomain($core.String v) { $_setString(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasRecipientDomain() => $_has(1);
  @$pb.TagNumber(2)
  void clearRecipientDomain() => clearField(2);
}

class GetRoutingResponse extends $pb.GeneratedMessage {
  factory GetRoutingResponse({
    $core.String? transport,
    $core.String? poolId,
  }) {
    final $result = create();
    if (transport != null) {
      $result.transport = transport;
    }
    if (poolId != null) {
      $result.poolId = poolId;
    }
    return $result;
  }
  GetRoutingResponse._() : super();
  factory GetRoutingResponse.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory GetRoutingResponse.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'GetRoutingResponse', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'transport')
    ..aOS(2, _omitFieldNames ? '' : 'poolId')
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  GetRoutingResponse clone() => GetRoutingResponse()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  GetRoutingResponse copyWith(void Function(GetRoutingResponse) updates) => super.copyWith((message) => updates(message as GetRoutingResponse)) as GetRoutingResponse;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetRoutingResponse create() => GetRoutingResponse._();
  GetRoutingResponse createEmptyInstance() => create();
  static $pb.PbList<GetRoutingResponse> createRepeated() => $pb.PbList<GetRoutingResponse>();
  @$core.pragma('dart2js:noInline')
  static GetRoutingResponse getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetRoutingResponse>(create);
  static GetRoutingResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get transport => $_getSZ(0);
  @$pb.TagNumber(1)
  set transport($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasTransport() => $_has(0);
  @$pb.TagNumber(1)
  void clearTransport() => clearField(1);

  @$pb.TagNumber(2)
  $core.String get poolId => $_getSZ(1);
  @$pb.TagNumber(2)
  set poolId($core.String v) { $_setString(1, v); }
  @$pb.TagNumber(2)
  $core.bool hasPoolId() => $_has(1);
  @$pb.TagNumber(2)
  void clearPoolId() => clearField(2);
}

class AgentCommand extends $pb.GeneratedMessage {
  factory AgentCommand({
    $core.String? type,
    $4.Struct? params,
  }) {
    final $result = create();
    if (type != null) {
      $result.type = type;
    }
    if (params != null) {
      $result.params = params;
    }
    return $result;
  }
  AgentCommand._() : super();
  factory AgentCommand.fromBuffer($core.List<$core.int> i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory AgentCommand.fromJson($core.String i, [$pb.ExtensionRegistry r = $pb.ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'AgentCommand', package: const $pb.PackageName(_omitMessageNames ? '' : 'deliverability.v1'), createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'type')
    ..aOM<$4.Struct>(2, _omitFieldNames ? '' : 'params', subBuilder: $4.Struct.create)
    ..hasRequiredFields = false
  ;

  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.deepCopy] instead. '
  'Will be removed in next major version')
  AgentCommand clone() => AgentCommand()..mergeFromMessage(this);
  @$core.Deprecated(
  'Using this can add significant overhead to your binary. '
  'Use [GeneratedMessageGenericExtensions.rebuild] instead. '
  'Will be removed in next major version')
  AgentCommand copyWith(void Function(AgentCommand) updates) => super.copyWith((message) => updates(message as AgentCommand)) as AgentCommand;

  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static AgentCommand create() => AgentCommand._();
  AgentCommand createEmptyInstance() => create();
  static $pb.PbList<AgentCommand> createRepeated() => $pb.PbList<AgentCommand>();
  @$core.pragma('dart2js:noInline')
  static AgentCommand getDefault() => _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<AgentCommand>(create);
  static AgentCommand? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get type => $_getSZ(0);
  @$pb.TagNumber(1)
  set type($core.String v) { $_setString(0, v); }
  @$pb.TagNumber(1)
  $core.bool hasType() => $_has(0);
  @$pb.TagNumber(1)
  void clearType() => clearField(1);

  @$pb.TagNumber(2)
  $4.Struct get params => $_getN(1);
  @$pb.TagNumber(2)
  set params($4.Struct v) { setField(2, v); }
  @$pb.TagNumber(2)
  $core.bool hasParams() => $_has(1);
  @$pb.TagNumber(2)
  void clearParams() => clearField(2);
  @$pb.TagNumber(2)
  $4.Struct ensureParams() => $_ensure(1);
}

class DeliverabilityServiceApi {
  $pb.RpcClient _client;
  DeliverabilityServiceApi(this._client);

  $async.Future<CreateDomainResponse> createDomain($pb.ClientContext? ctx, CreateDomainRequest request) =>
    _client.invoke<CreateDomainResponse>(ctx, 'DeliverabilityService', 'CreateDomain', request, CreateDomainResponse())
  ;
  $async.Future<GetDomainResponse> getDomain($pb.ClientContext? ctx, GetDomainRequest request) =>
    _client.invoke<GetDomainResponse>(ctx, 'DeliverabilityService', 'GetDomain', request, GetDomainResponse())
  ;
  $async.Future<ListDomainsResponse> listDomains($pb.ClientContext? ctx, ListDomainsRequest request) =>
    _client.invoke<ListDomainsResponse>(ctx, 'DeliverabilityService', 'ListDomains', request, ListDomainsResponse())
  ;
  $async.Future<VerifyDomainResponse> verifyDomain($pb.ClientContext? ctx, VerifyDomainRequest request) =>
    _client.invoke<VerifyDomainResponse>(ctx, 'DeliverabilityService', 'VerifyDomain', request, VerifyDomainResponse())
  ;
  $async.Future<DeleteDomainResponse> deleteDomain($pb.ClientContext? ctx, DeleteDomainRequest request) =>
    _client.invoke<DeleteDomainResponse>(ctx, 'DeliverabilityService', 'DeleteDomain', request, DeleteDomainResponse())
  ;
  $async.Future<RotateDKIMResponse> rotateDKIM($pb.ClientContext? ctx, RotateDKIMRequest request) =>
    _client.invoke<RotateDKIMResponse>(ctx, 'DeliverabilityService', 'RotateDKIM', request, RotateDKIMResponse())
  ;
  $async.Future<ListDKIMKeysResponse> listDKIMKeys($pb.ClientContext? ctx, ListDKIMKeysRequest request) =>
    _client.invoke<ListDKIMKeysResponse>(ctx, 'DeliverabilityService', 'ListDKIMKeys', request, ListDKIMKeysResponse())
  ;
  $async.Future<CreateIPPoolResponse> createIPPool($pb.ClientContext? ctx, CreateIPPoolRequest request) =>
    _client.invoke<CreateIPPoolResponse>(ctx, 'DeliverabilityService', 'CreateIPPool', request, CreateIPPoolResponse())
  ;
  $async.Future<GetIPPoolResponse> getIPPool($pb.ClientContext? ctx, GetIPPoolRequest request) =>
    _client.invoke<GetIPPoolResponse>(ctx, 'DeliverabilityService', 'GetIPPool', request, GetIPPoolResponse())
  ;
  $async.Future<ListIPPoolsResponse> listIPPools($pb.ClientContext? ctx, ListIPPoolsRequest request) =>
    _client.invoke<ListIPPoolsResponse>(ctx, 'DeliverabilityService', 'ListIPPools', request, ListIPPoolsResponse())
  ;
  $async.Future<AddIPToPoolResponse> addIPToPool($pb.ClientContext? ctx, AddIPToPoolRequest request) =>
    _client.invoke<AddIPToPoolResponse>(ctx, 'DeliverabilityService', 'AddIPToPool', request, AddIPToPoolResponse())
  ;
  $async.Future<RemoveIPFromPoolResponse> removeIPFromPool($pb.ClientContext? ctx, RemoveIPFromPoolRequest request) =>
    _client.invoke<RemoveIPFromPoolResponse>(ctx, 'DeliverabilityService', 'RemoveIPFromPool', request, RemoveIPFromPoolResponse())
  ;
  $async.Future<CreateWarmupPlanResponse> createWarmupPlan($pb.ClientContext? ctx, CreateWarmupPlanRequest request) =>
    _client.invoke<CreateWarmupPlanResponse>(ctx, 'DeliverabilityService', 'CreateWarmupPlan', request, CreateWarmupPlanResponse())
  ;
  $async.Future<GetWarmupPlanResponse> getWarmupPlan($pb.ClientContext? ctx, GetWarmupPlanRequest request) =>
    _client.invoke<GetWarmupPlanResponse>(ctx, 'DeliverabilityService', 'GetWarmupPlan', request, GetWarmupPlanResponse())
  ;
  $async.Future<PauseWarmupResponse> pauseWarmup($pb.ClientContext? ctx, PauseWarmupRequest request) =>
    _client.invoke<PauseWarmupResponse>(ctx, 'DeliverabilityService', 'PauseWarmup', request, PauseWarmupResponse())
  ;
  $async.Future<ResumeWarmupResponse> resumeWarmup($pb.ClientContext? ctx, ResumeWarmupRequest request) =>
    _client.invoke<ResumeWarmupResponse>(ctx, 'DeliverabilityService', 'ResumeWarmup', request, ResumeWarmupResponse())
  ;
  $async.Future<CreatePolicyResponse> createPolicy($pb.ClientContext? ctx, CreatePolicyRequest request) =>
    _client.invoke<CreatePolicyResponse>(ctx, 'DeliverabilityService', 'CreatePolicy', request, CreatePolicyResponse())
  ;
  $async.Future<UpdatePolicyResponse> updatePolicy($pb.ClientContext? ctx, UpdatePolicyRequest request) =>
    _client.invoke<UpdatePolicyResponse>(ctx, 'DeliverabilityService', 'UpdatePolicy', request, UpdatePolicyResponse())
  ;
  $async.Future<ListPoliciesResponse> listPolicies($pb.ClientContext? ctx, ListPoliciesRequest request) =>
    _client.invoke<ListPoliciesResponse>(ctx, 'DeliverabilityService', 'ListPolicies', request, ListPoliciesResponse())
  ;
  $async.Future<DeletePolicyResponse> deletePolicy($pb.ClientContext? ctx, DeletePolicyRequest request) =>
    _client.invoke<DeletePolicyResponse>(ctx, 'DeliverabilityService', 'DeletePolicy', request, DeletePolicyResponse())
  ;
  $async.Future<GetReputationResponse> getReputation($pb.ClientContext? ctx, GetReputationRequest request) =>
    _client.invoke<GetReputationResponse>(ctx, 'DeliverabilityService', 'GetReputation', request, GetReputationResponse())
  ;
  $async.Future<GetReputationHistoryResponse> getReputationHistory($pb.ClientContext? ctx, GetReputationHistoryRequest request) =>
    _client.invoke<GetReputationHistoryResponse>(ctx, 'DeliverabilityService', 'GetReputationHistory', request, GetReputationHistoryResponse())
  ;
  $async.Future<RegisterNodeResponse> registerNode($pb.ClientContext? ctx, RegisterNodeRequest request) =>
    _client.invoke<RegisterNodeResponse>(ctx, 'DeliverabilityService', 'RegisterNode', request, RegisterNodeResponse())
  ;
  $async.Future<ListNodesResponse> listNodes($pb.ClientContext? ctx, ListNodesRequest request) =>
    _client.invoke<ListNodesResponse>(ctx, 'DeliverabilityService', 'ListNodes', request, ListNodesResponse())
  ;
  $async.Future<NodeHeartbeatResponse> nodeHeartbeat($pb.ClientContext? ctx, NodeHeartbeatRequest request) =>
    _client.invoke<NodeHeartbeatResponse>(ctx, 'DeliverabilityService', 'NodeHeartbeat', request, NodeHeartbeatResponse())
  ;
  $async.Future<PauseDomainResponse> pauseDomain($pb.ClientContext? ctx, PauseDomainRequest request) =>
    _client.invoke<PauseDomainResponse>(ctx, 'DeliverabilityService', 'PauseDomain', request, PauseDomainResponse())
  ;
  $async.Future<ResumeDomainResponse> resumeDomain($pb.ClientContext? ctx, ResumeDomainRequest request) =>
    _client.invoke<ResumeDomainResponse>(ctx, 'DeliverabilityService', 'ResumeDomain', request, ResumeDomainResponse())
  ;
  $async.Future<PausePoolResponse> pausePool($pb.ClientContext? ctx, PausePoolRequest request) =>
    _client.invoke<PausePoolResponse>(ctx, 'DeliverabilityService', 'PausePool', request, PausePoolResponse())
  ;
  $async.Future<ResumePoolResponse> resumePool($pb.ClientContext? ctx, ResumePoolRequest request) =>
    _client.invoke<ResumePoolResponse>(ctx, 'DeliverabilityService', 'ResumePool', request, ResumePoolResponse())
  ;
  $async.Future<CheckSuppressionResponse> checkSuppression($pb.ClientContext? ctx, CheckSuppressionRequest request) =>
    _client.invoke<CheckSuppressionResponse>(ctx, 'DeliverabilityService', 'CheckSuppression', request, CheckSuppressionResponse())
  ;
  $async.Future<GetDomainHealthResponse> getDomainHealth($pb.ClientContext? ctx, GetDomainHealthRequest request) =>
    _client.invoke<GetDomainHealthResponse>(ctx, 'DeliverabilityService', 'GetDomainHealth', request, GetDomainHealthResponse())
  ;
  $async.Future<GetSystemHealthResponse> getSystemHealth($pb.ClientContext? ctx, GetSystemHealthRequest request) =>
    _client.invoke<GetSystemHealthResponse>(ctx, 'DeliverabilityService', 'GetSystemHealth', request, GetSystemHealthResponse())
  ;
}

class AgentServiceApi {
  $pb.RpcClient _client;
  AgentServiceApi(this._client);

  $async.Future<PolicyCheckResponse> policyCheck($pb.ClientContext? ctx, PolicyCheckRequest request) =>
    _client.invoke<PolicyCheckResponse>(ctx, 'AgentService', 'PolicyCheck', request, PolicyCheckResponse())
  ;
  $async.Future<ReportDeliveryResponse> reportDelivery($pb.ClientContext? ctx, ReportDeliveryRequest request) =>
    _client.invoke<ReportDeliveryResponse>(ctx, 'AgentService', 'ReportDelivery', request, ReportDeliveryResponse())
  ;
  $async.Future<GetRoutingResponse> getRouting($pb.ClientContext? ctx, GetRoutingRequest request) =>
    _client.invoke<GetRoutingResponse>(ctx, 'AgentService', 'GetRouting', request, GetRoutingResponse())
  ;
  $async.Future<NodeHeartbeatResponse> heartbeat($pb.ClientContext? ctx, NodeHeartbeatRequest request) =>
    _client.invoke<NodeHeartbeatResponse>(ctx, 'AgentService', 'Heartbeat', request, NodeHeartbeatResponse())
  ;
}


const _omitFieldNames = $core.bool.fromEnvironment('protobuf.omit_field_names');
const _omitMessageNames = $core.bool.fromEnvironment('protobuf.omit_message_names');
