import { TurboModuleRegistry, type TurboModule } from 'react-native';

export type EnableCategory =
  | 'ambient'
  | 'multiRoute'
  | 'playAndRecord'
  | 'playback'
  | 'record'
  | 'soloAmbient';
export type EnableMode =
  | 'default'
  | 'gameChat'
  | 'measurement'
  | 'moviePlayback'
  | 'spokenAudio'
  | 'videoChat'
  | 'videoRecording'
  | 'voiceChat'
  | 'voicePrompt';
export type EnableOptions =
  | 'allowAirPlay'
  | 'allowBluetooth'
  | 'allowBluetoothA2DP'
  | 'defaultToSpeaker'
  | 'duckOthers'
  | 'interruptSpokenAudioAndMixWithOthers'
  | 'mixWithOthers'
  | 'overrideMutedMicrophoneInterruption';

export interface Spec extends TurboModule {
  // bgm 方法
  setupBgm(file: string, loop: boolean, local: boolean): Promise<void>;
  playBgm(): Promise<void>;
  pauseBgm(): Promise<void>;
  stopBgm(): Promise<void>;
  // 普通播放方法
  setupPlay(url: string): Promise<void>;
  play(): Promise<void>;
  pause(resetCurrentTime: boolean): Promise<void>;
  stop(): Promise<void>;
  // 录音方法
  checkRecordPermission(): Promise<string>;
  requestRecordPermission(): Promise<boolean>;
  startRecording(filename: string | null): Promise<string | null>;
  stopRecording(): Promise<string | null>;
  // 设置音频类别
  setCategory(category: string, mode: string, options: string[]): Promise<void>;
  setActive(active: boolean, notifyOthers: boolean): Promise<void>;
}

export default TurboModuleRegistry.getEnforcing<Spec>('RecorderPlayer');
