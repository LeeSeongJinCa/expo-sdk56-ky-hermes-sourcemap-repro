# Expo SDK 56 Android Hermes sourcemap repro

Minimal public reproduction for an Expo SDK 56 export failure when Android sourcemaps are enabled and `ky` is included in the bundle.

Related issue: https://github.com/expo/expo/issues/46628

## Summary

`expo export --platform android` succeeds without sourcemaps, but fails when `--dump-sourcemap` is added. The minimal trigger is a side-effect import of `ky` from `app/index.tsx`.

The failure happens after Android bundling, while Expo generates Hermes bytecode and composes the Metro sourcemap with the Hermes sourcemap.

## Reproduce

```sh
pnpm install
pnpm run repro:pass
pnpm run repro:fail
```

If your terminal only shows `Failed to generate Hermes bytecode` and hides the underlying
`TypeError`, run the stack-focused variant:

```sh
pnpm run repro:fail:stack
```

This captures full debug output to `repro-fail-debug.log`, prints the final stack,
and preserves the failing exit code.

For the raw Expo debug stream, run:

```sh
pnpm run repro:fail:debug
```

Expo's Metro reporter only prints the full stack for this path when `EXPO_DEBUG=1`.
The debug scripts also unset color-related env vars so progress rendering is less likely
to overwrite the final error in terminal output.

## Control: succeeds

```sh
NODE_ENV=production EXPO_NO_DOTENV=1 pnpm exec expo export --output-dir dist --dump-assetmap --platform android --clear
```

## Failure: fails

```sh
NODE_ENV=production EXPO_NO_DOTENV=1 pnpm exec expo export --output-dir dist --source-maps --dump-assetmap --platform android --clear
```

Expected: Android export succeeds and writes Hermes bytecode plus sourcemap.

Actual:

```text
Failed to generate Hermes bytecode for: .../node_modules/expo-router/entry.js
Android Bundling failed ... node_modules/expo-router/entry.js

TypeError: Cannot read properties of undefined (reading 'length')
```

The longer stack observed from the same failure path:

```text
    at memoizedBinarySearch (.../@jridgewell/trace-mapping/dist/trace-mapping.umd.js:213:23)
    at traceSegmentInternal (.../@jridgewell/trace-mapping/dist/trace-mapping.umd.js:517:15)
    at traceSegment (.../@jridgewell/trace-mapping/dist/trace-mapping.umd.js:396:17)
    at originalPositionFor (.../@jridgewell/remapping/dist/remapping.umd.js:130:57)
    at traceMappings (.../@jridgewell/remapping/dist/remapping.umd.js:110:18)
    at remapping (.../@jridgewell/remapping/dist/remapping.umd.js:209:24)
    at composeSourceMaps (.../@expo/metro-config/build/serializer/sourceMap.js:230:37)
    at createHermesSourcemapAsync (.../@expo/metro-config/build/serializer/exportHermes.js:116:61)
```

## Notes

This is not a web export issue and is not caused by missing `react-native-web`; the failing command is Android-only.
