/**
 * Deterministic pseudo-random number generator for the simulation (sfc32,
 * seeded from SHA-256 of a seed string). It drives every random choice in a
 * run: test key seeds, nonces, loss, delay jitter, movement, layout.
 *
 * It is NOT a cryptographically secure generator and the keys derived from it
 * are simulation keys only. That is deliberate: a run must be reproducible
 * from its seed.
 */
import { sha256, utf8 } from '../protocol';

export class Prng {
  private a: number;
  private b: number;
  private c: number;
  private d: number;

  constructor(
    private readonly seed: string,
    private readonly stream = 'root',
  ) {
    const h = sha256(utf8(`dmesh-sim/${seed}/${stream}`));
    const word = (i: number): number => ((h[i]! << 24) | (h[i + 1]! << 16) | (h[i + 2]! << 8) | h[i + 3]!) >>> 0;
    this.a = word(0);
    this.b = word(4);
    this.c = word(8);
    this.d = word(12);
    for (let i = 0; i < 16; i++) this.u32();
  }

  /** Independent stream for one purpose, so e.g. changing loss does not shift keys. */
  fork(stream: string): Prng {
    return new Prng(this.seed, `${this.stream}/${stream}`);
  }

  u32(): number {
    const t = (((this.a + this.b) | 0) + this.d) | 0;
    this.d = (this.d + 1) | 0;
    this.a = this.b ^ (this.b >>> 9);
    this.b = (this.c + (this.c << 3)) | 0;
    this.c = (this.c << 21) | (this.c >>> 11);
    this.c = (this.c + t) | 0;
    return t >>> 0;
  }

  /** Uniform in [0, 1). */
  float(): number {
    return this.u32() / 0x1_0000_0000;
  }

  /** Uniform integer in [0, n). */
  int(n: number): number {
    return Math.floor(this.float() * n);
  }

  range(min: number, max: number): number {
    return min + this.float() * (max - min);
  }

  bytes(n: number): Uint8Array {
    const out = new Uint8Array(n);
    for (let i = 0; i < n; i += 4) {
      const v = this.u32();
      out[i] = v & 0xff;
      if (i + 1 < n) out[i + 1] = (v >>> 8) & 0xff;
      if (i + 2 < n) out[i + 2] = (v >>> 16) & 0xff;
      if (i + 3 < n) out[i + 3] = v >>> 24;
    }
    return out;
  }
}
