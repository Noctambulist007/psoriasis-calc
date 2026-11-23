import { ServiceUnavailableException } from '@nestjs/common';

/** Caps concurrent CPU-heavy work (PDF rendering) and rejects when the wait queue is full. */
export class Semaphore {
  private active = 0;
  private readonly waiters: Array<() => void> = [];

  constructor(
    private readonly max: number,
    private readonly maxQueue = 50,
  ) {}

  async run<T>(task: () => Promise<T>): Promise<T> {
    if (this.active < this.max) {
      this.active++;
    } else {
      if (this.waiters.length >= this.maxQueue) {
        throw new ServiceUnavailableException('Server is busy generating reports, please retry shortly');
      }
      // The releasing task hands its slot straight to us, so `active` is unchanged.
      await new Promise<void>((resolve) => this.waiters.push(resolve));
    }
    try {
      return await task();
    } finally {
      const next = this.waiters.shift();
      if (next) next();
      else this.active--;
    }
  }
}
