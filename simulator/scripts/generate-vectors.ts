/** Writes protocol/test-vectors/dmp-v1-vectors.json. Run with `npm run vectors`. */
import { mkdirSync, writeFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { buildSchema } from './schema-builder';
import { buildVectors } from './vector-builder';

const here = dirname(fileURLToPath(import.meta.url));
const target = resolve(here, '../../protocol/test-vectors/dmp-v1-vectors.json');
mkdirSync(dirname(target), { recursive: true });
const vectors = buildVectors() as Record<string, unknown>;
writeFileSync(target, JSON.stringify(vectors, null, 2) + '\n');
const schemaTarget = resolve(here, '../../protocol/schemas/test-vectors.schema.json');
mkdirSync(dirname(schemaTarget), { recursive: true });
writeFileSync(schemaTarget, JSON.stringify(buildSchema(), null, 2) + '\n');
const count = (key: string): number => (vectors[key] as unknown[]).length;
console.log(
  `wrote ${target}\nwrote ${schemaTarget}\n` +
    ['identities', 'envelopes', 'sealed', 'frames', 'handshake', 'invalid', 'boundary', 'invalidFrames', 'invalidCards']
      .map((k) => `  ${k}: ${count(k)}`)
      .join('\n'),
);
