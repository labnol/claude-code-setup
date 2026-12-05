// ESLint config for a Node folder, such as Firebase Functions or a server.
// Copy it to <folder>/eslint.config.js.
// The base rules come from @labnol/js-config. The rule below is our workflow
// rule from CODING_STANDARDS.md. It starts as a warning: change 'warn' to
// 'error' once the old code has no warnings for it.
import node from '@labnol/js-config/eslint/node';

export default [
  ...node,
  {
    // This folder imports only from itself and from ../shared.
    files: ['**/*.{js,mjs,cjs}'],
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
              except: ['./server', './shared', './node_modules'], // Change './server' to the name of this folder.
              message: 'Import only from this folder or from ../shared. Move shared types and constants to ../shared.',
            },
          ],
        },
      ],
    },
  },
];
