import { join } from 'node:path';
import { fetchEpiGenome, fetchRaw } from '../lib/github.js';
import { writeFileWithDirs } from '../lib/fs-utils.js';
import { defaultConfig } from '../lib/config.js';

/**
 * Reject any path that could escape the project directory.
 * @param {string} filePath
 */
function validatePath(filePath) {
  if (!filePath || filePath.includes('..') || filePath.startsWith('/')) {
    throw new Error(`Rejected unsafe path: ${filePath}`);
  }
}

/**
 * Register the `init` subcommand on the given commander program.
 * @param {import('commander').Command} program
 */
export function registerInit(program) {
  program
    .command('init')
    .description('Initialise a project with the brain-template brain model')
    .requiredOption('--name <project-name>', 'Project name (used for display/logging)')
    .action(async (options) => {
      const config = defaultConfig;
      const cwd = process.cwd();

      console.log(`Initialising brain model for "${options.name}"...`);

      // Fetch epi-genome from upstream
      let epiGenomeText;
      try {
        epiGenomeText = await fetchEpiGenome(config);
      } catch (err) {
        console.error(`Error fetching epi-genome: ${err.message}`);
        process.exit(1);
      }

      let epiGenome;
      try {
        epiGenome = JSON.parse(epiGenomeText);
      } catch (err) {
        console.error(`Error parsing epi-genome.json: ${err.message}`);
        process.exit(1);
      }

      const files = (epiGenome.controlled_files ?? []).filter((f) => f.path != null);

      let downloaded = 0;
      for (const entry of files) {
        try {
          validatePath(entry.path);
        } catch (err) {
          console.warn(`  Skipping: ${err.message}`);
          continue;
        }

        try {
          const content = await fetchRaw(config.owner, config.repo, config.branch, entry.path);
          const dest = join(cwd, entry.path);
          await writeFileWithDirs(dest, content);
          downloaded++;
          console.log(`  [${downloaded}/${files.length}] ${entry.path}`);
        } catch (err) {
          console.error(`  Failed to download ${entry.path}: ${err.message}`);
          process.exit(1);
        }
      }

      // Write epi-genome itself into the target project
      try {
        await writeFileWithDirs(join(cwd, '.bum/epi-genome.json'), epiGenomeText);
        console.log(`  Wrote .bum/epi-genome.json`);
      } catch (err) {
        console.error(`Error writing epi-genome.json: ${err.message}`);
        process.exit(1);
      }

      console.log(`\nDone. Downloaded ${downloaded}/${files.length} files.`);
    });
}
