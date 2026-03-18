import { mkdir, writeFile, readFile } from 'node:fs/promises';
import { dirname } from 'node:path';
import { createHash } from 'node:crypto';

/**
 * Recursively ensure a directory exists (mkdir -p).
 * @param {string} dirPath
 */
export async function ensureDir(dirPath) {
  await mkdir(dirPath, { recursive: true });
}

/**
 * Write `content` to `filePath`, creating parent directories as needed.
 * @param {string} filePath
 * @param {string} content
 */
export async function writeFileWithDirs(filePath, content) {
  await ensureDir(dirname(filePath));
  await writeFile(filePath, content, 'utf8');
}

/**
 * Compute the hex-encoded SHA-256 digest of a file.
 * @param {string} filePath
 * @returns {Promise<string>} lowercase hex string
 */
export async function computeSha256(filePath) {
  const data = await readFile(filePath);
  return createHash('sha256').update(data).digest('hex');
}
