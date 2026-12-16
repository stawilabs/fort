// This is a generated file - do not edit.
//
// Generated from deliverability.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports
// ignore_for_file: unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

import 'package:protobuf/well_known_types/google/protobuf/struct.pbjson.dart'
    as $1;
import 'package:protobuf/well_known_types/google/protobuf/timestamp.pbjson.dart'
    as $0;

@$core.Deprecated('Use domainStateDescriptor instead')
const DomainState$json = {
  '1': 'DomainState',
  '2': [
    {'1': 'DOMAIN_STATE_UNSPECIFIED', '2': 0},
    {'1': 'DOMAIN_STATE_CREATED', '2': 1},
    {'1': 'DOMAIN_STATE_PENDING_VERIFICATION', '2': 2},
    {'1': 'DOMAIN_STATE_ACTIVE', '2': 3},
    {'1': 'DOMAIN_STATE_SUSPENDED', '2': 4},
    {'1': 'DOMAIN_STATE_VERIFICATION_FAILED', '2': 5},
  ],
};

/// Descriptor for `DomainState`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List domainStateDescriptor = $convert.base64Decode(
    'CgtEb21haW5TdGF0ZRIcChhET01BSU5fU1RBVEVfVU5TUEVDSUZJRUQQABIYChRET01BSU5fU1'
    'RBVEVfQ1JFQVRFRBABEiUKIURPTUFJTl9TVEFURV9QRU5ESU5HX1ZFUklGSUNBVElPThACEhcK'
    'E0RPTUFJTl9TVEFURV9BQ1RJVkUQAxIaChZET01BSU5fU1RBVEVfU1VTUEVOREVEEAQSJAogRE'
    '9NQUlOX1NUQVRFX1ZFUklGSUNBVElPTl9GQUlMRUQQBQ==');

@$core.Deprecated('Use dKIMKeyStateDescriptor instead')
const DKIMKeyState$json = {
  '1': 'DKIMKeyState',
  '2': [
    {'1': 'DKIM_KEY_STATE_UNSPECIFIED', '2': 0},
    {'1': 'DKIM_KEY_STATE_GENERATED', '2': 1},
    {'1': 'DKIM_KEY_STATE_PROPAGATING', '2': 2},
    {'1': 'DKIM_KEY_STATE_ACTIVE', '2': 3},
    {'1': 'DKIM_KEY_STATE_RETIRING', '2': 4},
    {'1': 'DKIM_KEY_STATE_RETIRED', '2': 5},
    {'1': 'DKIM_KEY_STATE_REVOKED', '2': 6},
  ],
};

/// Descriptor for `DKIMKeyState`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List dKIMKeyStateDescriptor = $convert.base64Decode(
    'CgxES0lNS2V5U3RhdGUSHgoaREtJTV9LRVlfU1RBVEVfVU5TUEVDSUZJRUQQABIcChhES0lNX0'
    'tFWV9TVEFURV9HRU5FUkFURUQQARIeChpES0lNX0tFWV9TVEFURV9QUk9QQUdBVElORxACEhkK'
    'FURLSU1fS0VZX1NUQVRFX0FDVElWRRADEhsKF0RLSU1fS0VZX1NUQVRFX1JFVElSSU5HEAQSGg'
    'oWREtJTV9LRVlfU1RBVEVfUkVUSVJFRBAFEhoKFkRLSU1fS0VZX1NUQVRFX1JFVk9LRUQQBg==');

@$core.Deprecated('Use warmupStateDescriptor instead')
const WarmupState$json = {
  '1': 'WarmupState',
  '2': [
    {'1': 'WARMUP_STATE_UNSPECIFIED', '2': 0},
    {'1': 'WARMUP_STATE_NEW', '2': 1},
    {'1': 'WARMUP_STATE_WARMING', '2': 2},
    {'1': 'WARMUP_STATE_PAUSED', '2': 3},
    {'1': 'WARMUP_STATE_WARM', '2': 4},
    {'1': 'WARMUP_STATE_COOLING', '2': 5},
  ],
};

/// Descriptor for `WarmupState`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List warmupStateDescriptor = $convert.base64Decode(
    'CgtXYXJtdXBTdGF0ZRIcChhXQVJNVVBfU1RBVEVfVU5TUEVDSUZJRUQQABIUChBXQVJNVVBfU1'
    'RBVEVfTkVXEAESGAoUV0FSTVVQX1NUQVRFX1dBUk1JTkcQAhIXChNXQVJNVVBfU1RBVEVfUEFV'
    'U0VEEAMSFQoRV0FSTVVQX1NUQVRFX1dBUk0QBBIYChRXQVJNVVBfU1RBVEVfQ09PTElORxAF');

@$core.Deprecated('Use reputationBandDescriptor instead')
const ReputationBand$json = {
  '1': 'ReputationBand',
  '2': [
    {'1': 'REPUTATION_BAND_UNSPECIFIED', '2': 0},
    {'1': 'REPUTATION_BAND_CRITICAL', '2': 1},
    {'1': 'REPUTATION_BAND_BAD', '2': 2},
    {'1': 'REPUTATION_BAND_FAIR', '2': 3},
    {'1': 'REPUTATION_BAND_GOOD', '2': 4},
    {'1': 'REPUTATION_BAND_EXCELLENT', '2': 5},
  ],
};

/// Descriptor for `ReputationBand`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List reputationBandDescriptor = $convert.base64Decode(
    'Cg5SZXB1dGF0aW9uQmFuZBIfChtSRVBVVEFUSU9OX0JBTkRfVU5TUEVDSUZJRUQQABIcChhSRV'
    'BVVEFUSU9OX0JBTkRfQ1JJVElDQUwQARIXChNSRVBVVEFUSU9OX0JBTkRfQkFEEAISGAoUUkVQ'
    'VVRBVElPTl9CQU5EX0ZBSVIQAxIYChRSRVBVVEFUSU9OX0JBTkRfR09PRBAEEh0KGVJFUFVUQV'
    'RJT05fQkFORF9FWENFTExFTlQQBQ==');

@$core.Deprecated('Use sendingDomainDescriptor instead')
const SendingDomain$json = {
  '1': 'SendingDomain',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '8': {}, '10': 'id'},
    {'1': 'tenant_id', '3': 2, '4': 1, '5': 9, '10': 'tenantId'},
    {'1': 'domain', '3': 3, '4': 1, '5': 9, '10': 'domain'},
    {
      '1': 'state',
      '3': 4,
      '4': 1,
      '5': 14,
      '6': '.deliverability.v1.DomainState',
      '10': 'state'
    },
    {'1': 'spf_record', '3': 10, '4': 1, '5': 9, '10': 'spfRecord'},
    {'1': 'spf_lookup_count', '3': 11, '4': 1, '5': 5, '10': 'spfLookupCount'},
    {'1': 'spf_verified', '3': 12, '4': 1, '5': 8, '10': 'spfVerified'},
    {'1': 'dmarc_policy', '3': 20, '4': 1, '5': 9, '10': 'dmarcPolicy'},
    {'1': 'dmarc_pct', '3': 21, '4': 1, '5': 5, '10': 'dmarcPct'},
    {'1': 'dmarc_rua', '3': 22, '4': 1, '5': 9, '10': 'dmarcRua'},
    {'1': 'dmarc_verified', '3': 23, '4': 1, '5': 8, '10': 'dmarcVerified'},
    {'1': 'dkim_verified', '3': 30, '4': 1, '5': 8, '10': 'dkimVerified'},
    {'1': 'health_score', '3': 40, '4': 1, '5': 2, '10': 'healthScore'},
    {
      '1': 'reputation_band',
      '3': 41,
      '4': 1,
      '5': 14,
      '6': '.deliverability.v1.ReputationBand',
      '10': 'reputationBand'
    },
    {
      '1': 'created_at',
      '3': 90,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'createdAt'
    },
    {
      '1': 'modified_at',
      '3': 91,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'modifiedAt'
    },
    {
      '1': 'extras',
      '3': 100,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Struct',
      '10': 'extras'
    },
  ],
};

/// Descriptor for `SendingDomain`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sendingDomainDescriptor = $convert.base64Decode(
    'Cg1TZW5kaW5nRG9tYWluEigKAmlkGAEgASgJQhi6SBVyExADGCgyDV5bMC05YS16Xy1dKyRSAm'
    'lkEhsKCXRlbmFudF9pZBgCIAEoCVIIdGVuYW50SWQSFgoGZG9tYWluGAMgASgJUgZkb21haW4S'
    'NAoFc3RhdGUYBCABKA4yHi5kZWxpdmVyYWJpbGl0eS52MS5Eb21haW5TdGF0ZVIFc3RhdGUSHQ'
    'oKc3BmX3JlY29yZBgKIAEoCVIJc3BmUmVjb3JkEigKEHNwZl9sb29rdXBfY291bnQYCyABKAVS'
    'DnNwZkxvb2t1cENvdW50EiEKDHNwZl92ZXJpZmllZBgMIAEoCFILc3BmVmVyaWZpZWQSIQoMZG'
    '1hcmNfcG9saWN5GBQgASgJUgtkbWFyY1BvbGljeRIbCglkbWFyY19wY3QYFSABKAVSCGRtYXJj'
    'UGN0EhsKCWRtYXJjX3J1YRgWIAEoCVIIZG1hcmNSdWESJQoOZG1hcmNfdmVyaWZpZWQYFyABKA'
    'hSDWRtYXJjVmVyaWZpZWQSIwoNZGtpbV92ZXJpZmllZBgeIAEoCFIMZGtpbVZlcmlmaWVkEiEK'
    'DGhlYWx0aF9zY29yZRgoIAEoAlILaGVhbHRoU2NvcmUSSgoPcmVwdXRhdGlvbl9iYW5kGCkgAS'
    'gOMiEuZGVsaXZlcmFiaWxpdHkudjEuUmVwdXRhdGlvbkJhbmRSDnJlcHV0YXRpb25CYW5kEjkK'
    'CmNyZWF0ZWRfYXQYWiABKAsyGi5nb29nbGUucHJvdG9idWYuVGltZXN0YW1wUgljcmVhdGVkQX'
    'QSOwoLbW9kaWZpZWRfYXQYWyABKAsyGi5nb29nbGUucHJvdG9idWYuVGltZXN0YW1wUgptb2Rp'
    'ZmllZEF0Ei8KBmV4dHJhcxhkIAEoCzIXLmdvb2dsZS5wcm90b2J1Zi5TdHJ1Y3RSBmV4dHJhcw'
    '==');

@$core.Deprecated('Use dKIMKeyDescriptor instead')
const DKIMKey$json = {
  '1': 'DKIMKey',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'domain_id', '3': 2, '4': 1, '5': 9, '10': 'domainId'},
    {'1': 'selector', '3': 3, '4': 1, '5': 9, '10': 'selector'},
    {'1': 'algorithm', '3': 4, '4': 1, '5': 9, '10': 'algorithm'},
    {
      '1': 'state',
      '3': 5,
      '4': 1,
      '5': 14,
      '6': '.deliverability.v1.DKIMKeyState',
      '10': 'state'
    },
    {'1': 'public_key', '3': 6, '4': 1, '5': 9, '10': 'publicKey'},
    {
      '1': 'activated_at',
      '3': 10,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'activatedAt'
    },
    {
      '1': 'retired_at',
      '3': 11,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'retiredAt'
    },
    {
      '1': 'created_at',
      '3': 90,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'createdAt'
    },
  ],
};

/// Descriptor for `DKIMKey`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List dKIMKeyDescriptor = $convert.base64Decode(
    'CgdES0lNS2V5Eg4KAmlkGAEgASgJUgJpZBIbCglkb21haW5faWQYAiABKAlSCGRvbWFpbklkEh'
    'oKCHNlbGVjdG9yGAMgASgJUghzZWxlY3RvchIcCglhbGdvcml0aG0YBCABKAlSCWFsZ29yaXRo'
    'bRI1CgVzdGF0ZRgFIAEoDjIfLmRlbGl2ZXJhYmlsaXR5LnYxLkRLSU1LZXlTdGF0ZVIFc3RhdG'
    'USHQoKcHVibGljX2tleRgGIAEoCVIJcHVibGljS2V5Ej0KDGFjdGl2YXRlZF9hdBgKIAEoCzIa'
    'Lmdvb2dsZS5wcm90b2J1Zi5UaW1lc3RhbXBSC2FjdGl2YXRlZEF0EjkKCnJldGlyZWRfYXQYCy'
    'ABKAsyGi5nb29nbGUucHJvdG9idWYuVGltZXN0YW1wUglyZXRpcmVkQXQSOQoKY3JlYXRlZF9h'
    'dBhaIAEoCzIaLmdvb2dsZS5wcm90b2J1Zi5UaW1lc3RhbXBSCWNyZWF0ZWRBdA==');

@$core.Deprecated('Use iPPoolDescriptor instead')
const IPPool$json = {
  '1': 'IPPool',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '8': {}, '10': 'id'},
    {'1': 'tenant_id', '3': 2, '4': 1, '5': 9, '10': 'tenantId'},
    {'1': 'name', '3': 3, '4': 1, '5': 9, '10': 'name'},
    {'1': 'purpose', '3': 4, '4': 1, '5': 9, '10': 'purpose'},
    {'1': 'state', '3': 5, '4': 1, '5': 9, '10': 'state'},
    {
      '1': 'addresses',
      '3': 10,
      '4': 3,
      '5': 11,
      '6': '.deliverability.v1.IPAddress',
      '10': 'addresses'
    },
    {
      '1': 'created_at',
      '3': 90,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'createdAt'
    },
    {
      '1': 'extras',
      '3': 100,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Struct',
      '10': 'extras'
    },
  ],
};

/// Descriptor for `IPPool`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List iPPoolDescriptor = $convert.base64Decode(
    'CgZJUFBvb2wSKAoCaWQYASABKAlCGLpIFXITEAMYKDINXlswLTlhLXpfLV0rJFICaWQSGwoJdG'
    'VuYW50X2lkGAIgASgJUgh0ZW5hbnRJZBISCgRuYW1lGAMgASgJUgRuYW1lEhgKB3B1cnBvc2UY'
    'BCABKAlSB3B1cnBvc2USFAoFc3RhdGUYBSABKAlSBXN0YXRlEjoKCWFkZHJlc3NlcxgKIAMoCz'
    'IcLmRlbGl2ZXJhYmlsaXR5LnYxLklQQWRkcmVzc1IJYWRkcmVzc2VzEjkKCmNyZWF0ZWRfYXQY'
    'WiABKAsyGi5nb29nbGUucHJvdG9idWYuVGltZXN0YW1wUgljcmVhdGVkQXQSLwoGZXh0cmFzGG'
    'QgASgLMhcuZ29vZ2xlLnByb3RvYnVmLlN0cnVjdFIGZXh0cmFz');

@$core.Deprecated('Use iPAddressDescriptor instead')
const IPAddress$json = {
  '1': 'IPAddress',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'pool_id', '3': 2, '4': 1, '5': 9, '10': 'poolId'},
    {'1': 'ip', '3': 3, '4': 1, '5': 9, '10': 'ip'},
    {'1': 'ptr_record', '3': 4, '4': 1, '5': 9, '10': 'ptrRecord'},
    {
      '1': 'warmup_state',
      '3': 5,
      '4': 1,
      '5': 14,
      '6': '.deliverability.v1.WarmupState',
      '10': 'warmupState'
    },
    {'1': 'warmup_day', '3': 6, '4': 1, '5': 5, '10': 'warmupDay'},
    {
      '1': 'last_used',
      '3': 10,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'lastUsed'
    },
    {
      '1': 'created_at',
      '3': 90,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'createdAt'
    },
  ],
};

/// Descriptor for `IPAddress`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List iPAddressDescriptor = $convert.base64Decode(
    'CglJUEFkZHJlc3MSDgoCaWQYASABKAlSAmlkEhcKB3Bvb2xfaWQYAiABKAlSBnBvb2xJZBIOCg'
    'JpcBgDIAEoCVICaXASHQoKcHRyX3JlY29yZBgEIAEoCVIJcHRyUmVjb3JkEkEKDHdhcm11cF9z'
    'dGF0ZRgFIAEoDjIeLmRlbGl2ZXJhYmlsaXR5LnYxLldhcm11cFN0YXRlUgt3YXJtdXBTdGF0ZR'
    'IdCgp3YXJtdXBfZGF5GAYgASgFUgl3YXJtdXBEYXkSNwoJbGFzdF91c2VkGAogASgLMhouZ29v'
    'Z2xlLnByb3RvYnVmLlRpbWVzdGFtcFIIbGFzdFVzZWQSOQoKY3JlYXRlZF9hdBhaIAEoCzIaLm'
    'dvb2dsZS5wcm90b2J1Zi5UaW1lc3RhbXBSCWNyZWF0ZWRBdA==');

@$core.Deprecated('Use policyDescriptor instead')
const Policy$json = {
  '1': 'Policy',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '8': {}, '10': 'id'},
    {'1': 'tenant_id', '3': 2, '4': 1, '5': 9, '10': 'tenantId'},
    {'1': 'name', '3': 3, '4': 1, '5': 9, '10': 'name'},
    {'1': 'description', '3': 4, '4': 1, '5': 9, '10': 'description'},
    {'1': 'priority', '3': 5, '4': 1, '5': 5, '10': 'priority'},
    {'1': 'enabled', '3': 6, '4': 1, '5': 8, '10': 'enabled'},
    {
      '1': 'conditions',
      '3': 10,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Struct',
      '10': 'conditions'
    },
    {
      '1': 'actions',
      '3': 11,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Struct',
      '10': 'actions'
    },
    {'1': 'cooldown_seconds', '3': 12, '4': 1, '5': 5, '10': 'cooldownSeconds'},
    {
      '1': 'last_fired',
      '3': 13,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'lastFired'
    },
    {
      '1': 'created_at',
      '3': 90,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'createdAt'
    },
    {
      '1': 'extras',
      '3': 100,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Struct',
      '10': 'extras'
    },
  ],
};

/// Descriptor for `Policy`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List policyDescriptor = $convert.base64Decode(
    'CgZQb2xpY3kSKAoCaWQYASABKAlCGLpIFXITEAMYKDINXlswLTlhLXpfLV0rJFICaWQSGwoJdG'
    'VuYW50X2lkGAIgASgJUgh0ZW5hbnRJZBISCgRuYW1lGAMgASgJUgRuYW1lEiAKC2Rlc2NyaXB0'
    'aW9uGAQgASgJUgtkZXNjcmlwdGlvbhIaCghwcmlvcml0eRgFIAEoBVIIcHJpb3JpdHkSGAoHZW'
    '5hYmxlZBgGIAEoCFIHZW5hYmxlZBI3Cgpjb25kaXRpb25zGAogASgLMhcuZ29vZ2xlLnByb3Rv'
    'YnVmLlN0cnVjdFIKY29uZGl0aW9ucxIxCgdhY3Rpb25zGAsgASgLMhcuZ29vZ2xlLnByb3RvYn'
    'VmLlN0cnVjdFIHYWN0aW9ucxIpChBjb29sZG93bl9zZWNvbmRzGAwgASgFUg9jb29sZG93blNl'
    'Y29uZHMSOQoKbGFzdF9maXJlZBgNIAEoCzIaLmdvb2dsZS5wcm90b2J1Zi5UaW1lc3RhbXBSCW'
    'xhc3RGaXJlZBI5CgpjcmVhdGVkX2F0GFogASgLMhouZ29vZ2xlLnByb3RvYnVmLlRpbWVzdGFt'
    'cFIJY3JlYXRlZEF0Ei8KBmV4dHJhcxhkIAEoCzIXLmdvb2dsZS5wcm90b2J1Zi5TdHJ1Y3RSBm'
    'V4dHJhcw==');

@$core.Deprecated('Use reputationSnapshotDescriptor instead')
const ReputationSnapshot$json = {
  '1': 'ReputationSnapshot',
  '2': [
    {'1': 'domain', '3': 1, '4': 1, '5': 9, '10': 'domain'},
    {'1': 'ip', '3': 2, '4': 1, '5': 9, '10': 'ip'},
    {'1': 'isp', '3': 3, '4': 1, '5': 9, '10': 'isp'},
    {'1': 'score', '3': 4, '4': 1, '5': 2, '10': 'score'},
    {
      '1': 'band',
      '3': 5,
      '4': 1,
      '5': 14,
      '6': '.deliverability.v1.ReputationBand',
      '10': 'band'
    },
    {'1': 'bounce_rate', '3': 10, '4': 1, '5': 2, '10': 'bounceRate'},
    {'1': 'deferral_rate', '3': 11, '4': 1, '5': 2, '10': 'deferralRate'},
    {'1': 'complaint_rate', '3': 12, '4': 1, '5': 2, '10': 'complaintRate'},
    {'1': 'dkim_pass_rate', '3': 13, '4': 1, '5': 2, '10': 'dkimPassRate'},
    {'1': 'spf_pass_rate', '3': 14, '4': 1, '5': 2, '10': 'spfPassRate'},
    {'1': 'blocklist_count', '3': 15, '4': 1, '5': 5, '10': 'blocklistCount'},
    {
      '1': 'computed_at',
      '3': 20,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'computedAt'
    },
  ],
};

/// Descriptor for `ReputationSnapshot`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List reputationSnapshotDescriptor = $convert.base64Decode(
    'ChJSZXB1dGF0aW9uU25hcHNob3QSFgoGZG9tYWluGAEgASgJUgZkb21haW4SDgoCaXAYAiABKA'
    'lSAmlwEhAKA2lzcBgDIAEoCVIDaXNwEhQKBXNjb3JlGAQgASgCUgVzY29yZRI1CgRiYW5kGAUg'
    'ASgOMiEuZGVsaXZlcmFiaWxpdHkudjEuUmVwdXRhdGlvbkJhbmRSBGJhbmQSHwoLYm91bmNlX3'
    'JhdGUYCiABKAJSCmJvdW5jZVJhdGUSIwoNZGVmZXJyYWxfcmF0ZRgLIAEoAlIMZGVmZXJyYWxS'
    'YXRlEiUKDmNvbXBsYWludF9yYXRlGAwgASgCUg1jb21wbGFpbnRSYXRlEiQKDmRraW1fcGFzc1'
    '9yYXRlGA0gASgCUgxka2ltUGFzc1JhdGUSIgoNc3BmX3Bhc3NfcmF0ZRgOIAEoAlILc3BmUGFz'
    'c1JhdGUSJwoPYmxvY2tsaXN0X2NvdW50GA8gASgFUg5ibG9ja2xpc3RDb3VudBI7Cgtjb21wdX'
    'RlZF9hdBgUIAEoCzIaLmdvb2dsZS5wcm90b2J1Zi5UaW1lc3RhbXBSCmNvbXB1dGVkQXQ=');

@$core.Deprecated('Use warmupPlanDescriptor instead')
const WarmupPlan$json = {
  '1': 'WarmupPlan',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '8': {}, '10': 'id'},
    {'1': 'pool_id', '3': 2, '4': 1, '5': 9, '10': 'poolId'},
    {'1': 'domain_id', '3': 3, '4': 1, '5': 9, '10': 'domainId'},
    {
      '1': 'state',
      '3': 4,
      '4': 1,
      '5': 14,
      '6': '.deliverability.v1.WarmupState',
      '10': 'state'
    },
    {'1': 'current_day', '3': 5, '4': 1, '5': 5, '10': 'currentDay'},
    {
      '1': 'schedule',
      '3': 10,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Struct',
      '10': 'schedule'
    },
    {
      '1': 'started_at',
      '3': 11,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'startedAt'
    },
    {
      '1': 'created_at',
      '3': 90,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'createdAt'
    },
  ],
};

/// Descriptor for `WarmupPlan`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List warmupPlanDescriptor = $convert.base64Decode(
    'CgpXYXJtdXBQbGFuEigKAmlkGAEgASgJQhi6SBVyExADGCgyDV5bMC05YS16Xy1dKyRSAmlkEh'
    'cKB3Bvb2xfaWQYAiABKAlSBnBvb2xJZBIbCglkb21haW5faWQYAyABKAlSCGRvbWFpbklkEjQK'
    'BXN0YXRlGAQgASgOMh4uZGVsaXZlcmFiaWxpdHkudjEuV2FybXVwU3RhdGVSBXN0YXRlEh8KC2'
    'N1cnJlbnRfZGF5GAUgASgFUgpjdXJyZW50RGF5EjMKCHNjaGVkdWxlGAogASgLMhcuZ29vZ2xl'
    'LnByb3RvYnVmLlN0cnVjdFIIc2NoZWR1bGUSOQoKc3RhcnRlZF9hdBgLIAEoCzIaLmdvb2dsZS'
    '5wcm90b2J1Zi5UaW1lc3RhbXBSCXN0YXJ0ZWRBdBI5CgpjcmVhdGVkX2F0GFogASgLMhouZ29v'
    'Z2xlLnByb3RvYnVmLlRpbWVzdGFtcFIJY3JlYXRlZEF0');

@$core.Deprecated('Use mTANodeDescriptor instead')
const MTANode$json = {
  '1': 'MTANode',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '8': {}, '10': 'id'},
    {'1': 'tenant_id', '3': 2, '4': 1, '5': 9, '10': 'tenantId'},
    {'1': 'node_type', '3': 3, '4': 1, '5': 9, '10': 'nodeType'},
    {'1': 'hostname', '3': 4, '4': 1, '5': 9, '10': 'hostname'},
    {'1': 'state', '3': 5, '4': 1, '5': 9, '10': 'state'},
    {
      '1': 'last_seen',
      '3': 10,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'lastSeen'
    },
    {
      '1': 'extras',
      '3': 100,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Struct',
      '10': 'extras'
    },
  ],
};

/// Descriptor for `MTANode`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List mTANodeDescriptor = $convert.base64Decode(
    'CgdNVEFOb2RlEigKAmlkGAEgASgJQhi6SBVyExADGCgyDV5bMC05YS16Xy1dKyRSAmlkEhsKCX'
    'RlbmFudF9pZBgCIAEoCVIIdGVuYW50SWQSGwoJbm9kZV90eXBlGAMgASgJUghub2RlVHlwZRIa'
    'Cghob3N0bmFtZRgEIAEoCVIIaG9zdG5hbWUSFAoFc3RhdGUYBSABKAlSBXN0YXRlEjcKCWxhc3'
    'Rfc2VlbhgKIAEoCzIaLmdvb2dsZS5wcm90b2J1Zi5UaW1lc3RhbXBSCGxhc3RTZWVuEi8KBmV4'
    'dHJhcxhkIAEoCzIXLmdvb2dsZS5wcm90b2J1Zi5TdHJ1Y3RSBmV4dHJhcw==');

@$core.Deprecated('Use deliveryEventDescriptor instead')
const DeliveryEvent$json = {
  '1': 'DeliveryEvent',
  '2': [
    {'1': 'mta_node_id', '3': 1, '4': 1, '5': 9, '10': 'mtaNodeId'},
    {'1': 'queue_id', '3': 2, '4': 1, '5': 9, '10': 'queueId'},
    {'1': 'sender_domain', '3': 3, '4': 1, '5': 9, '10': 'senderDomain'},
    {'1': 'recipient_domain', '3': 4, '4': 1, '5': 9, '10': 'recipientDomain'},
    {'1': 'ip', '3': 5, '4': 1, '5': 9, '10': 'ip'},
    {'1': 'pool_id', '3': 6, '4': 1, '5': 9, '10': 'poolId'},
    {'1': 'status', '3': 7, '4': 1, '5': 9, '10': 'status'},
    {'1': 'dsn_code', '3': 8, '4': 1, '5': 9, '10': 'dsnCode'},
    {'1': 'dsn_class', '3': 9, '4': 1, '5': 9, '10': 'dsnClass'},
    {'1': 'response_text', '3': 10, '4': 1, '5': 9, '10': 'responseText'},
    {
      '1': 'timestamp',
      '3': 20,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'timestamp'
    },
  ],
};

/// Descriptor for `DeliveryEvent`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deliveryEventDescriptor = $convert.base64Decode(
    'Cg1EZWxpdmVyeUV2ZW50Eh4KC210YV9ub2RlX2lkGAEgASgJUgltdGFOb2RlSWQSGQoIcXVldW'
    'VfaWQYAiABKAlSB3F1ZXVlSWQSIwoNc2VuZGVyX2RvbWFpbhgDIAEoCVIMc2VuZGVyRG9tYWlu'
    'EikKEHJlY2lwaWVudF9kb21haW4YBCABKAlSD3JlY2lwaWVudERvbWFpbhIOCgJpcBgFIAEoCV'
    'ICaXASFwoHcG9vbF9pZBgGIAEoCVIGcG9vbElkEhYKBnN0YXR1cxgHIAEoCVIGc3RhdHVzEhkK'
    'CGRzbl9jb2RlGAggASgJUgdkc25Db2RlEhsKCWRzbl9jbGFzcxgJIAEoCVIIZHNuQ2xhc3MSIw'
    'oNcmVzcG9uc2VfdGV4dBgKIAEoCVIMcmVzcG9uc2VUZXh0EjgKCXRpbWVzdGFtcBgUIAEoCzIa'
    'Lmdvb2dsZS5wcm90b2J1Zi5UaW1lc3RhbXBSCXRpbWVzdGFtcA==');

@$core.Deprecated('Use createDomainRequestDescriptor instead')
const CreateDomainRequest$json = {
  '1': 'CreateDomainRequest',
  '2': [
    {'1': 'domain', '3': 1, '4': 1, '5': 9, '8': {}, '10': 'domain'},
    {'1': 'dns_provider_id', '3': 2, '4': 1, '5': 9, '10': 'dnsProviderId'},
    {
      '1': 'extras',
      '3': 100,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Struct',
      '10': 'extras'
    },
  ],
};

/// Descriptor for `CreateDomainRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createDomainRequestDescriptor = $convert.base64Decode(
    'ChNDcmVhdGVEb21haW5SZXF1ZXN0Eh8KBmRvbWFpbhgBIAEoCUIHukgEcgIQA1IGZG9tYWluEi'
    'YKD2Ruc19wcm92aWRlcl9pZBgCIAEoCVINZG5zUHJvdmlkZXJJZBIvCgZleHRyYXMYZCABKAsy'
    'Fy5nb29nbGUucHJvdG9idWYuU3RydWN0UgZleHRyYXM=');

@$core.Deprecated('Use createDomainResponseDescriptor instead')
const CreateDomainResponse$json = {
  '1': 'CreateDomainResponse',
  '2': [
    {
      '1': 'data',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.deliverability.v1.SendingDomain',
      '10': 'data'
    },
  ],
};

/// Descriptor for `CreateDomainResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createDomainResponseDescriptor = $convert.base64Decode(
    'ChRDcmVhdGVEb21haW5SZXNwb25zZRI0CgRkYXRhGAEgASgLMiAuZGVsaXZlcmFiaWxpdHkudj'
    'EuU2VuZGluZ0RvbWFpblIEZGF0YQ==');

@$core.Deprecated('Use getDomainRequestDescriptor instead')
const GetDomainRequest$json = {
  '1': 'GetDomainRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '8': {}, '10': 'id'},
  ],
};

/// Descriptor for `GetDomainRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getDomainRequestDescriptor = $convert.base64Decode(
    'ChBHZXREb21haW5SZXF1ZXN0EigKAmlkGAEgASgJQhi6SBVyExADGCgyDV5bMC05YS16Xy1dKy'
    'RSAmlk');

@$core.Deprecated('Use getDomainResponseDescriptor instead')
const GetDomainResponse$json = {
  '1': 'GetDomainResponse',
  '2': [
    {
      '1': 'data',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.deliverability.v1.SendingDomain',
      '10': 'data'
    },
  ],
};

/// Descriptor for `GetDomainResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getDomainResponseDescriptor = $convert.base64Decode(
    'ChFHZXREb21haW5SZXNwb25zZRI0CgRkYXRhGAEgASgLMiAuZGVsaXZlcmFiaWxpdHkudjEuU2'
    'VuZGluZ0RvbWFpblIEZGF0YQ==');

@$core.Deprecated('Use listDomainsRequestDescriptor instead')
const ListDomainsRequest$json = {
  '1': 'ListDomainsRequest',
  '2': [
    {'1': 'query', '3': 1, '4': 1, '5': 9, '10': 'query'},
    {'1': 'page_size', '3': 2, '4': 1, '5': 5, '10': 'pageSize'},
    {'1': 'page_token', '3': 3, '4': 1, '5': 9, '10': 'pageToken'},
  ],
};

/// Descriptor for `ListDomainsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listDomainsRequestDescriptor = $convert.base64Decode(
    'ChJMaXN0RG9tYWluc1JlcXVlc3QSFAoFcXVlcnkYASABKAlSBXF1ZXJ5EhsKCXBhZ2Vfc2l6ZR'
    'gCIAEoBVIIcGFnZVNpemUSHQoKcGFnZV90b2tlbhgDIAEoCVIJcGFnZVRva2Vu');

@$core.Deprecated('Use listDomainsResponseDescriptor instead')
const ListDomainsResponse$json = {
  '1': 'ListDomainsResponse',
  '2': [
    {
      '1': 'data',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.deliverability.v1.SendingDomain',
      '10': 'data'
    },
    {'1': 'next_page_token', '3': 2, '4': 1, '5': 9, '10': 'nextPageToken'},
  ],
};

/// Descriptor for `ListDomainsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listDomainsResponseDescriptor = $convert.base64Decode(
    'ChNMaXN0RG9tYWluc1Jlc3BvbnNlEjQKBGRhdGEYASADKAsyIC5kZWxpdmVyYWJpbGl0eS52MS'
    '5TZW5kaW5nRG9tYWluUgRkYXRhEiYKD25leHRfcGFnZV90b2tlbhgCIAEoCVINbmV4dFBhZ2VU'
    'b2tlbg==');

@$core.Deprecated('Use verifyDomainRequestDescriptor instead')
const VerifyDomainRequest$json = {
  '1': 'VerifyDomainRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '8': {}, '10': 'id'},
  ],
};

/// Descriptor for `VerifyDomainRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List verifyDomainRequestDescriptor = $convert.base64Decode(
    'ChNWZXJpZnlEb21haW5SZXF1ZXN0EigKAmlkGAEgASgJQhi6SBVyExADGCgyDV5bMC05YS16Xy'
    '1dKyRSAmlk');

@$core.Deprecated('Use verifyDomainResponseDescriptor instead')
const VerifyDomainResponse$json = {
  '1': 'VerifyDomainResponse',
  '2': [
    {
      '1': 'data',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.deliverability.v1.SendingDomain',
      '10': 'data'
    },
    {'1': 'spf_ok', '3': 2, '4': 1, '5': 8, '10': 'spfOk'},
    {'1': 'dkim_ok', '3': 3, '4': 1, '5': 8, '10': 'dkimOk'},
    {'1': 'dmarc_ok', '3': 4, '4': 1, '5': 8, '10': 'dmarcOk'},
    {'1': 'issues', '3': 5, '4': 3, '5': 9, '10': 'issues'},
  ],
};

/// Descriptor for `VerifyDomainResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List verifyDomainResponseDescriptor = $convert.base64Decode(
    'ChRWZXJpZnlEb21haW5SZXNwb25zZRI0CgRkYXRhGAEgASgLMiAuZGVsaXZlcmFiaWxpdHkudj'
    'EuU2VuZGluZ0RvbWFpblIEZGF0YRIVCgZzcGZfb2sYAiABKAhSBXNwZk9rEhcKB2RraW1fb2sY'
    'AyABKAhSBmRraW1PaxIZCghkbWFyY19vaxgEIAEoCFIHZG1hcmNPaxIWCgZpc3N1ZXMYBSADKA'
    'lSBmlzc3Vlcw==');

@$core.Deprecated('Use deleteDomainRequestDescriptor instead')
const DeleteDomainRequest$json = {
  '1': 'DeleteDomainRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '8': {}, '10': 'id'},
  ],
};

/// Descriptor for `DeleteDomainRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteDomainRequestDescriptor = $convert.base64Decode(
    'ChNEZWxldGVEb21haW5SZXF1ZXN0EigKAmlkGAEgASgJQhi6SBVyExADGCgyDV5bMC05YS16Xy'
    '1dKyRSAmlk');

@$core.Deprecated('Use deleteDomainResponseDescriptor instead')
const DeleteDomainResponse$json = {
  '1': 'DeleteDomainResponse',
};

/// Descriptor for `DeleteDomainResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteDomainResponseDescriptor =
    $convert.base64Decode('ChREZWxldGVEb21haW5SZXNwb25zZQ==');

@$core.Deprecated('Use rotateDKIMRequestDescriptor instead')
const RotateDKIMRequest$json = {
  '1': 'RotateDKIMRequest',
  '2': [
    {'1': 'domain_id', '3': 1, '4': 1, '5': 9, '8': {}, '10': 'domainId'},
    {'1': 'algorithm', '3': 2, '4': 1, '5': 9, '10': 'algorithm'},
  ],
};

/// Descriptor for `RotateDKIMRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List rotateDKIMRequestDescriptor = $convert.base64Decode(
    'ChFSb3RhdGVES0lNUmVxdWVzdBI1Cglkb21haW5faWQYASABKAlCGLpIFXITEAMYKDINXlswLT'
    'lhLXpfLV0rJFIIZG9tYWluSWQSHAoJYWxnb3JpdGhtGAIgASgJUglhbGdvcml0aG0=');

@$core.Deprecated('Use rotateDKIMResponseDescriptor instead')
const RotateDKIMResponse$json = {
  '1': 'RotateDKIMResponse',
  '2': [
    {
      '1': 'data',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.deliverability.v1.DKIMKey',
      '10': 'data'
    },
  ],
};

/// Descriptor for `RotateDKIMResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List rotateDKIMResponseDescriptor = $convert.base64Decode(
    'ChJSb3RhdGVES0lNUmVzcG9uc2USLgoEZGF0YRgBIAEoCzIaLmRlbGl2ZXJhYmlsaXR5LnYxLk'
    'RLSU1LZXlSBGRhdGE=');

@$core.Deprecated('Use listDKIMKeysRequestDescriptor instead')
const ListDKIMKeysRequest$json = {
  '1': 'ListDKIMKeysRequest',
  '2': [
    {'1': 'domain_id', '3': 1, '4': 1, '5': 9, '8': {}, '10': 'domainId'},
  ],
};

/// Descriptor for `ListDKIMKeysRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listDKIMKeysRequestDescriptor = $convert.base64Decode(
    'ChNMaXN0REtJTUtleXNSZXF1ZXN0EjUKCWRvbWFpbl9pZBgBIAEoCUIYukgVchMQAxgoMg1eWz'
    'AtOWEtel8tXSskUghkb21haW5JZA==');

@$core.Deprecated('Use listDKIMKeysResponseDescriptor instead')
const ListDKIMKeysResponse$json = {
  '1': 'ListDKIMKeysResponse',
  '2': [
    {
      '1': 'data',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.deliverability.v1.DKIMKey',
      '10': 'data'
    },
  ],
};

/// Descriptor for `ListDKIMKeysResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listDKIMKeysResponseDescriptor = $convert.base64Decode(
    'ChRMaXN0REtJTUtleXNSZXNwb25zZRIuCgRkYXRhGAEgAygLMhouZGVsaXZlcmFiaWxpdHkudj'
    'EuREtJTUtleVIEZGF0YQ==');

@$core.Deprecated('Use createIPPoolRequestDescriptor instead')
const CreateIPPoolRequest$json = {
  '1': 'CreateIPPoolRequest',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '8': {}, '10': 'name'},
    {'1': 'purpose', '3': 2, '4': 1, '5': 9, '10': 'purpose'},
    {
      '1': 'extras',
      '3': 100,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Struct',
      '10': 'extras'
    },
  ],
};

/// Descriptor for `CreateIPPoolRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createIPPoolRequestDescriptor = $convert.base64Decode(
    'ChNDcmVhdGVJUFBvb2xSZXF1ZXN0EhsKBG5hbWUYASABKAlCB7pIBHICEAFSBG5hbWUSGAoHcH'
    'VycG9zZRgCIAEoCVIHcHVycG9zZRIvCgZleHRyYXMYZCABKAsyFy5nb29nbGUucHJvdG9idWYu'
    'U3RydWN0UgZleHRyYXM=');

@$core.Deprecated('Use createIPPoolResponseDescriptor instead')
const CreateIPPoolResponse$json = {
  '1': 'CreateIPPoolResponse',
  '2': [
    {
      '1': 'data',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.deliverability.v1.IPPool',
      '10': 'data'
    },
  ],
};

/// Descriptor for `CreateIPPoolResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createIPPoolResponseDescriptor = $convert.base64Decode(
    'ChRDcmVhdGVJUFBvb2xSZXNwb25zZRItCgRkYXRhGAEgASgLMhkuZGVsaXZlcmFiaWxpdHkudj'
    'EuSVBQb29sUgRkYXRh');

@$core.Deprecated('Use getIPPoolRequestDescriptor instead')
const GetIPPoolRequest$json = {
  '1': 'GetIPPoolRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '8': {}, '10': 'id'},
  ],
};

/// Descriptor for `GetIPPoolRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getIPPoolRequestDescriptor = $convert.base64Decode(
    'ChBHZXRJUFBvb2xSZXF1ZXN0EigKAmlkGAEgASgJQhi6SBVyExADGCgyDV5bMC05YS16Xy1dKy'
    'RSAmlk');

@$core.Deprecated('Use getIPPoolResponseDescriptor instead')
const GetIPPoolResponse$json = {
  '1': 'GetIPPoolResponse',
  '2': [
    {
      '1': 'data',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.deliverability.v1.IPPool',
      '10': 'data'
    },
  ],
};

/// Descriptor for `GetIPPoolResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getIPPoolResponseDescriptor = $convert.base64Decode(
    'ChFHZXRJUFBvb2xSZXNwb25zZRItCgRkYXRhGAEgASgLMhkuZGVsaXZlcmFiaWxpdHkudjEuSV'
    'BQb29sUgRkYXRh');

@$core.Deprecated('Use listIPPoolsRequestDescriptor instead')
const ListIPPoolsRequest$json = {
  '1': 'ListIPPoolsRequest',
  '2': [
    {'1': 'query', '3': 1, '4': 1, '5': 9, '10': 'query'},
    {'1': 'page_size', '3': 2, '4': 1, '5': 5, '10': 'pageSize'},
    {'1': 'page_token', '3': 3, '4': 1, '5': 9, '10': 'pageToken'},
  ],
};

/// Descriptor for `ListIPPoolsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listIPPoolsRequestDescriptor = $convert.base64Decode(
    'ChJMaXN0SVBQb29sc1JlcXVlc3QSFAoFcXVlcnkYASABKAlSBXF1ZXJ5EhsKCXBhZ2Vfc2l6ZR'
    'gCIAEoBVIIcGFnZVNpemUSHQoKcGFnZV90b2tlbhgDIAEoCVIJcGFnZVRva2Vu');

@$core.Deprecated('Use listIPPoolsResponseDescriptor instead')
const ListIPPoolsResponse$json = {
  '1': 'ListIPPoolsResponse',
  '2': [
    {
      '1': 'data',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.deliverability.v1.IPPool',
      '10': 'data'
    },
    {'1': 'next_page_token', '3': 2, '4': 1, '5': 9, '10': 'nextPageToken'},
  ],
};

/// Descriptor for `ListIPPoolsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listIPPoolsResponseDescriptor = $convert.base64Decode(
    'ChNMaXN0SVBQb29sc1Jlc3BvbnNlEi0KBGRhdGEYASADKAsyGS5kZWxpdmVyYWJpbGl0eS52MS'
    '5JUFBvb2xSBGRhdGESJgoPbmV4dF9wYWdlX3Rva2VuGAIgASgJUg1uZXh0UGFnZVRva2Vu');

@$core.Deprecated('Use addIPToPoolRequestDescriptor instead')
const AddIPToPoolRequest$json = {
  '1': 'AddIPToPoolRequest',
  '2': [
    {'1': 'pool_id', '3': 1, '4': 1, '5': 9, '8': {}, '10': 'poolId'},
    {'1': 'ip', '3': 2, '4': 1, '5': 9, '8': {}, '10': 'ip'},
    {'1': 'ptr_record', '3': 3, '4': 1, '5': 9, '10': 'ptrRecord'},
  ],
};

/// Descriptor for `AddIPToPoolRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addIPToPoolRequestDescriptor = $convert.base64Decode(
    'ChJBZGRJUFRvUG9vbFJlcXVlc3QSMQoHcG9vbF9pZBgBIAEoCUIYukgVchMQAxgoMg1eWzAtOW'
    'Etel8tXSskUgZwb29sSWQSFwoCaXAYAiABKAlCB7pIBHICEAdSAmlwEh0KCnB0cl9yZWNvcmQY'
    'AyABKAlSCXB0clJlY29yZA==');

@$core.Deprecated('Use addIPToPoolResponseDescriptor instead')
const AddIPToPoolResponse$json = {
  '1': 'AddIPToPoolResponse',
  '2': [
    {
      '1': 'data',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.deliverability.v1.IPAddress',
      '10': 'data'
    },
  ],
};

/// Descriptor for `AddIPToPoolResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addIPToPoolResponseDescriptor = $convert.base64Decode(
    'ChNBZGRJUFRvUG9vbFJlc3BvbnNlEjAKBGRhdGEYASABKAsyHC5kZWxpdmVyYWJpbGl0eS52MS'
    '5JUEFkZHJlc3NSBGRhdGE=');

@$core.Deprecated('Use removeIPFromPoolRequestDescriptor instead')
const RemoveIPFromPoolRequest$json = {
  '1': 'RemoveIPFromPoolRequest',
  '2': [
    {'1': 'pool_id', '3': 1, '4': 1, '5': 9, '10': 'poolId'},
    {'1': 'ip_id', '3': 2, '4': 1, '5': 9, '10': 'ipId'},
  ],
};

/// Descriptor for `RemoveIPFromPoolRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List removeIPFromPoolRequestDescriptor =
    $convert.base64Decode(
        'ChdSZW1vdmVJUEZyb21Qb29sUmVxdWVzdBIXCgdwb29sX2lkGAEgASgJUgZwb29sSWQSEwoFaX'
        'BfaWQYAiABKAlSBGlwSWQ=');

@$core.Deprecated('Use removeIPFromPoolResponseDescriptor instead')
const RemoveIPFromPoolResponse$json = {
  '1': 'RemoveIPFromPoolResponse',
};

/// Descriptor for `RemoveIPFromPoolResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List removeIPFromPoolResponseDescriptor =
    $convert.base64Decode('ChhSZW1vdmVJUEZyb21Qb29sUmVzcG9uc2U=');

@$core.Deprecated('Use createWarmupPlanRequestDescriptor instead')
const CreateWarmupPlanRequest$json = {
  '1': 'CreateWarmupPlanRequest',
  '2': [
    {'1': 'pool_id', '3': 1, '4': 1, '5': 9, '8': {}, '10': 'poolId'},
    {'1': 'domain_id', '3': 2, '4': 1, '5': 9, '10': 'domainId'},
    {
      '1': 'schedule',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Struct',
      '10': 'schedule'
    },
  ],
};

/// Descriptor for `CreateWarmupPlanRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createWarmupPlanRequestDescriptor = $convert.base64Decode(
    'ChdDcmVhdGVXYXJtdXBQbGFuUmVxdWVzdBIxCgdwb29sX2lkGAEgASgJQhi6SBVyExADGCgyDV'
    '5bMC05YS16Xy1dKyRSBnBvb2xJZBIbCglkb21haW5faWQYAiABKAlSCGRvbWFpbklkEjMKCHNj'
    'aGVkdWxlGAMgASgLMhcuZ29vZ2xlLnByb3RvYnVmLlN0cnVjdFIIc2NoZWR1bGU=');

@$core.Deprecated('Use createWarmupPlanResponseDescriptor instead')
const CreateWarmupPlanResponse$json = {
  '1': 'CreateWarmupPlanResponse',
  '2': [
    {
      '1': 'data',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.deliverability.v1.WarmupPlan',
      '10': 'data'
    },
  ],
};

/// Descriptor for `CreateWarmupPlanResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createWarmupPlanResponseDescriptor =
    $convert.base64Decode(
        'ChhDcmVhdGVXYXJtdXBQbGFuUmVzcG9uc2USMQoEZGF0YRgBIAEoCzIdLmRlbGl2ZXJhYmlsaX'
        'R5LnYxLldhcm11cFBsYW5SBGRhdGE=');

@$core.Deprecated('Use getWarmupPlanRequestDescriptor instead')
const GetWarmupPlanRequest$json = {
  '1': 'GetWarmupPlanRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '8': {}, '10': 'id'},
  ],
};

/// Descriptor for `GetWarmupPlanRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getWarmupPlanRequestDescriptor = $convert.base64Decode(
    'ChRHZXRXYXJtdXBQbGFuUmVxdWVzdBIoCgJpZBgBIAEoCUIYukgVchMQAxgoMg1eWzAtOWEtel'
    '8tXSskUgJpZA==');

@$core.Deprecated('Use getWarmupPlanResponseDescriptor instead')
const GetWarmupPlanResponse$json = {
  '1': 'GetWarmupPlanResponse',
  '2': [
    {
      '1': 'data',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.deliverability.v1.WarmupPlan',
      '10': 'data'
    },
  ],
};

/// Descriptor for `GetWarmupPlanResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getWarmupPlanResponseDescriptor = $convert.base64Decode(
    'ChVHZXRXYXJtdXBQbGFuUmVzcG9uc2USMQoEZGF0YRgBIAEoCzIdLmRlbGl2ZXJhYmlsaXR5Ln'
    'YxLldhcm11cFBsYW5SBGRhdGE=');

@$core.Deprecated('Use pauseWarmupRequestDescriptor instead')
const PauseWarmupRequest$json = {
  '1': 'PauseWarmupRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `PauseWarmupRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pauseWarmupRequestDescriptor =
    $convert.base64Decode('ChJQYXVzZVdhcm11cFJlcXVlc3QSDgoCaWQYASABKAlSAmlk');

@$core.Deprecated('Use pauseWarmupResponseDescriptor instead')
const PauseWarmupResponse$json = {
  '1': 'PauseWarmupResponse',
  '2': [
    {
      '1': 'data',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.deliverability.v1.WarmupPlan',
      '10': 'data'
    },
  ],
};

/// Descriptor for `PauseWarmupResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pauseWarmupResponseDescriptor = $convert.base64Decode(
    'ChNQYXVzZVdhcm11cFJlc3BvbnNlEjEKBGRhdGEYASABKAsyHS5kZWxpdmVyYWJpbGl0eS52MS'
    '5XYXJtdXBQbGFuUgRkYXRh');

@$core.Deprecated('Use resumeWarmupRequestDescriptor instead')
const ResumeWarmupRequest$json = {
  '1': 'ResumeWarmupRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `ResumeWarmupRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List resumeWarmupRequestDescriptor = $convert
    .base64Decode('ChNSZXN1bWVXYXJtdXBSZXF1ZXN0Eg4KAmlkGAEgASgJUgJpZA==');

@$core.Deprecated('Use resumeWarmupResponseDescriptor instead')
const ResumeWarmupResponse$json = {
  '1': 'ResumeWarmupResponse',
  '2': [
    {
      '1': 'data',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.deliverability.v1.WarmupPlan',
      '10': 'data'
    },
  ],
};

/// Descriptor for `ResumeWarmupResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List resumeWarmupResponseDescriptor = $convert.base64Decode(
    'ChRSZXN1bWVXYXJtdXBSZXNwb25zZRIxCgRkYXRhGAEgASgLMh0uZGVsaXZlcmFiaWxpdHkudj'
    'EuV2FybXVwUGxhblIEZGF0YQ==');

@$core.Deprecated('Use createPolicyRequestDescriptor instead')
const CreatePolicyRequest$json = {
  '1': 'CreatePolicyRequest',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '8': {}, '10': 'name'},
    {'1': 'description', '3': 2, '4': 1, '5': 9, '10': 'description'},
    {'1': 'priority', '3': 3, '4': 1, '5': 5, '10': 'priority'},
    {
      '1': 'conditions',
      '3': 10,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Struct',
      '10': 'conditions'
    },
    {
      '1': 'actions',
      '3': 11,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Struct',
      '10': 'actions'
    },
    {'1': 'cooldown_seconds', '3': 12, '4': 1, '5': 5, '10': 'cooldownSeconds'},
  ],
};

/// Descriptor for `CreatePolicyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createPolicyRequestDescriptor = $convert.base64Decode(
    'ChNDcmVhdGVQb2xpY3lSZXF1ZXN0EhsKBG5hbWUYASABKAlCB7pIBHICEAFSBG5hbWUSIAoLZG'
    'VzY3JpcHRpb24YAiABKAlSC2Rlc2NyaXB0aW9uEhoKCHByaW9yaXR5GAMgASgFUghwcmlvcml0'
    'eRI3Cgpjb25kaXRpb25zGAogASgLMhcuZ29vZ2xlLnByb3RvYnVmLlN0cnVjdFIKY29uZGl0aW'
    '9ucxIxCgdhY3Rpb25zGAsgASgLMhcuZ29vZ2xlLnByb3RvYnVmLlN0cnVjdFIHYWN0aW9ucxIp'
    'ChBjb29sZG93bl9zZWNvbmRzGAwgASgFUg9jb29sZG93blNlY29uZHM=');

@$core.Deprecated('Use createPolicyResponseDescriptor instead')
const CreatePolicyResponse$json = {
  '1': 'CreatePolicyResponse',
  '2': [
    {
      '1': 'data',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.deliverability.v1.Policy',
      '10': 'data'
    },
  ],
};

/// Descriptor for `CreatePolicyResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createPolicyResponseDescriptor = $convert.base64Decode(
    'ChRDcmVhdGVQb2xpY3lSZXNwb25zZRItCgRkYXRhGAEgASgLMhkuZGVsaXZlcmFiaWxpdHkudj'
    'EuUG9saWN5UgRkYXRh');

@$core.Deprecated('Use updatePolicyRequestDescriptor instead')
const UpdatePolicyRequest$json = {
  '1': 'UpdatePolicyRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '8': {}, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'description', '3': 3, '4': 1, '5': 9, '10': 'description'},
    {'1': 'priority', '3': 4, '4': 1, '5': 5, '10': 'priority'},
    {'1': 'enabled', '3': 5, '4': 1, '5': 8, '10': 'enabled'},
    {
      '1': 'conditions',
      '3': 10,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Struct',
      '10': 'conditions'
    },
    {
      '1': 'actions',
      '3': 11,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Struct',
      '10': 'actions'
    },
    {'1': 'cooldown_seconds', '3': 12, '4': 1, '5': 5, '10': 'cooldownSeconds'},
  ],
};

/// Descriptor for `UpdatePolicyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updatePolicyRequestDescriptor = $convert.base64Decode(
    'ChNVcGRhdGVQb2xpY3lSZXF1ZXN0EigKAmlkGAEgASgJQhi6SBVyExADGCgyDV5bMC05YS16Xy'
    '1dKyRSAmlkEhIKBG5hbWUYAiABKAlSBG5hbWUSIAoLZGVzY3JpcHRpb24YAyABKAlSC2Rlc2Ny'
    'aXB0aW9uEhoKCHByaW9yaXR5GAQgASgFUghwcmlvcml0eRIYCgdlbmFibGVkGAUgASgIUgdlbm'
    'FibGVkEjcKCmNvbmRpdGlvbnMYCiABKAsyFy5nb29nbGUucHJvdG9idWYuU3RydWN0Ugpjb25k'
    'aXRpb25zEjEKB2FjdGlvbnMYCyABKAsyFy5nb29nbGUucHJvdG9idWYuU3RydWN0UgdhY3Rpb2'
    '5zEikKEGNvb2xkb3duX3NlY29uZHMYDCABKAVSD2Nvb2xkb3duU2Vjb25kcw==');

@$core.Deprecated('Use updatePolicyResponseDescriptor instead')
const UpdatePolicyResponse$json = {
  '1': 'UpdatePolicyResponse',
  '2': [
    {
      '1': 'data',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.deliverability.v1.Policy',
      '10': 'data'
    },
  ],
};

/// Descriptor for `UpdatePolicyResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updatePolicyResponseDescriptor = $convert.base64Decode(
    'ChRVcGRhdGVQb2xpY3lSZXNwb25zZRItCgRkYXRhGAEgASgLMhkuZGVsaXZlcmFiaWxpdHkudj'
    'EuUG9saWN5UgRkYXRh');

@$core.Deprecated('Use listPoliciesRequestDescriptor instead')
const ListPoliciesRequest$json = {
  '1': 'ListPoliciesRequest',
  '2': [
    {'1': 'query', '3': 1, '4': 1, '5': 9, '10': 'query'},
    {'1': 'page_size', '3': 2, '4': 1, '5': 5, '10': 'pageSize'},
    {'1': 'page_token', '3': 3, '4': 1, '5': 9, '10': 'pageToken'},
  ],
};

/// Descriptor for `ListPoliciesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listPoliciesRequestDescriptor = $convert.base64Decode(
    'ChNMaXN0UG9saWNpZXNSZXF1ZXN0EhQKBXF1ZXJ5GAEgASgJUgVxdWVyeRIbCglwYWdlX3Npem'
    'UYAiABKAVSCHBhZ2VTaXplEh0KCnBhZ2VfdG9rZW4YAyABKAlSCXBhZ2VUb2tlbg==');

@$core.Deprecated('Use listPoliciesResponseDescriptor instead')
const ListPoliciesResponse$json = {
  '1': 'ListPoliciesResponse',
  '2': [
    {
      '1': 'data',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.deliverability.v1.Policy',
      '10': 'data'
    },
    {'1': 'next_page_token', '3': 2, '4': 1, '5': 9, '10': 'nextPageToken'},
  ],
};

/// Descriptor for `ListPoliciesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listPoliciesResponseDescriptor = $convert.base64Decode(
    'ChRMaXN0UG9saWNpZXNSZXNwb25zZRItCgRkYXRhGAEgAygLMhkuZGVsaXZlcmFiaWxpdHkudj'
    'EuUG9saWN5UgRkYXRhEiYKD25leHRfcGFnZV90b2tlbhgCIAEoCVINbmV4dFBhZ2VUb2tlbg==');

@$core.Deprecated('Use deletePolicyRequestDescriptor instead')
const DeletePolicyRequest$json = {
  '1': 'DeletePolicyRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '8': {}, '10': 'id'},
  ],
};

/// Descriptor for `DeletePolicyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deletePolicyRequestDescriptor = $convert.base64Decode(
    'ChNEZWxldGVQb2xpY3lSZXF1ZXN0EigKAmlkGAEgASgJQhi6SBVyExADGCgyDV5bMC05YS16Xy'
    '1dKyRSAmlk');

@$core.Deprecated('Use deletePolicyResponseDescriptor instead')
const DeletePolicyResponse$json = {
  '1': 'DeletePolicyResponse',
};

/// Descriptor for `DeletePolicyResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deletePolicyResponseDescriptor =
    $convert.base64Decode('ChREZWxldGVQb2xpY3lSZXNwb25zZQ==');

@$core.Deprecated('Use getReputationRequestDescriptor instead')
const GetReputationRequest$json = {
  '1': 'GetReputationRequest',
  '2': [
    {'1': 'domain', '3': 1, '4': 1, '5': 9, '10': 'domain'},
    {'1': 'ip', '3': 2, '4': 1, '5': 9, '10': 'ip'},
    {'1': 'isp', '3': 3, '4': 1, '5': 9, '10': 'isp'},
  ],
};

/// Descriptor for `GetReputationRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getReputationRequestDescriptor = $convert.base64Decode(
    'ChRHZXRSZXB1dGF0aW9uUmVxdWVzdBIWCgZkb21haW4YASABKAlSBmRvbWFpbhIOCgJpcBgCIA'
    'EoCVICaXASEAoDaXNwGAMgASgJUgNpc3A=');

@$core.Deprecated('Use getReputationResponseDescriptor instead')
const GetReputationResponse$json = {
  '1': 'GetReputationResponse',
  '2': [
    {
      '1': 'data',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.deliverability.v1.ReputationSnapshot',
      '10': 'data'
    },
  ],
};

/// Descriptor for `GetReputationResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getReputationResponseDescriptor = $convert.base64Decode(
    'ChVHZXRSZXB1dGF0aW9uUmVzcG9uc2USOQoEZGF0YRgBIAEoCzIlLmRlbGl2ZXJhYmlsaXR5Ln'
    'YxLlJlcHV0YXRpb25TbmFwc2hvdFIEZGF0YQ==');

@$core.Deprecated('Use getReputationHistoryRequestDescriptor instead')
const GetReputationHistoryRequest$json = {
  '1': 'GetReputationHistoryRequest',
  '2': [
    {'1': 'domain', '3': 1, '4': 1, '5': 9, '10': 'domain'},
    {'1': 'ip', '3': 2, '4': 1, '5': 9, '10': 'ip'},
    {'1': 'isp', '3': 3, '4': 1, '5': 9, '10': 'isp'},
    {
      '1': 'start',
      '3': 10,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'start'
    },
    {
      '1': 'end',
      '3': 11,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'end'
    },
  ],
};

/// Descriptor for `GetReputationHistoryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getReputationHistoryRequestDescriptor = $convert.base64Decode(
    'ChtHZXRSZXB1dGF0aW9uSGlzdG9yeVJlcXVlc3QSFgoGZG9tYWluGAEgASgJUgZkb21haW4SDg'
    'oCaXAYAiABKAlSAmlwEhAKA2lzcBgDIAEoCVIDaXNwEjAKBXN0YXJ0GAogASgLMhouZ29vZ2xl'
    'LnByb3RvYnVmLlRpbWVzdGFtcFIFc3RhcnQSLAoDZW5kGAsgASgLMhouZ29vZ2xlLnByb3RvYn'
    'VmLlRpbWVzdGFtcFIDZW5k');

@$core.Deprecated('Use getReputationHistoryResponseDescriptor instead')
const GetReputationHistoryResponse$json = {
  '1': 'GetReputationHistoryResponse',
  '2': [
    {
      '1': 'data',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.deliverability.v1.ReputationSnapshot',
      '10': 'data'
    },
  ],
};

/// Descriptor for `GetReputationHistoryResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getReputationHistoryResponseDescriptor =
    $convert.base64Decode(
        'ChxHZXRSZXB1dGF0aW9uSGlzdG9yeVJlc3BvbnNlEjkKBGRhdGEYASADKAsyJS5kZWxpdmVyYW'
        'JpbGl0eS52MS5SZXB1dGF0aW9uU25hcHNob3RSBGRhdGE=');

@$core.Deprecated('Use registerNodeRequestDescriptor instead')
const RegisterNodeRequest$json = {
  '1': 'RegisterNodeRequest',
  '2': [
    {'1': 'node_type', '3': 1, '4': 1, '5': 9, '10': 'nodeType'},
    {'1': 'hostname', '3': 2, '4': 1, '5': 9, '10': 'hostname'},
    {'1': 'agent_port', '3': 3, '4': 1, '5': 5, '10': 'agentPort'},
    {
      '1': 'extras',
      '3': 100,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Struct',
      '10': 'extras'
    },
  ],
};

/// Descriptor for `RegisterNodeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List registerNodeRequestDescriptor = $convert.base64Decode(
    'ChNSZWdpc3Rlck5vZGVSZXF1ZXN0EhsKCW5vZGVfdHlwZRgBIAEoCVIIbm9kZVR5cGUSGgoIaG'
    '9zdG5hbWUYAiABKAlSCGhvc3RuYW1lEh0KCmFnZW50X3BvcnQYAyABKAVSCWFnZW50UG9ydBIv'
    'CgZleHRyYXMYZCABKAsyFy5nb29nbGUucHJvdG9idWYuU3RydWN0UgZleHRyYXM=');

@$core.Deprecated('Use registerNodeResponseDescriptor instead')
const RegisterNodeResponse$json = {
  '1': 'RegisterNodeResponse',
  '2': [
    {
      '1': 'data',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.deliverability.v1.MTANode',
      '10': 'data'
    },
  ],
};

/// Descriptor for `RegisterNodeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List registerNodeResponseDescriptor = $convert.base64Decode(
    'ChRSZWdpc3Rlck5vZGVSZXNwb25zZRIuCgRkYXRhGAEgASgLMhouZGVsaXZlcmFiaWxpdHkudj'
    'EuTVRBTm9kZVIEZGF0YQ==');

@$core.Deprecated('Use listNodesRequestDescriptor instead')
const ListNodesRequest$json = {
  '1': 'ListNodesRequest',
  '2': [
    {'1': 'query', '3': 1, '4': 1, '5': 9, '10': 'query'},
    {'1': 'page_size', '3': 2, '4': 1, '5': 5, '10': 'pageSize'},
    {'1': 'page_token', '3': 3, '4': 1, '5': 9, '10': 'pageToken'},
  ],
};

/// Descriptor for `ListNodesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listNodesRequestDescriptor = $convert.base64Decode(
    'ChBMaXN0Tm9kZXNSZXF1ZXN0EhQKBXF1ZXJ5GAEgASgJUgVxdWVyeRIbCglwYWdlX3NpemUYAi'
    'ABKAVSCHBhZ2VTaXplEh0KCnBhZ2VfdG9rZW4YAyABKAlSCXBhZ2VUb2tlbg==');

@$core.Deprecated('Use listNodesResponseDescriptor instead')
const ListNodesResponse$json = {
  '1': 'ListNodesResponse',
  '2': [
    {
      '1': 'data',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.deliverability.v1.MTANode',
      '10': 'data'
    },
    {'1': 'next_page_token', '3': 2, '4': 1, '5': 9, '10': 'nextPageToken'},
  ],
};

/// Descriptor for `ListNodesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listNodesResponseDescriptor = $convert.base64Decode(
    'ChFMaXN0Tm9kZXNSZXNwb25zZRIuCgRkYXRhGAEgAygLMhouZGVsaXZlcmFiaWxpdHkudjEuTV'
    'RBTm9kZVIEZGF0YRImCg9uZXh0X3BhZ2VfdG9rZW4YAiABKAlSDW5leHRQYWdlVG9rZW4=');

@$core.Deprecated('Use nodeHeartbeatRequestDescriptor instead')
const NodeHeartbeatRequest$json = {
  '1': 'NodeHeartbeatRequest',
  '2': [
    {'1': 'node_id', '3': 1, '4': 1, '5': 9, '10': 'nodeId'},
    {
      '1': 'stats',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Struct',
      '10': 'stats'
    },
  ],
};

/// Descriptor for `NodeHeartbeatRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List nodeHeartbeatRequestDescriptor = $convert.base64Decode(
    'ChROb2RlSGVhcnRiZWF0UmVxdWVzdBIXCgdub2RlX2lkGAEgASgJUgZub2RlSWQSLQoFc3RhdH'
    'MYAiABKAsyFy5nb29nbGUucHJvdG9idWYuU3RydWN0UgVzdGF0cw==');

@$core.Deprecated('Use nodeHeartbeatResponseDescriptor instead')
const NodeHeartbeatResponse$json = {
  '1': 'NodeHeartbeatResponse',
  '2': [
    {
      '1': 'server_time',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'serverTime'
    },
    {
      '1': 'pending_commands',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.google.protobuf.Struct',
      '10': 'pendingCommands'
    },
  ],
};

/// Descriptor for `NodeHeartbeatResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List nodeHeartbeatResponseDescriptor = $convert.base64Decode(
    'ChVOb2RlSGVhcnRiZWF0UmVzcG9uc2USOwoLc2VydmVyX3RpbWUYASABKAsyGi5nb29nbGUucH'
    'JvdG9idWYuVGltZXN0YW1wUgpzZXJ2ZXJUaW1lEkIKEHBlbmRpbmdfY29tbWFuZHMYAiADKAsy'
    'Fy5nb29nbGUucHJvdG9idWYuU3RydWN0Ug9wZW5kaW5nQ29tbWFuZHM=');

@$core.Deprecated('Use pauseDomainRequestDescriptor instead')
const PauseDomainRequest$json = {
  '1': 'PauseDomainRequest',
  '2': [
    {'1': 'domain_id', '3': 1, '4': 1, '5': 9, '10': 'domainId'},
    {'1': 'reason', '3': 2, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `PauseDomainRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pauseDomainRequestDescriptor = $convert.base64Decode(
    'ChJQYXVzZURvbWFpblJlcXVlc3QSGwoJZG9tYWluX2lkGAEgASgJUghkb21haW5JZBIWCgZyZW'
    'Fzb24YAiABKAlSBnJlYXNvbg==');

@$core.Deprecated('Use pauseDomainResponseDescriptor instead')
const PauseDomainResponse$json = {
  '1': 'PauseDomainResponse',
  '2': [
    {
      '1': 'data',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.deliverability.v1.SendingDomain',
      '10': 'data'
    },
  ],
};

/// Descriptor for `PauseDomainResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pauseDomainResponseDescriptor = $convert.base64Decode(
    'ChNQYXVzZURvbWFpblJlc3BvbnNlEjQKBGRhdGEYASABKAsyIC5kZWxpdmVyYWJpbGl0eS52MS'
    '5TZW5kaW5nRG9tYWluUgRkYXRh');

@$core.Deprecated('Use resumeDomainRequestDescriptor instead')
const ResumeDomainRequest$json = {
  '1': 'ResumeDomainRequest',
  '2': [
    {'1': 'domain_id', '3': 1, '4': 1, '5': 9, '10': 'domainId'},
  ],
};

/// Descriptor for `ResumeDomainRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List resumeDomainRequestDescriptor =
    $convert.base64Decode(
        'ChNSZXN1bWVEb21haW5SZXF1ZXN0EhsKCWRvbWFpbl9pZBgBIAEoCVIIZG9tYWluSWQ=');

@$core.Deprecated('Use resumeDomainResponseDescriptor instead')
const ResumeDomainResponse$json = {
  '1': 'ResumeDomainResponse',
  '2': [
    {
      '1': 'data',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.deliverability.v1.SendingDomain',
      '10': 'data'
    },
  ],
};

/// Descriptor for `ResumeDomainResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List resumeDomainResponseDescriptor = $convert.base64Decode(
    'ChRSZXN1bWVEb21haW5SZXNwb25zZRI0CgRkYXRhGAEgASgLMiAuZGVsaXZlcmFiaWxpdHkudj'
    'EuU2VuZGluZ0RvbWFpblIEZGF0YQ==');

@$core.Deprecated('Use pausePoolRequestDescriptor instead')
const PausePoolRequest$json = {
  '1': 'PausePoolRequest',
  '2': [
    {'1': 'pool_id', '3': 1, '4': 1, '5': 9, '10': 'poolId'},
    {'1': 'reason', '3': 2, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `PausePoolRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pausePoolRequestDescriptor = $convert.base64Decode(
    'ChBQYXVzZVBvb2xSZXF1ZXN0EhcKB3Bvb2xfaWQYASABKAlSBnBvb2xJZBIWCgZyZWFzb24YAi'
    'ABKAlSBnJlYXNvbg==');

@$core.Deprecated('Use pausePoolResponseDescriptor instead')
const PausePoolResponse$json = {
  '1': 'PausePoolResponse',
  '2': [
    {
      '1': 'data',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.deliverability.v1.IPPool',
      '10': 'data'
    },
  ],
};

/// Descriptor for `PausePoolResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pausePoolResponseDescriptor = $convert.base64Decode(
    'ChFQYXVzZVBvb2xSZXNwb25zZRItCgRkYXRhGAEgASgLMhkuZGVsaXZlcmFiaWxpdHkudjEuSV'
    'BQb29sUgRkYXRh');

@$core.Deprecated('Use resumePoolRequestDescriptor instead')
const ResumePoolRequest$json = {
  '1': 'ResumePoolRequest',
  '2': [
    {'1': 'pool_id', '3': 1, '4': 1, '5': 9, '10': 'poolId'},
  ],
};

/// Descriptor for `ResumePoolRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List resumePoolRequestDescriptor = $convert.base64Decode(
    'ChFSZXN1bWVQb29sUmVxdWVzdBIXCgdwb29sX2lkGAEgASgJUgZwb29sSWQ=');

@$core.Deprecated('Use resumePoolResponseDescriptor instead')
const ResumePoolResponse$json = {
  '1': 'ResumePoolResponse',
  '2': [
    {
      '1': 'data',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.deliverability.v1.IPPool',
      '10': 'data'
    },
  ],
};

/// Descriptor for `ResumePoolResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List resumePoolResponseDescriptor = $convert.base64Decode(
    'ChJSZXN1bWVQb29sUmVzcG9uc2USLQoEZGF0YRgBIAEoCzIZLmRlbGl2ZXJhYmlsaXR5LnYxLk'
    'lQUG9vbFIEZGF0YQ==');

@$core.Deprecated('Use checkSuppressionRequestDescriptor instead')
const CheckSuppressionRequest$json = {
  '1': 'CheckSuppressionRequest',
  '2': [
    {'1': 'email', '3': 1, '4': 1, '5': 9, '10': 'email'},
  ],
};

/// Descriptor for `CheckSuppressionRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List checkSuppressionRequestDescriptor =
    $convert.base64Decode(
        'ChdDaGVja1N1cHByZXNzaW9uUmVxdWVzdBIUCgVlbWFpbBgBIAEoCVIFZW1haWw=');

@$core.Deprecated('Use checkSuppressionResponseDescriptor instead')
const CheckSuppressionResponse$json = {
  '1': 'CheckSuppressionResponse',
  '2': [
    {'1': 'suppressed', '3': 1, '4': 1, '5': 8, '10': 'suppressed'},
    {'1': 'reason', '3': 2, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `CheckSuppressionResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List checkSuppressionResponseDescriptor =
    $convert.base64Decode(
        'ChhDaGVja1N1cHByZXNzaW9uUmVzcG9uc2USHgoKc3VwcHJlc3NlZBgBIAEoCFIKc3VwcHJlc3'
        'NlZBIWCgZyZWFzb24YAiABKAlSBnJlYXNvbg==');

@$core.Deprecated('Use getDomainHealthRequestDescriptor instead')
const GetDomainHealthRequest$json = {
  '1': 'GetDomainHealthRequest',
  '2': [
    {'1': 'domain_id', '3': 1, '4': 1, '5': 9, '10': 'domainId'},
  ],
};

/// Descriptor for `GetDomainHealthRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getDomainHealthRequestDescriptor =
    $convert.base64Decode(
        'ChZHZXREb21haW5IZWFsdGhSZXF1ZXN0EhsKCWRvbWFpbl9pZBgBIAEoCVIIZG9tYWluSWQ=');

@$core.Deprecated('Use getDomainHealthResponseDescriptor instead')
const GetDomainHealthResponse$json = {
  '1': 'GetDomainHealthResponse',
  '2': [
    {
      '1': 'domain',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.deliverability.v1.SendingDomain',
      '10': 'domain'
    },
    {
      '1': 'reputation',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.deliverability.v1.ReputationSnapshot',
      '10': 'reputation'
    },
    {
      '1': 'dkim_keys',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.deliverability.v1.DKIMKey',
      '10': 'dkimKeys'
    },
    {'1': 'spf_valid', '3': 4, '4': 1, '5': 8, '10': 'spfValid'},
    {'1': 'dmarc_valid', '3': 5, '4': 1, '5': 8, '10': 'dmarcValid'},
    {'1': 'warnings', '3': 6, '4': 3, '5': 9, '10': 'warnings'},
  ],
};

/// Descriptor for `GetDomainHealthResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getDomainHealthResponseDescriptor = $convert.base64Decode(
    'ChdHZXREb21haW5IZWFsdGhSZXNwb25zZRI4CgZkb21haW4YASABKAsyIC5kZWxpdmVyYWJpbG'
    'l0eS52MS5TZW5kaW5nRG9tYWluUgZkb21haW4SRQoKcmVwdXRhdGlvbhgCIAEoCzIlLmRlbGl2'
    'ZXJhYmlsaXR5LnYxLlJlcHV0YXRpb25TbmFwc2hvdFIKcmVwdXRhdGlvbhI3Cglka2ltX2tleX'
    'MYAyADKAsyGi5kZWxpdmVyYWJpbGl0eS52MS5ES0lNS2V5Ughka2ltS2V5cxIbCglzcGZfdmFs'
    'aWQYBCABKAhSCHNwZlZhbGlkEh8KC2RtYXJjX3ZhbGlkGAUgASgIUgpkbWFyY1ZhbGlkEhoKCH'
    'dhcm5pbmdzGAYgAygJUgh3YXJuaW5ncw==');

@$core.Deprecated('Use getSystemHealthRequestDescriptor instead')
const GetSystemHealthRequest$json = {
  '1': 'GetSystemHealthRequest',
};

/// Descriptor for `GetSystemHealthRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSystemHealthRequestDescriptor =
    $convert.base64Decode('ChZHZXRTeXN0ZW1IZWFsdGhSZXF1ZXN0');

@$core.Deprecated('Use getSystemHealthResponseDescriptor instead')
const GetSystemHealthResponse$json = {
  '1': 'GetSystemHealthResponse',
  '2': [
    {'1': 'total_domains', '3': 1, '4': 1, '5': 5, '10': 'totalDomains'},
    {'1': 'active_domains', '3': 2, '4': 1, '5': 5, '10': 'activeDomains'},
    {
      '1': 'suspended_domains',
      '3': 3,
      '4': 1,
      '5': 5,
      '10': 'suspendedDomains'
    },
    {'1': 'total_mta_nodes', '3': 4, '4': 1, '5': 5, '10': 'totalMtaNodes'},
    {'1': 'healthy_mta_nodes', '3': 5, '4': 1, '5': 5, '10': 'healthyMtaNodes'},
    {
      '1': 'total_ip_addresses',
      '3': 6,
      '4': 1,
      '5': 5,
      '10': 'totalIpAddresses'
    },
    {
      '1': 'warming_ip_addresses',
      '3': 7,
      '4': 1,
      '5': 5,
      '10': 'warmingIpAddresses'
    },
    {'1': 'active_policies', '3': 8, '4': 1, '5': 5, '10': 'activePolicies'},
    {'1': 'alerts', '3': 9, '4': 3, '5': 9, '10': 'alerts'},
  ],
};

/// Descriptor for `GetSystemHealthResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSystemHealthResponseDescriptor = $convert.base64Decode(
    'ChdHZXRTeXN0ZW1IZWFsdGhSZXNwb25zZRIjCg10b3RhbF9kb21haW5zGAEgASgFUgx0b3RhbE'
    'RvbWFpbnMSJQoOYWN0aXZlX2RvbWFpbnMYAiABKAVSDWFjdGl2ZURvbWFpbnMSKwoRc3VzcGVu'
    'ZGVkX2RvbWFpbnMYAyABKAVSEHN1c3BlbmRlZERvbWFpbnMSJgoPdG90YWxfbXRhX25vZGVzGA'
    'QgASgFUg10b3RhbE10YU5vZGVzEioKEWhlYWx0aHlfbXRhX25vZGVzGAUgASgFUg9oZWFsdGh5'
    'TXRhTm9kZXMSLAoSdG90YWxfaXBfYWRkcmVzc2VzGAYgASgFUhB0b3RhbElwQWRkcmVzc2VzEj'
    'AKFHdhcm1pbmdfaXBfYWRkcmVzc2VzGAcgASgFUhJ3YXJtaW5nSXBBZGRyZXNzZXMSJwoPYWN0'
    'aXZlX3BvbGljaWVzGAggASgFUg5hY3RpdmVQb2xpY2llcxIWCgZhbGVydHMYCSADKAlSBmFsZX'
    'J0cw==');

@$core.Deprecated('Use policyCheckRequestDescriptor instead')
const PolicyCheckRequest$json = {
  '1': 'PolicyCheckRequest',
  '2': [
    {'1': 'sender', '3': 1, '4': 1, '5': 9, '10': 'sender'},
    {'1': 'recipient', '3': 2, '4': 1, '5': 9, '10': 'recipient'},
    {'1': 'client_address', '3': 3, '4': 1, '5': 9, '10': 'clientAddress'},
    {'1': 'sasl_username', '3': 4, '4': 1, '5': 9, '10': 'saslUsername'},
    {'1': 'queue_id', '3': 5, '4': 1, '5': 9, '10': 'queueId'},
  ],
};

/// Descriptor for `PolicyCheckRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List policyCheckRequestDescriptor = $convert.base64Decode(
    'ChJQb2xpY3lDaGVja1JlcXVlc3QSFgoGc2VuZGVyGAEgASgJUgZzZW5kZXISHAoJcmVjaXBpZW'
    '50GAIgASgJUglyZWNpcGllbnQSJQoOY2xpZW50X2FkZHJlc3MYAyABKAlSDWNsaWVudEFkZHJl'
    'c3MSIwoNc2FzbF91c2VybmFtZRgEIAEoCVIMc2FzbFVzZXJuYW1lEhkKCHF1ZXVlX2lkGAUgAS'
    'gJUgdxdWV1ZUlk');

@$core.Deprecated('Use policyCheckResponseDescriptor instead')
const PolicyCheckResponse$json = {
  '1': 'PolicyCheckResponse',
  '2': [
    {'1': 'action', '3': 1, '4': 1, '5': 9, '10': 'action'},
    {'1': 'reason', '3': 2, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `PolicyCheckResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List policyCheckResponseDescriptor = $convert.base64Decode(
    'ChNQb2xpY3lDaGVja1Jlc3BvbnNlEhYKBmFjdGlvbhgBIAEoCVIGYWN0aW9uEhYKBnJlYXNvbh'
    'gCIAEoCVIGcmVhc29u');

@$core.Deprecated('Use reportDeliveryRequestDescriptor instead')
const ReportDeliveryRequest$json = {
  '1': 'ReportDeliveryRequest',
  '2': [
    {
      '1': 'events',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.deliverability.v1.DeliveryEvent',
      '10': 'events'
    },
  ],
};

/// Descriptor for `ReportDeliveryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List reportDeliveryRequestDescriptor = $convert.base64Decode(
    'ChVSZXBvcnREZWxpdmVyeVJlcXVlc3QSOAoGZXZlbnRzGAEgAygLMiAuZGVsaXZlcmFiaWxpdH'
    'kudjEuRGVsaXZlcnlFdmVudFIGZXZlbnRz');

@$core.Deprecated('Use reportDeliveryResponseDescriptor instead')
const ReportDeliveryResponse$json = {
  '1': 'ReportDeliveryResponse',
  '2': [
    {'1': 'accepted', '3': 1, '4': 1, '5': 5, '10': 'accepted'},
  ],
};

/// Descriptor for `ReportDeliveryResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List reportDeliveryResponseDescriptor =
    $convert.base64Decode(
        'ChZSZXBvcnREZWxpdmVyeVJlc3BvbnNlEhoKCGFjY2VwdGVkGAEgASgFUghhY2NlcHRlZA==');

@$core.Deprecated('Use getRoutingRequestDescriptor instead')
const GetRoutingRequest$json = {
  '1': 'GetRoutingRequest',
  '2': [
    {'1': 'sender_domain', '3': 1, '4': 1, '5': 9, '10': 'senderDomain'},
    {'1': 'recipient_domain', '3': 2, '4': 1, '5': 9, '10': 'recipientDomain'},
  ],
};

/// Descriptor for `GetRoutingRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getRoutingRequestDescriptor = $convert.base64Decode(
    'ChFHZXRSb3V0aW5nUmVxdWVzdBIjCg1zZW5kZXJfZG9tYWluGAEgASgJUgxzZW5kZXJEb21haW'
    '4SKQoQcmVjaXBpZW50X2RvbWFpbhgCIAEoCVIPcmVjaXBpZW50RG9tYWlu');

@$core.Deprecated('Use getRoutingResponseDescriptor instead')
const GetRoutingResponse$json = {
  '1': 'GetRoutingResponse',
  '2': [
    {'1': 'transport', '3': 1, '4': 1, '5': 9, '10': 'transport'},
    {'1': 'pool_id', '3': 2, '4': 1, '5': 9, '10': 'poolId'},
  ],
};

/// Descriptor for `GetRoutingResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getRoutingResponseDescriptor = $convert.base64Decode(
    'ChJHZXRSb3V0aW5nUmVzcG9uc2USHAoJdHJhbnNwb3J0GAEgASgJUgl0cmFuc3BvcnQSFwoHcG'
    '9vbF9pZBgCIAEoCVIGcG9vbElk');

@$core.Deprecated('Use agentCommandDescriptor instead')
const AgentCommand$json = {
  '1': 'AgentCommand',
  '2': [
    {'1': 'type', '3': 1, '4': 1, '5': 9, '10': 'type'},
    {
      '1': 'params',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Struct',
      '10': 'params'
    },
  ],
};

/// Descriptor for `AgentCommand`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List agentCommandDescriptor = $convert.base64Decode(
    'CgxBZ2VudENvbW1hbmQSEgoEdHlwZRgBIAEoCVIEdHlwZRIvCgZwYXJhbXMYAiABKAsyFy5nb2'
    '9nbGUucHJvdG9idWYuU3RydWN0UgZwYXJhbXM=');

const $core.Map<$core.String, $core.dynamic> DeliverabilityServiceBase$json = {
  '1': 'DeliverabilityService',
  '2': [
    {
      '1': 'CreateDomain',
      '2': '.deliverability.v1.CreateDomainRequest',
      '3': '.deliverability.v1.CreateDomainResponse'
    },
    {
      '1': 'GetDomain',
      '2': '.deliverability.v1.GetDomainRequest',
      '3': '.deliverability.v1.GetDomainResponse'
    },
    {
      '1': 'ListDomains',
      '2': '.deliverability.v1.ListDomainsRequest',
      '3': '.deliverability.v1.ListDomainsResponse'
    },
    {
      '1': 'VerifyDomain',
      '2': '.deliverability.v1.VerifyDomainRequest',
      '3': '.deliverability.v1.VerifyDomainResponse'
    },
    {
      '1': 'DeleteDomain',
      '2': '.deliverability.v1.DeleteDomainRequest',
      '3': '.deliverability.v1.DeleteDomainResponse'
    },
    {
      '1': 'RotateDKIM',
      '2': '.deliverability.v1.RotateDKIMRequest',
      '3': '.deliverability.v1.RotateDKIMResponse'
    },
    {
      '1': 'ListDKIMKeys',
      '2': '.deliverability.v1.ListDKIMKeysRequest',
      '3': '.deliverability.v1.ListDKIMKeysResponse'
    },
    {
      '1': 'CreateIPPool',
      '2': '.deliverability.v1.CreateIPPoolRequest',
      '3': '.deliverability.v1.CreateIPPoolResponse'
    },
    {
      '1': 'GetIPPool',
      '2': '.deliverability.v1.GetIPPoolRequest',
      '3': '.deliverability.v1.GetIPPoolResponse'
    },
    {
      '1': 'ListIPPools',
      '2': '.deliverability.v1.ListIPPoolsRequest',
      '3': '.deliverability.v1.ListIPPoolsResponse'
    },
    {
      '1': 'AddIPToPool',
      '2': '.deliverability.v1.AddIPToPoolRequest',
      '3': '.deliverability.v1.AddIPToPoolResponse'
    },
    {
      '1': 'RemoveIPFromPool',
      '2': '.deliverability.v1.RemoveIPFromPoolRequest',
      '3': '.deliverability.v1.RemoveIPFromPoolResponse'
    },
    {
      '1': 'CreateWarmupPlan',
      '2': '.deliverability.v1.CreateWarmupPlanRequest',
      '3': '.deliverability.v1.CreateWarmupPlanResponse'
    },
    {
      '1': 'GetWarmupPlan',
      '2': '.deliverability.v1.GetWarmupPlanRequest',
      '3': '.deliverability.v1.GetWarmupPlanResponse'
    },
    {
      '1': 'PauseWarmup',
      '2': '.deliverability.v1.PauseWarmupRequest',
      '3': '.deliverability.v1.PauseWarmupResponse'
    },
    {
      '1': 'ResumeWarmup',
      '2': '.deliverability.v1.ResumeWarmupRequest',
      '3': '.deliverability.v1.ResumeWarmupResponse'
    },
    {
      '1': 'CreatePolicy',
      '2': '.deliverability.v1.CreatePolicyRequest',
      '3': '.deliverability.v1.CreatePolicyResponse'
    },
    {
      '1': 'UpdatePolicy',
      '2': '.deliverability.v1.UpdatePolicyRequest',
      '3': '.deliverability.v1.UpdatePolicyResponse'
    },
    {
      '1': 'ListPolicies',
      '2': '.deliverability.v1.ListPoliciesRequest',
      '3': '.deliverability.v1.ListPoliciesResponse'
    },
    {
      '1': 'DeletePolicy',
      '2': '.deliverability.v1.DeletePolicyRequest',
      '3': '.deliverability.v1.DeletePolicyResponse'
    },
    {
      '1': 'GetReputation',
      '2': '.deliverability.v1.GetReputationRequest',
      '3': '.deliverability.v1.GetReputationResponse'
    },
    {
      '1': 'GetReputationHistory',
      '2': '.deliverability.v1.GetReputationHistoryRequest',
      '3': '.deliverability.v1.GetReputationHistoryResponse'
    },
    {
      '1': 'RegisterNode',
      '2': '.deliverability.v1.RegisterNodeRequest',
      '3': '.deliverability.v1.RegisterNodeResponse'
    },
    {
      '1': 'ListNodes',
      '2': '.deliverability.v1.ListNodesRequest',
      '3': '.deliverability.v1.ListNodesResponse'
    },
    {
      '1': 'NodeHeartbeat',
      '2': '.deliverability.v1.NodeHeartbeatRequest',
      '3': '.deliverability.v1.NodeHeartbeatResponse'
    },
    {
      '1': 'PauseDomain',
      '2': '.deliverability.v1.PauseDomainRequest',
      '3': '.deliverability.v1.PauseDomainResponse'
    },
    {
      '1': 'ResumeDomain',
      '2': '.deliverability.v1.ResumeDomainRequest',
      '3': '.deliverability.v1.ResumeDomainResponse'
    },
    {
      '1': 'PausePool',
      '2': '.deliverability.v1.PausePoolRequest',
      '3': '.deliverability.v1.PausePoolResponse'
    },
    {
      '1': 'ResumePool',
      '2': '.deliverability.v1.ResumePoolRequest',
      '3': '.deliverability.v1.ResumePoolResponse'
    },
    {
      '1': 'CheckSuppression',
      '2': '.deliverability.v1.CheckSuppressionRequest',
      '3': '.deliverability.v1.CheckSuppressionResponse'
    },
    {
      '1': 'GetDomainHealth',
      '2': '.deliverability.v1.GetDomainHealthRequest',
      '3': '.deliverability.v1.GetDomainHealthResponse'
    },
    {
      '1': 'GetSystemHealth',
      '2': '.deliverability.v1.GetSystemHealthRequest',
      '3': '.deliverability.v1.GetSystemHealthResponse'
    },
  ],
};

@$core.Deprecated('Use deliverabilityServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    DeliverabilityServiceBase$messageJson = {
  '.deliverability.v1.CreateDomainRequest': CreateDomainRequest$json,
  '.google.protobuf.Struct': $1.Struct$json,
  '.google.protobuf.Struct.FieldsEntry': $1.Struct_FieldsEntry$json,
  '.google.protobuf.Value': $1.Value$json,
  '.google.protobuf.ListValue': $1.ListValue$json,
  '.deliverability.v1.CreateDomainResponse': CreateDomainResponse$json,
  '.deliverability.v1.SendingDomain': SendingDomain$json,
  '.google.protobuf.Timestamp': $0.Timestamp$json,
  '.deliverability.v1.GetDomainRequest': GetDomainRequest$json,
  '.deliverability.v1.GetDomainResponse': GetDomainResponse$json,
  '.deliverability.v1.ListDomainsRequest': ListDomainsRequest$json,
  '.deliverability.v1.ListDomainsResponse': ListDomainsResponse$json,
  '.deliverability.v1.VerifyDomainRequest': VerifyDomainRequest$json,
  '.deliverability.v1.VerifyDomainResponse': VerifyDomainResponse$json,
  '.deliverability.v1.DeleteDomainRequest': DeleteDomainRequest$json,
  '.deliverability.v1.DeleteDomainResponse': DeleteDomainResponse$json,
  '.deliverability.v1.RotateDKIMRequest': RotateDKIMRequest$json,
  '.deliverability.v1.RotateDKIMResponse': RotateDKIMResponse$json,
  '.deliverability.v1.DKIMKey': DKIMKey$json,
  '.deliverability.v1.ListDKIMKeysRequest': ListDKIMKeysRequest$json,
  '.deliverability.v1.ListDKIMKeysResponse': ListDKIMKeysResponse$json,
  '.deliverability.v1.CreateIPPoolRequest': CreateIPPoolRequest$json,
  '.deliverability.v1.CreateIPPoolResponse': CreateIPPoolResponse$json,
  '.deliverability.v1.IPPool': IPPool$json,
  '.deliverability.v1.IPAddress': IPAddress$json,
  '.deliverability.v1.GetIPPoolRequest': GetIPPoolRequest$json,
  '.deliverability.v1.GetIPPoolResponse': GetIPPoolResponse$json,
  '.deliverability.v1.ListIPPoolsRequest': ListIPPoolsRequest$json,
  '.deliverability.v1.ListIPPoolsResponse': ListIPPoolsResponse$json,
  '.deliverability.v1.AddIPToPoolRequest': AddIPToPoolRequest$json,
  '.deliverability.v1.AddIPToPoolResponse': AddIPToPoolResponse$json,
  '.deliverability.v1.RemoveIPFromPoolRequest': RemoveIPFromPoolRequest$json,
  '.deliverability.v1.RemoveIPFromPoolResponse': RemoveIPFromPoolResponse$json,
  '.deliverability.v1.CreateWarmupPlanRequest': CreateWarmupPlanRequest$json,
  '.deliverability.v1.CreateWarmupPlanResponse': CreateWarmupPlanResponse$json,
  '.deliverability.v1.WarmupPlan': WarmupPlan$json,
  '.deliverability.v1.GetWarmupPlanRequest': GetWarmupPlanRequest$json,
  '.deliverability.v1.GetWarmupPlanResponse': GetWarmupPlanResponse$json,
  '.deliverability.v1.PauseWarmupRequest': PauseWarmupRequest$json,
  '.deliverability.v1.PauseWarmupResponse': PauseWarmupResponse$json,
  '.deliverability.v1.ResumeWarmupRequest': ResumeWarmupRequest$json,
  '.deliverability.v1.ResumeWarmupResponse': ResumeWarmupResponse$json,
  '.deliverability.v1.CreatePolicyRequest': CreatePolicyRequest$json,
  '.deliverability.v1.CreatePolicyResponse': CreatePolicyResponse$json,
  '.deliverability.v1.Policy': Policy$json,
  '.deliverability.v1.UpdatePolicyRequest': UpdatePolicyRequest$json,
  '.deliverability.v1.UpdatePolicyResponse': UpdatePolicyResponse$json,
  '.deliverability.v1.ListPoliciesRequest': ListPoliciesRequest$json,
  '.deliverability.v1.ListPoliciesResponse': ListPoliciesResponse$json,
  '.deliverability.v1.DeletePolicyRequest': DeletePolicyRequest$json,
  '.deliverability.v1.DeletePolicyResponse': DeletePolicyResponse$json,
  '.deliverability.v1.GetReputationRequest': GetReputationRequest$json,
  '.deliverability.v1.GetReputationResponse': GetReputationResponse$json,
  '.deliverability.v1.ReputationSnapshot': ReputationSnapshot$json,
  '.deliverability.v1.GetReputationHistoryRequest':
      GetReputationHistoryRequest$json,
  '.deliverability.v1.GetReputationHistoryResponse':
      GetReputationHistoryResponse$json,
  '.deliverability.v1.RegisterNodeRequest': RegisterNodeRequest$json,
  '.deliverability.v1.RegisterNodeResponse': RegisterNodeResponse$json,
  '.deliverability.v1.MTANode': MTANode$json,
  '.deliverability.v1.ListNodesRequest': ListNodesRequest$json,
  '.deliverability.v1.ListNodesResponse': ListNodesResponse$json,
  '.deliverability.v1.NodeHeartbeatRequest': NodeHeartbeatRequest$json,
  '.deliverability.v1.NodeHeartbeatResponse': NodeHeartbeatResponse$json,
  '.deliverability.v1.PauseDomainRequest': PauseDomainRequest$json,
  '.deliverability.v1.PauseDomainResponse': PauseDomainResponse$json,
  '.deliverability.v1.ResumeDomainRequest': ResumeDomainRequest$json,
  '.deliverability.v1.ResumeDomainResponse': ResumeDomainResponse$json,
  '.deliverability.v1.PausePoolRequest': PausePoolRequest$json,
  '.deliverability.v1.PausePoolResponse': PausePoolResponse$json,
  '.deliverability.v1.ResumePoolRequest': ResumePoolRequest$json,
  '.deliverability.v1.ResumePoolResponse': ResumePoolResponse$json,
  '.deliverability.v1.CheckSuppressionRequest': CheckSuppressionRequest$json,
  '.deliverability.v1.CheckSuppressionResponse': CheckSuppressionResponse$json,
  '.deliverability.v1.GetDomainHealthRequest': GetDomainHealthRequest$json,
  '.deliverability.v1.GetDomainHealthResponse': GetDomainHealthResponse$json,
  '.deliverability.v1.GetSystemHealthRequest': GetSystemHealthRequest$json,
  '.deliverability.v1.GetSystemHealthResponse': GetSystemHealthResponse$json,
};

/// Descriptor for `DeliverabilityService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List deliverabilityServiceDescriptor = $convert.base64Decode(
    'ChVEZWxpdmVyYWJpbGl0eVNlcnZpY2USXwoMQ3JlYXRlRG9tYWluEiYuZGVsaXZlcmFiaWxpdH'
    'kudjEuQ3JlYXRlRG9tYWluUmVxdWVzdBonLmRlbGl2ZXJhYmlsaXR5LnYxLkNyZWF0ZURvbWFp'
    'blJlc3BvbnNlElYKCUdldERvbWFpbhIjLmRlbGl2ZXJhYmlsaXR5LnYxLkdldERvbWFpblJlcX'
    'Vlc3QaJC5kZWxpdmVyYWJpbGl0eS52MS5HZXREb21haW5SZXNwb25zZRJcCgtMaXN0RG9tYWlu'
    'cxIlLmRlbGl2ZXJhYmlsaXR5LnYxLkxpc3REb21haW5zUmVxdWVzdBomLmRlbGl2ZXJhYmlsaX'
    'R5LnYxLkxpc3REb21haW5zUmVzcG9uc2USXwoMVmVyaWZ5RG9tYWluEiYuZGVsaXZlcmFiaWxp'
    'dHkudjEuVmVyaWZ5RG9tYWluUmVxdWVzdBonLmRlbGl2ZXJhYmlsaXR5LnYxLlZlcmlmeURvbW'
    'FpblJlc3BvbnNlEl8KDERlbGV0ZURvbWFpbhImLmRlbGl2ZXJhYmlsaXR5LnYxLkRlbGV0ZURv'
    'bWFpblJlcXVlc3QaJy5kZWxpdmVyYWJpbGl0eS52MS5EZWxldGVEb21haW5SZXNwb25zZRJZCg'
    'pSb3RhdGVES0lNEiQuZGVsaXZlcmFiaWxpdHkudjEuUm90YXRlREtJTVJlcXVlc3QaJS5kZWxp'
    'dmVyYWJpbGl0eS52MS5Sb3RhdGVES0lNUmVzcG9uc2USXwoMTGlzdERLSU1LZXlzEiYuZGVsaX'
    'ZlcmFiaWxpdHkudjEuTGlzdERLSU1LZXlzUmVxdWVzdBonLmRlbGl2ZXJhYmlsaXR5LnYxLkxp'
    'c3RES0lNS2V5c1Jlc3BvbnNlEl8KDENyZWF0ZUlQUG9vbBImLmRlbGl2ZXJhYmlsaXR5LnYxLk'
    'NyZWF0ZUlQUG9vbFJlcXVlc3QaJy5kZWxpdmVyYWJpbGl0eS52MS5DcmVhdGVJUFBvb2xSZXNw'
    'b25zZRJWCglHZXRJUFBvb2wSIy5kZWxpdmVyYWJpbGl0eS52MS5HZXRJUFBvb2xSZXF1ZXN0Gi'
    'QuZGVsaXZlcmFiaWxpdHkudjEuR2V0SVBQb29sUmVzcG9uc2USXAoLTGlzdElQUG9vbHMSJS5k'
    'ZWxpdmVyYWJpbGl0eS52MS5MaXN0SVBQb29sc1JlcXVlc3QaJi5kZWxpdmVyYWJpbGl0eS52MS'
    '5MaXN0SVBQb29sc1Jlc3BvbnNlElwKC0FkZElQVG9Qb29sEiUuZGVsaXZlcmFiaWxpdHkudjEu'
    'QWRkSVBUb1Bvb2xSZXF1ZXN0GiYuZGVsaXZlcmFiaWxpdHkudjEuQWRkSVBUb1Bvb2xSZXNwb2'
    '5zZRJrChBSZW1vdmVJUEZyb21Qb29sEiouZGVsaXZlcmFiaWxpdHkudjEuUmVtb3ZlSVBGcm9t'
    'UG9vbFJlcXVlc3QaKy5kZWxpdmVyYWJpbGl0eS52MS5SZW1vdmVJUEZyb21Qb29sUmVzcG9uc2'
    'USawoQQ3JlYXRlV2FybXVwUGxhbhIqLmRlbGl2ZXJhYmlsaXR5LnYxLkNyZWF0ZVdhcm11cFBs'
    'YW5SZXF1ZXN0GisuZGVsaXZlcmFiaWxpdHkudjEuQ3JlYXRlV2FybXVwUGxhblJlc3BvbnNlEm'
    'IKDUdldFdhcm11cFBsYW4SJy5kZWxpdmVyYWJpbGl0eS52MS5HZXRXYXJtdXBQbGFuUmVxdWVz'
    'dBooLmRlbGl2ZXJhYmlsaXR5LnYxLkdldFdhcm11cFBsYW5SZXNwb25zZRJcCgtQYXVzZVdhcm'
    '11cBIlLmRlbGl2ZXJhYmlsaXR5LnYxLlBhdXNlV2FybXVwUmVxdWVzdBomLmRlbGl2ZXJhYmls'
    'aXR5LnYxLlBhdXNlV2FybXVwUmVzcG9uc2USXwoMUmVzdW1lV2FybXVwEiYuZGVsaXZlcmFiaW'
    'xpdHkudjEuUmVzdW1lV2FybXVwUmVxdWVzdBonLmRlbGl2ZXJhYmlsaXR5LnYxLlJlc3VtZVdh'
    'cm11cFJlc3BvbnNlEl8KDENyZWF0ZVBvbGljeRImLmRlbGl2ZXJhYmlsaXR5LnYxLkNyZWF0ZV'
    'BvbGljeVJlcXVlc3QaJy5kZWxpdmVyYWJpbGl0eS52MS5DcmVhdGVQb2xpY3lSZXNwb25zZRJf'
    'CgxVcGRhdGVQb2xpY3kSJi5kZWxpdmVyYWJpbGl0eS52MS5VcGRhdGVQb2xpY3lSZXF1ZXN0Gi'
    'cuZGVsaXZlcmFiaWxpdHkudjEuVXBkYXRlUG9saWN5UmVzcG9uc2USXwoMTGlzdFBvbGljaWVz'
    'EiYuZGVsaXZlcmFiaWxpdHkudjEuTGlzdFBvbGljaWVzUmVxdWVzdBonLmRlbGl2ZXJhYmlsaX'
    'R5LnYxLkxpc3RQb2xpY2llc1Jlc3BvbnNlEl8KDERlbGV0ZVBvbGljeRImLmRlbGl2ZXJhYmls'
    'aXR5LnYxLkRlbGV0ZVBvbGljeVJlcXVlc3QaJy5kZWxpdmVyYWJpbGl0eS52MS5EZWxldGVQb2'
    'xpY3lSZXNwb25zZRJiCg1HZXRSZXB1dGF0aW9uEicuZGVsaXZlcmFiaWxpdHkudjEuR2V0UmVw'
    'dXRhdGlvblJlcXVlc3QaKC5kZWxpdmVyYWJpbGl0eS52MS5HZXRSZXB1dGF0aW9uUmVzcG9uc2'
    'USdwoUR2V0UmVwdXRhdGlvbkhpc3RvcnkSLi5kZWxpdmVyYWJpbGl0eS52MS5HZXRSZXB1dGF0'
    'aW9uSGlzdG9yeVJlcXVlc3QaLy5kZWxpdmVyYWJpbGl0eS52MS5HZXRSZXB1dGF0aW9uSGlzdG'
    '9yeVJlc3BvbnNlEl8KDFJlZ2lzdGVyTm9kZRImLmRlbGl2ZXJhYmlsaXR5LnYxLlJlZ2lzdGVy'
    'Tm9kZVJlcXVlc3QaJy5kZWxpdmVyYWJpbGl0eS52MS5SZWdpc3Rlck5vZGVSZXNwb25zZRJWCg'
    'lMaXN0Tm9kZXMSIy5kZWxpdmVyYWJpbGl0eS52MS5MaXN0Tm9kZXNSZXF1ZXN0GiQuZGVsaXZl'
    'cmFiaWxpdHkudjEuTGlzdE5vZGVzUmVzcG9uc2USYgoNTm9kZUhlYXJ0YmVhdBInLmRlbGl2ZX'
    'JhYmlsaXR5LnYxLk5vZGVIZWFydGJlYXRSZXF1ZXN0GiguZGVsaXZlcmFiaWxpdHkudjEuTm9k'
    'ZUhlYXJ0YmVhdFJlc3BvbnNlElwKC1BhdXNlRG9tYWluEiUuZGVsaXZlcmFiaWxpdHkudjEuUG'
    'F1c2VEb21haW5SZXF1ZXN0GiYuZGVsaXZlcmFiaWxpdHkudjEuUGF1c2VEb21haW5SZXNwb25z'
    'ZRJfCgxSZXN1bWVEb21haW4SJi5kZWxpdmVyYWJpbGl0eS52MS5SZXN1bWVEb21haW5SZXF1ZX'
    'N0GicuZGVsaXZlcmFiaWxpdHkudjEuUmVzdW1lRG9tYWluUmVzcG9uc2USVgoJUGF1c2VQb29s'
    'EiMuZGVsaXZlcmFiaWxpdHkudjEuUGF1c2VQb29sUmVxdWVzdBokLmRlbGl2ZXJhYmlsaXR5Ln'
    'YxLlBhdXNlUG9vbFJlc3BvbnNlElkKClJlc3VtZVBvb2wSJC5kZWxpdmVyYWJpbGl0eS52MS5S'
    'ZXN1bWVQb29sUmVxdWVzdBolLmRlbGl2ZXJhYmlsaXR5LnYxLlJlc3VtZVBvb2xSZXNwb25zZR'
    'JrChBDaGVja1N1cHByZXNzaW9uEiouZGVsaXZlcmFiaWxpdHkudjEuQ2hlY2tTdXBwcmVzc2lv'
    'blJlcXVlc3QaKy5kZWxpdmVyYWJpbGl0eS52MS5DaGVja1N1cHByZXNzaW9uUmVzcG9uc2USaA'
    'oPR2V0RG9tYWluSGVhbHRoEikuZGVsaXZlcmFiaWxpdHkudjEuR2V0RG9tYWluSGVhbHRoUmVx'
    'dWVzdBoqLmRlbGl2ZXJhYmlsaXR5LnYxLkdldERvbWFpbkhlYWx0aFJlc3BvbnNlEmgKD0dldF'
    'N5c3RlbUhlYWx0aBIpLmRlbGl2ZXJhYmlsaXR5LnYxLkdldFN5c3RlbUhlYWx0aFJlcXVlc3Qa'
    'Ki5kZWxpdmVyYWJpbGl0eS52MS5HZXRTeXN0ZW1IZWFsdGhSZXNwb25zZQ==');

const $core.Map<$core.String, $core.dynamic> AgentServiceBase$json = {
  '1': 'AgentService',
  '2': [
    {
      '1': 'PolicyCheck',
      '2': '.deliverability.v1.PolicyCheckRequest',
      '3': '.deliverability.v1.PolicyCheckResponse'
    },
    {
      '1': 'ReportDelivery',
      '2': '.deliverability.v1.ReportDeliveryRequest',
      '3': '.deliverability.v1.ReportDeliveryResponse'
    },
    {
      '1': 'GetRouting',
      '2': '.deliverability.v1.GetRoutingRequest',
      '3': '.deliverability.v1.GetRoutingResponse'
    },
    {
      '1': 'Heartbeat',
      '2': '.deliverability.v1.NodeHeartbeatRequest',
      '3': '.deliverability.v1.NodeHeartbeatResponse'
    },
  ],
};

@$core.Deprecated('Use agentServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    AgentServiceBase$messageJson = {
  '.deliverability.v1.PolicyCheckRequest': PolicyCheckRequest$json,
  '.deliverability.v1.PolicyCheckResponse': PolicyCheckResponse$json,
  '.deliverability.v1.ReportDeliveryRequest': ReportDeliveryRequest$json,
  '.deliverability.v1.DeliveryEvent': DeliveryEvent$json,
  '.google.protobuf.Timestamp': $0.Timestamp$json,
  '.deliverability.v1.ReportDeliveryResponse': ReportDeliveryResponse$json,
  '.deliverability.v1.GetRoutingRequest': GetRoutingRequest$json,
  '.deliverability.v1.GetRoutingResponse': GetRoutingResponse$json,
  '.deliverability.v1.NodeHeartbeatRequest': NodeHeartbeatRequest$json,
  '.google.protobuf.Struct': $1.Struct$json,
  '.google.protobuf.Struct.FieldsEntry': $1.Struct_FieldsEntry$json,
  '.google.protobuf.Value': $1.Value$json,
  '.google.protobuf.ListValue': $1.ListValue$json,
  '.deliverability.v1.NodeHeartbeatResponse': NodeHeartbeatResponse$json,
};

/// Descriptor for `AgentService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List agentServiceDescriptor = $convert.base64Decode(
    'CgxBZ2VudFNlcnZpY2USXAoLUG9saWN5Q2hlY2sSJS5kZWxpdmVyYWJpbGl0eS52MS5Qb2xpY3'
    'lDaGVja1JlcXVlc3QaJi5kZWxpdmVyYWJpbGl0eS52MS5Qb2xpY3lDaGVja1Jlc3BvbnNlEmUK'
    'DlJlcG9ydERlbGl2ZXJ5EiguZGVsaXZlcmFiaWxpdHkudjEuUmVwb3J0RGVsaXZlcnlSZXF1ZX'
    'N0GikuZGVsaXZlcmFiaWxpdHkudjEuUmVwb3J0RGVsaXZlcnlSZXNwb25zZRJZCgpHZXRSb3V0'
    'aW5nEiQuZGVsaXZlcmFiaWxpdHkudjEuR2V0Um91dGluZ1JlcXVlc3QaJS5kZWxpdmVyYWJpbG'
    'l0eS52MS5HZXRSb3V0aW5nUmVzcG9uc2USXgoJSGVhcnRiZWF0EicuZGVsaXZlcmFiaWxpdHku'
    'djEuTm9kZUhlYXJ0YmVhdFJlcXVlc3QaKC5kZWxpdmVyYWJpbGl0eS52MS5Ob2RlSGVhcnRiZW'
    'F0UmVzcG9uc2U=');
