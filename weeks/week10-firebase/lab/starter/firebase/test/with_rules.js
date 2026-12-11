// Runs the rules tests against another rules file in the folder above
// this one, on every operating system:
//   node test/with_rules.js weak.rules      (what `npm run test:weak` does)
// rules.test.js reads the file name from RULES_FILE.
process.env.RULES_FILE = process.argv[2] || 'firestore.rules';
require('jest').run(['--runInBand', '--testTimeout=30000']);
