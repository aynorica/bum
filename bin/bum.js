#!/usr/bin/env node
import { Command } from 'commander';
import { registerInit } from '../src/commands/init.js';
import { registerPull } from '../src/commands/pull.js';

const program = new Command();

program
  .name('bum')
  .description('Brain Update Manager — install and update VS Code Copilot brain models')
  .version('0.1.0');

registerInit(program);
registerPull(program);

program.parse(process.argv);
