import { defaultConfig } from './config.js';

/**
 * Fetch a raw file from GitHub.
 * @param {string} owner
 * @param {string} repo
 * @param {string} branch
 * @param {string} filePath  - path within the repo (e.g. '.bum/epi-genome.json')
 * @returns {Promise<string>} file content as text
 */
export async function fetchRaw(owner, repo, branch, filePath) {
  const url = `https://raw.githubusercontent.com/${encodeURIComponent(owner)}/${encodeURIComponent(repo)}/${encodeURIComponent(branch)}/${filePath}`;
  const response = await fetch(url);
  if (!response.ok) {
    throw new Error(`Failed to fetch ${url}: ${response.status} ${response.statusText}`);
  }
  return response.text();
}

/**
 * Convenience wrapper — fetch `.bum/epi-genome.json` from the upstream repo.
 * @param {typeof defaultConfig} config
 * @returns {Promise<string>} raw JSON text
 */
export async function fetchEpiGenome(config = defaultConfig) {
  return fetchRaw(config.owner, config.repo, config.branch, '.bum/epi-genome.json');
}
