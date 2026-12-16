// This is a generated file - do not edit.
//
// Generated from deliverability.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

class DomainState extends $pb.ProtobufEnum {
  static const DomainState DOMAIN_STATE_UNSPECIFIED =
      DomainState._(0, _omitEnumNames ? '' : 'DOMAIN_STATE_UNSPECIFIED');
  static const DomainState DOMAIN_STATE_CREATED =
      DomainState._(1, _omitEnumNames ? '' : 'DOMAIN_STATE_CREATED');
  static const DomainState DOMAIN_STATE_PENDING_VERIFICATION = DomainState._(
      2, _omitEnumNames ? '' : 'DOMAIN_STATE_PENDING_VERIFICATION');
  static const DomainState DOMAIN_STATE_ACTIVE =
      DomainState._(3, _omitEnumNames ? '' : 'DOMAIN_STATE_ACTIVE');
  static const DomainState DOMAIN_STATE_SUSPENDED =
      DomainState._(4, _omitEnumNames ? '' : 'DOMAIN_STATE_SUSPENDED');
  static const DomainState DOMAIN_STATE_VERIFICATION_FAILED = DomainState._(
      5, _omitEnumNames ? '' : 'DOMAIN_STATE_VERIFICATION_FAILED');

  static const $core.List<DomainState> values = <DomainState>[
    DOMAIN_STATE_UNSPECIFIED,
    DOMAIN_STATE_CREATED,
    DOMAIN_STATE_PENDING_VERIFICATION,
    DOMAIN_STATE_ACTIVE,
    DOMAIN_STATE_SUSPENDED,
    DOMAIN_STATE_VERIFICATION_FAILED,
  ];

  static final $core.List<DomainState?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 5);
  static DomainState? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const DomainState._(super.value, super.name);
}

class DKIMKeyState extends $pb.ProtobufEnum {
  static const DKIMKeyState DKIM_KEY_STATE_UNSPECIFIED =
      DKIMKeyState._(0, _omitEnumNames ? '' : 'DKIM_KEY_STATE_UNSPECIFIED');
  static const DKIMKeyState DKIM_KEY_STATE_GENERATED =
      DKIMKeyState._(1, _omitEnumNames ? '' : 'DKIM_KEY_STATE_GENERATED');
  static const DKIMKeyState DKIM_KEY_STATE_PROPAGATING =
      DKIMKeyState._(2, _omitEnumNames ? '' : 'DKIM_KEY_STATE_PROPAGATING');
  static const DKIMKeyState DKIM_KEY_STATE_ACTIVE =
      DKIMKeyState._(3, _omitEnumNames ? '' : 'DKIM_KEY_STATE_ACTIVE');
  static const DKIMKeyState DKIM_KEY_STATE_RETIRING =
      DKIMKeyState._(4, _omitEnumNames ? '' : 'DKIM_KEY_STATE_RETIRING');
  static const DKIMKeyState DKIM_KEY_STATE_RETIRED =
      DKIMKeyState._(5, _omitEnumNames ? '' : 'DKIM_KEY_STATE_RETIRED');
  static const DKIMKeyState DKIM_KEY_STATE_REVOKED =
      DKIMKeyState._(6, _omitEnumNames ? '' : 'DKIM_KEY_STATE_REVOKED');

  static const $core.List<DKIMKeyState> values = <DKIMKeyState>[
    DKIM_KEY_STATE_UNSPECIFIED,
    DKIM_KEY_STATE_GENERATED,
    DKIM_KEY_STATE_PROPAGATING,
    DKIM_KEY_STATE_ACTIVE,
    DKIM_KEY_STATE_RETIRING,
    DKIM_KEY_STATE_RETIRED,
    DKIM_KEY_STATE_REVOKED,
  ];

  static final $core.List<DKIMKeyState?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 6);
  static DKIMKeyState? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const DKIMKeyState._(super.value, super.name);
}

class WarmupState extends $pb.ProtobufEnum {
  static const WarmupState WARMUP_STATE_UNSPECIFIED =
      WarmupState._(0, _omitEnumNames ? '' : 'WARMUP_STATE_UNSPECIFIED');
  static const WarmupState WARMUP_STATE_NEW =
      WarmupState._(1, _omitEnumNames ? '' : 'WARMUP_STATE_NEW');
  static const WarmupState WARMUP_STATE_WARMING =
      WarmupState._(2, _omitEnumNames ? '' : 'WARMUP_STATE_WARMING');
  static const WarmupState WARMUP_STATE_PAUSED =
      WarmupState._(3, _omitEnumNames ? '' : 'WARMUP_STATE_PAUSED');
  static const WarmupState WARMUP_STATE_WARM =
      WarmupState._(4, _omitEnumNames ? '' : 'WARMUP_STATE_WARM');
  static const WarmupState WARMUP_STATE_COOLING =
      WarmupState._(5, _omitEnumNames ? '' : 'WARMUP_STATE_COOLING');

  static const $core.List<WarmupState> values = <WarmupState>[
    WARMUP_STATE_UNSPECIFIED,
    WARMUP_STATE_NEW,
    WARMUP_STATE_WARMING,
    WARMUP_STATE_PAUSED,
    WARMUP_STATE_WARM,
    WARMUP_STATE_COOLING,
  ];

  static final $core.List<WarmupState?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 5);
  static WarmupState? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const WarmupState._(super.value, super.name);
}

class ReputationBand extends $pb.ProtobufEnum {
  static const ReputationBand REPUTATION_BAND_UNSPECIFIED =
      ReputationBand._(0, _omitEnumNames ? '' : 'REPUTATION_BAND_UNSPECIFIED');
  static const ReputationBand REPUTATION_BAND_CRITICAL =
      ReputationBand._(1, _omitEnumNames ? '' : 'REPUTATION_BAND_CRITICAL');
  static const ReputationBand REPUTATION_BAND_BAD =
      ReputationBand._(2, _omitEnumNames ? '' : 'REPUTATION_BAND_BAD');
  static const ReputationBand REPUTATION_BAND_FAIR =
      ReputationBand._(3, _omitEnumNames ? '' : 'REPUTATION_BAND_FAIR');
  static const ReputationBand REPUTATION_BAND_GOOD =
      ReputationBand._(4, _omitEnumNames ? '' : 'REPUTATION_BAND_GOOD');
  static const ReputationBand REPUTATION_BAND_EXCELLENT =
      ReputationBand._(5, _omitEnumNames ? '' : 'REPUTATION_BAND_EXCELLENT');

  static const $core.List<ReputationBand> values = <ReputationBand>[
    REPUTATION_BAND_UNSPECIFIED,
    REPUTATION_BAND_CRITICAL,
    REPUTATION_BAND_BAD,
    REPUTATION_BAND_FAIR,
    REPUTATION_BAND_GOOD,
    REPUTATION_BAND_EXCELLENT,
  ];

  static final $core.List<ReputationBand?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 5);
  static ReputationBand? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const ReputationBand._(super.value, super.name);
}

const $core.bool _omitEnumNames =
    $core.bool.fromEnvironment('protobuf.omit_enum_names');
