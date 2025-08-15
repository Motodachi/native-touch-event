export interface NativeTouchEventPlugin {
  echo(options: { value: string }): Promise<{ value: string }>;
}
