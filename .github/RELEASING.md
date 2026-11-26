# Publishing pwa_safe_area

## First release

1. Push the release commit to `main` and wait for CI. Check the package
   contents and licence with `flutter pub publish --dry-run` from the clean
   checkout.
2. Use the owner's pub.dev account to run `flutter pub publish`. Confirm the
   version on pub.dev before creating the tag. Trusted publishing can only be
   configured for a package that already exists.
3. On the [package admin page](https://pub.dev/packages/pwa_safe_area/admin),
   enable GitHub Actions publishing for `kuyazee/pwa_safe_area`. Set the tag
   pattern to `v{{version}}` and allow push events.
4. Create a GitHub Release with tag `vX.Y.Z` at the release commit. Check that
   the tag workflow runs CI and skips uploading the existing version.

## Later releases

Choose a version above the latest on pub.dev. Update `pubspec.yaml` and
`CHANGELOG.md`, run the contributor checks, and do a publish dry run.
Push the release commit to `main`, then create a GitHub Release with a new
`vX.Y.Z` tag.

The tag workflow verifies the commit on the supported Flutter SDKs, checks
the tag against the manifest, and skips an existing version. Verify the
workflow result and the version on pub.dev before announcing the release.
