// ESLint config for a React folder. Copy it to <folder>/eslint.config.js.
// The base rules come from @labnol/js-config. The rules below are our workflow
// rules from CODING_STANDARDS.md. They start as warnings: change 'warn' to
// 'error' for a rule once the old code has no warnings for it.
import react from '@labnol/js-config/eslint/react';

export default [
  ...react,
  {
    // This folder imports only from itself and from ../shared.
    files: ['**/*.{js,jsx}'],
    rules: {
      'import-x/no-restricted-paths': [
        'warn',
        {
          // Paths are relative to this file, not to the folder ESLint runs from
          basePath: import.meta.dirname,
          zones: [
            {
              target: '.',
              from: '..',
              except: ['./ui', './shared', './node_modules'], // Change './ui' to the name of this folder.
              message: 'Import only from this folder or from ../shared. Move shared types and constants to ../shared.',
            },
          ],
        },
      ],
    },
  },
  {
    // Feature code: everything in src except hooks and shared helpers.
    files: ['src/**/*.{js,jsx}'],
    ignores: ['src/hooks/**', 'src/shared/**', 'src/api/**', '**/*.test.{js,jsx}'],
    rules: {
      'no-restricted-syntax': [
        'warn',
        {
          selector: "CallExpression[callee.name='useEffect'], CallExpression[callee.property.name='useEffect']",
          message:
            'No useEffect in feature code. Compute the value during render, or put the effect in a hook in src/hooks/ and call that hook.',
        },
        {
          selector: "CallExpression[callee.name='fetch'], CallExpression[callee.object.name='window'][callee.property.name='fetch']",
          message: 'No raw fetch in feature code. Add a function to the API client in src/api/ and call it.',
        },
        {
          selector: "CallExpression[callee.name='setTimeout'][arguments.1.value=0], CallExpression[callee.name='setTimeout'][arguments.length=1]",
          message: 'No setTimeout(fn, 0) to fix a timing problem. Find what runs in the wrong order and fix that.',
        },
      ],
    },
  },
];
