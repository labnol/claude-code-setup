// ESLint config for an Apps Script folder. Copy it to <folder>/eslint.config.js.
// The base rules come from @labnol/js-config. The rules below are our workflow
// rules from CODING_STANDARDS.md. They start as warnings: change 'warn' to
// 'error' for a rule once the old code has no warnings for it.
import appsScript from '@labnol/js-config/eslint/appsscript';

const SERVICES =
  '/^(SpreadsheetApp|GmailApp|DriveApp|DocumentApp|SlidesApp|FormApp|CalendarApp|UrlFetchApp|PropertiesService|CacheService)$/';
const IN_LOOP = ':matches(ForStatement, ForInStatement, ForOfStatement, WhileStatement, DoWhileStatement)';
const IN_CALLBACK = "CallExpression[callee.property.name=/^(forEach|map|filter|reduce|some|every|find|flatMap)$/]";
const SERVICE_CALL = `CallExpression[callee.object.name=${SERVICES}]`;

export default [
  ...appsScript,
  {
    files: ['**/*.js'],
    rules: {
      // This folder imports only from itself and from ../shared.
      'import-x/no-restricted-paths': [
        'warn',
        {
          // Paths are relative to this file, not to the folder ESLint runs from
          basePath: import.meta.dirname,
          zones: [
            {
              target: '.',
              from: '..',
              except: ['./app', './shared', './node_modules'], // Change './app' to the name of this folder.
              message: 'Import only from this folder or from ../shared. Move shared types and constants to ../shared.',
            },
          ],
        },
      ],
      'no-restricted-syntax': [
        'warn',
        {
          selector: `${IN_LOOP} ${SERVICE_CALL}, ${IN_CALLBACK} ${SERVICE_CALL}`,
          message:
            'No Apps Script service call inside a loop. Read the data in one call before the loop, and write it in one call after the loop.',
        },
      ],
    },
  },
];
