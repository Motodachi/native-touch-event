import { WebPlugin } from '@capacitor/core';

import type { NativeTouchEventPlugin } from './definitions';

export class NativeTouchEventWeb extends WebPlugin implements NativeTouchEventPlugin {
  async echo(options: { value: string }): Promise<{ value: string }> {
    console.log('ECHO', options);
    return options;
  }
}
