# Android export with `--dump-sourcemap` fails when `ky` is bundled in SDK 56

### Minimal reproducible example

https://github.com/LeeSeongJinCa/expo-sdk56-ky-hermes-sourcemap-repro

### Which package manager are you using?

pnpm

### Summary

On Expo SDK 56, Android export succeeds without sourcemaps, but fails when sourcemaps are enabled and `ky` is included in the Android bundle.

The minimal trigger is a side-effect import in `app/index.tsx`:

```ts
import 'ky';
```

This is not caused by web export or a missing `react-native-web` dependency. The failing command is Android-only.

The failure occurs after Metro finishes Android bundling, while Expo generates Hermes bytecode and composes Metro/Hermes sourcemaps.

Related closed issue: https://github.com/expo/expo/issues/46628

### Environment

Observed locally:

```text
expo: 56.0.11
expo-cli: 56.1.15
expo-router: 56.2.10
ky: 2.0.2
react: 19.2.3
react-native: 0.85.3
pnpm: 10.33.0
```

### Steps to reproduce

```sh
git clone https://github.com/LeeSeongJinCa/expo-sdk56-ky-hermes-sourcemap-repro.git
cd expo-sdk56-ky-hermes-sourcemap-repro
pnpm install
pnpm run repro:pass
pnpm run repro:fail
```

### Control command

This succeeds:

```sh
NODE_ENV=production EXPO_NO_DOTENV=1 pnpm exec expo export --output-dir dist --dump-assetmap --platform android --clear
```

### Failing command

This fails:

```sh
NODE_ENV=production EXPO_NO_DOTENV=1 pnpm exec expo export --output-dir dist --source-maps --dump-assetmap --platform android --clear
```

The same failure was originally observed with the legacy/compatibility flag:

```sh
NODE_ENV=production EXPO_NO_DOTENV=1 pnpm exec expo export --output-dir dist --dump-sourcemap --dump-assetmap --platform android --clear
```

### Expected behavior

Android export should succeed and write Hermes bytecode plus sourcemap output.

### Actual behavior

```text
Failed to generate Hermes bytecode for: .../node_modules/expo-router/entry.js
Android Bundling failed ... node_modules/expo-router/entry.js

TypeError: Cannot read properties of undefined (reading 'length')
```

Longer stack observed from the same failure path with `EXPO_DEBUG=1`:

```text
TypeError: Cannot read properties of undefined (reading 'length')
    at memoizedBinarySearch (.../@jridgewell/trace-mapping/dist/trace-mapping.umd.js:213:23)
    at traceSegmentInternal (.../@jridgewell/trace-mapping/dist/trace-mapping.umd.js:517:15)
    at traceSegment (.../@jridgewell/trace-mapping/dist/trace-mapping.umd.js:396:17)
    at originalPositionFor (.../@jridgewell/remapping/dist/remapping.umd.js:130:57)
    at traceMappings (.../@jridgewell/remapping/dist/remapping.umd.js:110:18)
    at remapping (.../@jridgewell/remapping/dist/remapping.umd.js:209:24)
    at composeSourceMaps (.../@expo/metro-config/build/serializer/sourceMap.js:230:37)
    at createHermesSourcemapAsync (.../@expo/metro-config/build/serializer/exportHermes.js:116:61)
    at async Promise.all (index 1)
    at async directlyBuildHermesBundleAsync (.../@expo/metro-config/build/serializer/exportHermes.js:91:32)
```

### Additional verification

In the repro repository:

```sh
pnpm run typecheck
```

passes.

To print the full stack without scrolling through the entire Expo debug stream:

```sh
pnpm run repro:fail:stack
```

This writes the full debug output to `repro-fail-debug.log`, prints the final stack, and preserves the failing exit code.

Removing only this line from `app/index.tsx` makes `pnpm run repro:fail` pass:

```ts
import 'ky';
```
