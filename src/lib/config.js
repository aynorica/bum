/**
 * Default configuration for fetching brain model files from upstream GitHub.
 * Each field is overridable via environment variable.
 */
export const defaultConfig = {
  owner: process.env.BUM_OWNER ?? 'aynorica',
  repo: process.env.BUM_REPO ?? 'bum',
  branch: process.env.BUM_BRANCH ?? 'master',
};
