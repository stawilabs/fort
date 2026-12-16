#!/usr/bin/env bash
# Keep the generated well-known types consistent with package:protobuf.
#
# protoc-gen-dart writes every WKT into the SDK (include_wkt). package:protobuf
# already owns them, and two copies of Timestamp/Struct/etc. cannot be assigned
# to each other. Keep only the descriptor set (buf/validate's generated code
# imports it) and export none of them.
set -euo pipefail
d=sdk/dart/deliverability/lib/src/google/protobuf
[ -d "$d" ] || exit 0
rm -f "$d"/timestamp.* "$d"/struct.* "$d"/duration.* "$d"/field_mask.* \
      "$d"/any.* "$d"/empty.* "$d"/wrappers.*
sed -i '/src\/google\/protobuf/d' sdk/dart/deliverability/lib/stawi_api_deliverability.dart
