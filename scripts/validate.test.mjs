import assert from 'node:assert/strict';
import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { describe, it } from 'node:test';
import { fileURLToPath } from 'node:url';
import { checkContent, checkPost, createValidator } from './validate.mjs';

const validate = createValidator();

const frontmatter = (overrides = {}) => {
  const fields = {
    title: '"A fine headline"',
    date: '2026-12-01',
    summary: 'A summary that is comfortably longer than twenty characters.',
    tags: '[ransomware, supply-chain]',
    ...overrides
  };
  const lines = Object.entries(fields)
    .filter(([, value]) => value !== undefined)
    .map(([key, value]) => `${key}: ${value}`);
  return `---\n${lines.join('\n')}\n---\n\nBody text.\n`;
};

const check = (markdown, slug = 'a-fine-post') => checkPost({ slug, markdown }, validate);

describe('checkPost', () => {
  it('accepts a complete post', () => {
    assert.deepEqual(check(frontmatter()), []);
  });

  it('accepts the optional draft flag', () => {
    assert.deepEqual(check(frontmatter({ draft: 'true' })), []);
  });

  it('accepts Windows line endings', () => {
    assert.deepEqual(check(frontmatter().replace(/\n/g, '\r\n')), []);
  });

  it('names a missing required field', () => {
    const problems = check(frontmatter({ summary: undefined }));
    assert.deepEqual(problems, ['"summary" is required.']);
  });

  it('rejects a misspelt field instead of ignoring it', () => {
    const problems = check(frontmatter({ tag: '[oops]' }));
    assert.match(problems.join('\n'), /"tag" is not a known field/);
  });

  it('rejects a date in the wrong shape', () => {
    assert.match(check(frontmatter({ date: '1/12/2026' })).join('\n'), /"date" has the wrong format.*YYYY-MM-DD/);
  });

  it('rejects a date that does not exist', () => {
    assert.match(check(frontmatter({ date: '2026-02-30' })).join('\n'), /not a real calendar date/);
  });

  it('rejects tags that are not lowercase words with hyphens', () => {
    assert.match(check(frontmatter({ tags: '[Ransomware]' })).join('\n'), /"tags.0" has the wrong format/);
    assert.match(check(frontmatter({ tags: '[supply chain]' })).join('\n'), /"tags.0" has the wrong format/);
  });

  it('rejects repeated tags and an empty tag list', () => {
    assert.match(check(frontmatter({ tags: '[a, a]' })).join('\n'), /same tag more than once/);
    assert.match(check(frontmatter({ tags: '[]' })).join('\n'), /"tags"/);
  });

  it('rejects a summary that is too short to be useful', () => {
    assert.match(check(frontmatter({ summary: 'Too short' })).join('\n'), /"summary"/);
  });

  it('rejects a draft flag that is not true or false', () => {
    assert.match(check(frontmatter({ draft: 'maybe' })).join('\n'), /"draft"/);
  });

  it('reports every problem at once, not just the first', () => {
    const problems = check(frontmatter({ title: undefined, date: 'soon', tags: undefined }));
    assert.equal(problems.length, 3);
  });

  it('asks for frontmatter when there is none', () => {
    assert.match(check('Just some text.\n').join('\n'), /must start with a frontmatter block/);
  });

  it('explains broken YAML', () => {
    assert.match(check('---\ntitle: "unterminated\n---\n\nBody\n').join('\n'), /not valid YAML/);
  });

  it('insists on a key: value block', () => {
    assert.match(check('---\n- one\n- two\n---\n\nBody\n').join('\n'), /"key: value" lines/);
  });

  it('rejects a post with no body', () => {
    assert.match(check(frontmatter().replace('Body text.\n', '')).join('\n'), /no text after the frontmatter/);
  });

  it('rejects a folder name that is not a clean slug', () => {
    assert.match(check(frontmatter(), 'Patch_Tuesday').join('\n'), /lowercase words joined by hyphens/);
  });
});

describe('checkContent', () => {
  const withContent = (build, test) => {
    const dir = mkdtempSync(join(tmpdir(), 'cybernewt-posts-'));
    try {
      build(dir);
      test(dir);
    } finally {
      rmSync(dir, { recursive: true, force: true });
    }
  };

  const post = (dir, slug, markdown = frontmatter()) => {
    mkdirSync(join(dir, slug), { recursive: true });
    writeFileSync(join(dir, slug, 'index.md'), markdown);
  };

  it('passes a folder of valid posts', () => {
    withContent(
      (dir) => {
        post(dir, 'first-post');
        post(dir, 'second-post');
      },
      (dir) => assert.deepEqual(checkContent(dir, validate), [])
    );
  });

  it('points at the file that has the problem', () => {
    withContent(
      (dir) => post(dir, 'broken-post', frontmatter({ date: 'soon' })),
      (dir) => {
        const [problem, ...rest] = checkContent(dir, validate);
        assert.equal(problem.file, 'content/broken-post/index.md');
        assert.equal(rest.length, 0);
      }
    );
  });

  it('flags a loose markdown file and a folder with no index.md', () => {
    withContent(
      (dir) => {
        writeFileSync(join(dir, 'loose-post.md'), frontmatter());
        mkdirSync(join(dir, 'empty-folder'));
      },
      (dir) => {
        const files = checkContent(dir, validate).map((problem) => problem.file);
        assert.deepEqual(files, ['content/empty-folder/', 'content/loose-post.md']);
      }
    );
  });

  it('passes the posts in this repository', () => {
    const real = fileURLToPath(new URL('../content/', import.meta.url));
    assert.deepEqual(checkContent(real, validate), []);
  });
});
