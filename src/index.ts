import { registerPlugin } from '@capacitor/core';

import type { NativeTouchEventPlugin } from './definitions';

const NativeTouchEvent = registerPlugin<NativeTouchEventPlugin>('NativeTouchEvent', {
  web: () => import('./web').then((m) => new m.NativeTouchEventWeb()),
});

export * from './definitions';
export { NativeTouchEvent };
