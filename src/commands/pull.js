import { join } from 'node:path';
import { readFile } from 'node:fs/promises';
import { fetchEpiGenome, fetchRaw } from '../lib/github.js';
import { writeFileWithDirs, computeSha256 } from '../lib/fs-utils.js';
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
 * Register the `pull` subcommand on the given commander program.
 * @param {import('commander').Command} program
 */
export function registerPull(program) {
  program
    .command('pull')
    .description('Pull latest brain model files from upstream, updating only changed or missing files')
    .action(async () => {
      const config = defaultConfig;
      const cwd = process.cwd();
      const localEpiPath = join(cwd, '.bum/epi-genome.json');

      // Verify this is a bum-managed project
      try {
        await readFile(localEpiPath, 'utf8');
      } catch {
        console.error(
          'Error: .bum/epi-genome.json not found. Run `bum init --name <name>` first.',
        );
        process.exit(1);
      }

      console.log('Fetching latest epi-genome from upstream...');

      let freshText;
      try {
        freshText = await fetchEpiGenome(config);
      } catch (err) {
        console.error(`Error fetching upstream epi-genome: ${err.message}`);
        process.exit(1);
      }

      let freshEpi;
      try {
        freshEpi = JSON.parse(freshText);
      } catch (err) {
        console.error(`Error parsing upstream epi-genome.json: ${err.message}`);
        process.exit(1);
      }

      const files = (freshEpi.controlled_files ?? []).filter((f) => f.path != null);
      let updated = 0;
      let upToDate = 0;

      for (const entry of files) {
        try {
          validatePath(entry.path);
        } catch (err) {
          console.warn(`  Skipping: ${err.message}`);
          continue;
        }

        const dest = join(cwd, entry.path);

        // If the upstream entry carries a sha256, compare to local before downloading
        if (entry.sha256) {
          let localHash = null;
          try {
            localHash = await computeSha256(dest);
          } catch {
            // File does not exist locally — fall through to download
          }

          if (localHash === entry.sha256) {
            upToDate++;
            continue;
          }
        }

        // Download and overwrite
        try {
          const content = await fetchRaw(config.owner, config.repo, config.branch, entry.path);
          await writeFileWithDirs(dest, content);
          updated++;
          console.log(`  Updated: ${entry.path}`);
        } catch (err) {
          console.error(`  Failed to update ${entry.path}: ${err.message}`);
          process.exit(1);
        }
      }

      // Replace local epi-genome with the fresh upstream copy
      try {
        await writeFileWithDirs(localEpiPath, freshText);
      } catch (err) {
        console.error(`Error writing updated epi-genome.json: ${err.message}`);
        process.exit(1);
      }

      console.log(`\nDone. Updated ${updated} files, ${upToDate} already up to date.`);
    });
}
