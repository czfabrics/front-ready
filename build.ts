import { isAbsolute } from 'node:path'
import { rolldown, type InputOptions, type OutputOptions } from 'rolldown'

const isExternal = function (id: string) {
  return (
    !id.startsWith('.') && !id.startsWith('#') && !isAbsolute(id) && id !== 'package.json'
  )
}

const LIBRARY_INPUT_CONFIGURATION: InputOptions = {
  input: 'index.ts',
  external: isExternal,
  platform: 'neutral',
  transform: {
    target: 'esnext',
  },
  tsconfig: './tsconfig.json',
} as const

const LIBRARY_ESM_OUTPUT_CONFIGURATION: OutputOptions = {
  dir: '.dist',
  entryFileNames: '[name].mjs',
  format: 'esm',
  minify: false,
  sourcemap: false,
} as const

const LIBRARY_CJS_OUTPUT_CONFIGURATION: OutputOptions = {
  dir: '.dist',
  entryFileNames: '[name].cjs',
  format: 'cjs',
  minify: false,
  sourcemap: false,
} as const

const BIN_INPUT_CONFIGURATION: InputOptions = {
  ...LIBRARY_INPUT_CONFIGURATION,
  input: 'main.ts',
} as const

const BIN_ESM_OUTPUT_CONFIGURATION: OutputOptions = {
  ...LIBRARY_ESM_OUTPUT_CONFIGURATION,
  banner: '#!/usr/bin/env node',
} as const

const buildBundle = async function (input: InputOptions, outputs: Array<OutputOptions>) {
  const bundle = await rolldown(input)

  try {
    await Promise.all(outputs.map((output) => bundle.write(output)))
  } finally {
    await bundle.close()
  }
}

Promise.all([
  buildBundle(LIBRARY_INPUT_CONFIGURATION, [
    LIBRARY_ESM_OUTPUT_CONFIGURATION,
    LIBRARY_CJS_OUTPUT_CONFIGURATION,
  ]),
  buildBundle(BIN_INPUT_CONFIGURATION, [BIN_ESM_OUTPUT_CONFIGURATION]),
])
  .then(() => {
    console.log('Build succeeded')
  })
  .catch((error) => {
    console.error('Build failed:', error)

    process.exitCode = 1
  })
