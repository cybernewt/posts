#!/usr/bin/env node
// Checks every post against schema/post.schema.json, plus the rules a schema cannot express.
//
//   npm run check
//
// Exits 1 when anything is wrong. Inside GitHub Actions each problem is also reported as an
// annotation, so it shows up on the file in the pull request.

import { existsSync, readdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';
import Ajv2020 from 'ajv/dist/2020.js';
import { parse as parseYaml } from 'yaml';

/** Folder names double as URLs, so keep them boring: lowercase words joined by hyphens. */
export const SLUG = /^[a-z0-9]+(?:-[a-z0-9]+)*$/;

const FENCE = /^﻿?---[ \t]*\r?\n(?:([\s\S]*?)\r?\n)?---[ \t]*(?:\r?\n|$)/;

const root = new URL('..', import.meta.url);

export function loadSchema() {
  return JSON.parse(readFileSync(new URL('schema/post.schema.json', root), 'utf8'));
}

/** Compiles the schema once; pass the result to `checkPost`. */
export function createValidator(schema = loadSchema()) {
  return new Ajv2020({ allErrors: true, strict: true }).compile(schema);
}

/**
 * Returns a list of problems with one post. An empty list means the post is fine.
 * @param {{ slug: string, markdown: string }} post
 * @param {ReturnType<typeof createValidator>} validate
 * @returns {string[]}
 */
export function checkPost({ slug, markdown }, validate) {
  const problems = [];

  if (!SLUG.test(slug)) {
    problems.push(`The folder name "${slug}" must be lowercase words joined by hyphens, like "patch-tuesday-recap".`);
  }

  const fence = FENCE.exec(markdown);
  if (!fence) {
    problems.push('The file must start with a frontmatter block between two "---" lines.');
    return problems;
  }

  let data;
  try {
    data = parseYaml(fence[1] ?? '');
  } catch (error) {
    problems.push(`The frontmatter is not valid YAML: ${error.message.split('\n')[0]}`);
    return problems;
  }

  if (data === null || typeof data !== 'object' || Array.isArray(data)) {
    problems.push('The frontmatter must be a list of "key: value" lines.');
    return problems;
  }

  if (!validate(data)) {
    for (const error of validate.errors) problems.push(describe(error));
  } else if (!isRealDate(data.date)) {
    problems.push(`"date" is ${data.date}, which is not a real calendar date.`);
  }

  if (markdown.slice(fence[0].length).trim() === '') {
    problems.push('The post has no text after the frontmatter.');
  }

  return problems;
}

/**
 * Checks the whole `content/` folder: one folder per post, each holding an `index.md`.
 * @returns {{ file: string, message: string }[]}
 */
export function checkContent(contentDir, validate = createValidator()) {
  const found = [];
  const add = (file, message) => found.push({ file, message });

  for (const entry of readdirSync(contentDir, { withFileTypes: true }).sort((a, b) => a.name.localeCompare(b.name))) {
    const file = `content/${entry.name}`;

    if (!entry.isDirectory()) {
      add(file, 'Posts live in their own folder: move this to content/<slug>/index.md.');
      continue;
    }

    const index = join(contentDir, entry.name, 'index.md');
    if (!existsSync(index)) {
      add(`${file}/`, 'This folder has no index.md.');
      continue;
    }

    const markdown = readFileSync(index, 'utf8');
    for (const message of checkPost({ slug: entry.name, markdown }, validate)) {
      add(`${file}/index.md`, message);
    }
  }

  return found;
}

function describe(error) {
  const field = error.instancePath.replace(/^\//, '').replace(/\//g, '.');

  switch (error.keyword) {
    case 'required':
      return `"${error.params.missingProperty}" is required.`;
    case 'additionalProperties':
      return `"${error.params.additionalProperty}" is not a known field. Check the spelling, or see schema/post.schema.json.`;
    case 'pattern':
      return `"${field}" has the wrong format. ${hint(field)}`;
    case 'uniqueItems':
      return `"${field}" lists the same tag more than once.`;
    default:
      return `"${field}" ${error.message}.`;
  }
}

function hint(field) {
  if (field === 'date') return 'Use YYYY-MM-DD, for example 2026-12-01.';
  if (field.startsWith('tags')) return 'Tags are lowercase words joined by hyphens, like "supply-chain".';
  return '';
}

function isRealDate(value) {
  const parsed = new Date(`${value}T00:00:00Z`);
  return !Number.isNaN(parsed.getTime()) && parsed.toISOString().startsWith(value);
}

function run() {
  const problems = checkContent(fileURLToPath(new URL('content/', root)));
  const inActions = process.env.GITHUB_ACTIONS === 'true';

  for (const { file, message } of problems) {
    console.error(inActions ? `::error file=${file}::${message}` : `${file}\n  ${message}`);
  }

  if (problems.length > 0) {
    console.error(`\n${problems.length} problem${problems.length === 1 ? '' : 's'} found.`);
    process.exit(1);
  }

  const count = readdirSync(new URL('content/', root)).length;
  console.log(`${count} post${count === 1 ? '' : 's'} checked, no problems.`);
}

if (process.argv[1] === fileURLToPath(import.meta.url)) run();
