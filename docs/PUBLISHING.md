# Publishing

This repository is not a Dart package at its root. `flutter pub publish` or
`dart pub publish` must run inside one of the two packages:

| Package | Directory | Publish with | Tag |
|---|---|---|---|
| `stawi_api_deliverability` | `sdk/dart/deliverability` | `make publish-sdk` | `dart/deliverability/v<version>` |
| `stawi_ui_fort` | `ui` | `make publish-ui` | `ui/fort/v<version>` |

Running `flutter pub publish` at the repository root fails with
`No pubspec.yaml file found` - that is expected; use the make targets.

## Automated publishing

The tags above trigger `.github/workflows/dart-publish.yaml` and
`.github/workflows/ui-publish.yaml`. pub.dev automated publishing must be
configured for each package name and tag pattern.

A brand-new package name cannot be created by automation: pub.dev answers
`Only users are allowed to upload new packages`. The first upload of a new
name has to be done by a user with a pub.dev account; later versions can use
the tag workflows.
