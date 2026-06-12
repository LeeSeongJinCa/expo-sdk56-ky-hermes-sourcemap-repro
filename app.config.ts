import type { ExpoConfig } from 'expo/config';

const config: ExpoConfig = {
  name: 'Expo SDK 56 Hermes Sourcemap Repro',
  slug: 'expo-sdk56-hermes-sourcemap-repro',
  version: '1.0.0',
  android: {
    package: 'dev.repro.sdk56hermessourcemap',
  },
  plugins: ['expo-router'],
  experiments: {
    reactCompiler: true,
  },
};

export default config;
