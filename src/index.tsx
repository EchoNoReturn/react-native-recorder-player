import { NativeEventEmitter, NativeModules } from 'react-native';
import RecorderPlayer, {
  type EnableCategory,
  type EnableMode,
  type EnableOptions,
} from './NativeRecorderPlayer';

// @ts-expect-error
const isTurboModuleEnabled = global.__turboModuleProxy != null;

const RecorderPlayerModule = isTurboModuleEnabled
  ? RecorderPlayer
  : NativeModules.RecorderPlayer;

const RecorderPlayerEmitter = new NativeEventEmitter(RecorderPlayerModule);

export type PlaybackStatus = 'playing' | 'paused' | 'stopped' | 'ended';
export type RecordStatus = 'preparing' | 'recording' | 'stopped' | 'error';

export interface PlaybackStatusEvent {
  status: PlaybackStatus;
}

export interface RecordStatusEvent {
  status: RecordStatus;
  url?: string;
  error?: string;
}

export class RNRecorderPlayer {
  isPlaying = false;
  isRecording = false;

  constructor() {}

  // ...existing code...
  async setupBgm(file: string, loop: boolean = true, local: boolean = false) {
    return RecorderPlayer.setupBgm(file, loop, local);
  }

  async playBgm() {
    this.isPlaying = true;
    return RecorderPlayer.playBgm();
  }

  async pauseBgm() {
    this.isPlaying = false;
    return RecorderPlayer.pauseBgm();
  }

  async stopBgm() {
    this.isPlaying = false;
    return RecorderPlayer.stopBgm();
  }

  async startRecord() {
    this.isRecording = true;
    return RecorderPlayer.startRecording('recorder_audio.m4a');
  }

  async stopRecord() {
    this.isRecording = false;
    return RecorderPlayer.stopRecording();
  }

  async checkRecordPermission() {
    return RecorderPlayer.checkRecordPermission();
  }

  async requestRecordPermission() {
    return RecorderPlayer.requestRecordPermission();
  }

  async setupPlay(url: string) {
    return RecorderPlayer.setupPlay(url);
  }

  async play() {
    this.isPlaying = true;
    return RecorderPlayer.play();
  }

  async pause(resetCurrentTime: boolean) {
    this.isPlaying = false;
    return RecorderPlayer.pause(resetCurrentTime);
  }

  async stop() {
    this.isPlaying = false;
    return RecorderPlayer.stop();
  }

  addPlaybackStatusListener(callback: (event: PlaybackStatusEvent) => void) {
    return RecorderPlayerEmitter.addListener(
      'onPlaybackStatusChange',
      callback as any
    );
  }

  addRecordStatusListener(callback: (event: RecordStatusEvent) => void) {
    return RecorderPlayerEmitter.addListener(
      'onRecordStatusChange',
      callback as any
    );
  }

  async setCategory(
    category: EnableCategory,
    mode: EnableMode,
    options: EnableOptions[]
  ) {
    return RecorderPlayer.setCategory(category, mode, options);
  }

  async setActive(active: boolean, notifyOthers: boolean) {
    return RecorderPlayer.setActive(active, notifyOthers);
  }
}
