/**
 * 关卡解锁状态存储工具
 */
import dataPreferences from '@ohos.data.preferences';
import common from '@ohos.app.ability.common';

const PREFERENCES_NAME = 'MoveCar_Levels';
const KEY_UNLOCKED_LEVELS = 'unlockedLevels';
const KEY_SOUND_ENABLED = 'soundEnabled';
const KEY_MUSIC_ENABLED = 'musicEnabled';

export class LevelStorage {
  private static preferences: dataPreferences.Preferences | null = null;
  private static context: common.UIAbilityContext | null = null;

  /**
   * 初始化存储
   */
  static async init(context: common.UIAbilityContext): Promise<void> {
    LevelStorage.context = context;
    try {
      LevelStorage.preferences = await dataPreferences.getPreferences(context, PREFERENCES_NAME);
    } catch (error) {
      console.error('Failed to get preferences:', error);
    }
  }

  /**
   * 获取音效是否开启
   */
  static async getSoundEnabled(): Promise<boolean> {
    if (!LevelStorage.preferences) return true;
    return await LevelStorage.preferences.get(KEY_SOUND_ENABLED, true) as boolean;
  }

  /**
   * 设置音效是否开启
   */
  static async setSoundEnabled(enabled: boolean): Promise<void> {
    if (!LevelStorage.preferences) return;
    await LevelStorage.preferences.put(KEY_SOUND_ENABLED, enabled);
    await LevelStorage.preferences.flush();
  }

  /**
   * 获取背景音乐是否开启
   */
  static async getMusicEnabled(): Promise<boolean> {
    if (!LevelStorage.preferences) return true;
    return await LevelStorage.preferences.get(KEY_MUSIC_ENABLED, true) as boolean;
  }

  /**
   * 设置背景音乐是否开启
   */
  static async setMusicEnabled(enabled: boolean): Promise<void> {
    if (!LevelStorage.preferences) return;
    await LevelStorage.preferences.put(KEY_MUSIC_ENABLED, enabled);
    await LevelStorage.preferences.flush();
  }

  /**
   * 获取已解锁的关卡列表
   */
  static async getUnlockedLevels(): Promise<Set<number>> {
    if (!LevelStorage.preferences) {
      console.warn('Preferences not initialized');
      return new Set([1]); // 默认第一关解锁
    }

    try {
      const value = await LevelStorage.preferences.get(KEY_UNLOCKED_LEVELS, '[1]');
      const array: number[] = JSON.parse(value as string);
      return new Set(array);
    } catch (error) {
      console.error('Failed to get unlocked levels:', error);
      return new Set([1]);
    }
  }

  /**
   * 解锁关卡
   */
  static async unlockLevel(levelId: number): Promise<void> {
    if (!LevelStorage.preferences) {
      console.warn('Preferences not initialized');
      return;
    }

    try {
      const unlockedLevels = await LevelStorage.getUnlockedLevels();
      unlockedLevels.add(levelId);
      
      const array = Array.from(unlockedLevels);
      await LevelStorage.preferences.put(KEY_UNLOCKED_LEVELS, JSON.stringify(array));
      await LevelStorage.preferences.flush();
      
      console.log(`Level ${levelId} unlocked. Total unlocked:`, array);
    } catch (error) {
      console.error('Failed to unlock level:', error);
    }
  }

  /**
   * 重置所有进度（调试用）
   */
  static async resetProgress(): Promise<void> {
    if (!LevelStorage.preferences) {
      console.warn('Preferences not initialized');
      return;
    }

    try {
      await LevelStorage.preferences.put(KEY_UNLOCKED_LEVELS, '[1]');
      await LevelStorage.preferences.flush();
      console.log('Progress reset to level 1');
    } catch (error) {
      console.error('Failed to reset progress:', error);
    }
  }

  /**
   * 检查关卡是否解锁
   */
  static async isLevelUnlocked(levelId: number): Promise<boolean> {
    const unlockedLevels = await LevelStorage.getUnlockedLevels();
    return unlockedLevels.has(levelId);
  }
}

