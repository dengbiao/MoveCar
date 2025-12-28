import media from '@ohos.multimedia.media';
import common from '@ohos.app.ability.common';
import { LevelStorage } from './LevelStorage';
import resourceManager from '@ohos.resourceManager';

/**
 * 音频管理工具类
 */
export class AudioManager {
  private static instance: AudioManager;
  private bgmPlayer: media.AVPlayer | null = null;
  private sfxPlayer: media.AVPlayer | null = null;
  private context: common.UIAbilityContext | null = null;
  private musicEnabled: boolean = true;
  private soundEnabled: boolean = true;
  private currentBgm: string = 'bgm.mp3';

  private constructor() {}

  static getInstance(): AudioManager {
    if (!AudioManager.instance) {
      AudioManager.instance = new AudioManager();
    }
    return AudioManager.instance;
  }

  /**
   * 初始化
   */
  async init(context: common.UIAbilityContext): Promise<void> {
    this.context = context;
    this.musicEnabled = await LevelStorage.getMusicEnabled();
    this.soundEnabled = await LevelStorage.getSoundEnabled();
    
    // 初始化 BGM 播放器
    await this.initBgmPlayer();
  }

  private async initBgmPlayer(): Promise<void> {
    if (this.bgmPlayer) {
      await this.bgmPlayer.release();
    }
    
    this.bgmPlayer = await media.createAVPlayer();
    this.bgmPlayer.on('stateChange', async (state: string, reason: media.StateChangeReason) => {
      if (state === 'initialized') {
        this.bgmPlayer?.prepare();
      } else if (state === 'prepared') {
        this.bgmPlayer!.loop = true;
        if (this.musicEnabled) {
          this.bgmPlayer?.play();
        }
      }
    });
  }

  /**
   * 播放背景音乐
   */
  async playBgm(fileName: string = 'bgm.mp3'): Promise<void> {
    this.currentBgm = fileName;
    if (!this.musicEnabled || !this.context) return;

    try {
      if (!this.bgmPlayer) {
        await this.initBgmPlayer();
      }

      const resourceMgr: resourceManager.ResourceManager = this.context.resourceManager;
      const fileDescriptor = await resourceMgr.getRawFd(fileName);
      
      if (this.bgmPlayer!.state === 'playing' || this.bgmPlayer!.state === 'paused' || this.bgmPlayer!.state === 'completed') {
        await this.bgmPlayer!.stop();
        await this.bgmPlayer!.reset();
      }
      
      this.bgmPlayer!.fdSrc = fileDescriptor;
    } catch (error) {
      console.error('AudioManager playBgm failed:', JSON.stringify(error));
    }
  }

  /**
   * 停止背景音乐
   */
  async stopBgm(): Promise<void> {
    if (this.bgmPlayer && this.bgmPlayer.state === 'playing') {
      await this.bgmPlayer.stop();
    }
  }

  /**
   * 播放音效
   */
  async playSfx(fileName: string): Promise<void> {
    if (!this.soundEnabled || !this.context) return;

    try {
      const sfxPlayer = await media.createAVPlayer();
      const resourceMgr: resourceManager.ResourceManager = this.context.resourceManager;
      const fileDescriptor = await resourceMgr.getRawFd(fileName);

      sfxPlayer.on('stateChange', async (state: string) => {
        if (state === 'initialized') {
          sfxPlayer.prepare();
        } else if (state === 'prepared') {
          sfxPlayer.play();
        } else if (state === 'completed' || state === 'stopped') {
          sfxPlayer.release();
        }
      });

      sfxPlayer.fdSrc = fileDescriptor;
    } catch (error) {
      console.error('AudioManager playSfx failed:', JSON.stringify(error));
    }
  }

  /**
   * 设置音乐开关
   */
  async setMusicEnabled(enabled: boolean): Promise<void> {
    this.musicEnabled = enabled;
    await LevelStorage.setMusicEnabled(enabled);
    
    if (enabled) {
      this.playBgm(this.currentBgm);
    } else {
      this.stopBgm();
    }
  }

  /**
   * 设置音效开关
   */
  async setSoundEnabled(enabled: boolean): Promise<void> {
    this.soundEnabled = enabled;
    await LevelStorage.setSoundEnabled(enabled);
  }

  /**
   * 获取音乐状态
   */
  isMusicEnabled(): boolean {
    return this.musicEnabled;
  }

  /**
   * 获取音效状态
   */
  isSoundEnabled(): boolean {
    return this.soundEnabled;
  }
}

