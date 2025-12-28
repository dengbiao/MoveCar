/**
 * 关卡选择界面 - 现代化设计版本
 */
import router from '@ohos.router';
import { LevelData, Level } from '../models/GameModels';
import { LevelStorage } from '../utils/LevelStorage';
import { AudioManager } from '../utils/AudioManager';
import common from '@ohos.app.ability.common';

@Entry
@Component
struct LevelSelectPage {
  @State levels: Level[] = [];
  @State unlockedLevels: Set<number> = new Set([1]);
  @State pressedLevelId: number = 0;
  @State isLoading: boolean = true;
  @State totalLevels: number = 100;

  private context: common.UIAbilityContext | null = null;

  async aboutToAppear() {
    this.context = getContext(this) as common.UIAbilityContext;
    await LevelStorage.init(this.context);
    
    // 初始化 100 个关卡
    const realLevels = LevelData.getLevels();
    const allLevels: Level[] = [];
    for (let i = 1; i <= this.totalLevels; i++) {
      const realLevel = realLevels.find(l => l.id === i);
      if (realLevel) {
        allLevels.push(realLevel);
      } else {
        allLevels.push(new Level(i, `关卡 ${i}`, []));
      }
    }
    this.levels = allLevels;

    await this.loadUnlockedLevels();
  }

  async onPageShow() {
    await this.loadUnlockedLevels();
  }

  async loadUnlockedLevels() {
    try {
      this.unlockedLevels = await LevelStorage.getUnlockedLevels();
    } catch (error) {
      this.unlockedLevels = new Set([1]);
    } finally {
      this.isLoading = false;
    }
  }

  isLevelUnlocked(levelId: number): boolean {
    return this.unlockedLevels.has(levelId);
  }

  onLevelClick(level: Level) {
    if (this.isLevelUnlocked(level.id)) {
      router.pushUrl({
        url: 'pages/GamePage',
        params: { levelId: level.id }
      });
    }
  }

  @Builder
  LevelCard(level: Level) {
    Stack() {
      if (this.isLevelUnlocked(level.id)) {
        // 已解锁
        Column() {
          Text(`${level.id}`)
            .fontSize(24)
            .fontWeight(700)
            .fontColor('#FFFFFF')
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .backgroundColor(this.pressedLevelId === level.id ? '#3DBDB3' : '#4ECDC4')
        .borderRadius($r('app.float.radius_m'))
        .shadow({
          radius: 8,
          color: '#4ECDC440',
          offsetY: 2
        })
        .scale({
          x: this.pressedLevelId === level.id ? 0.95 : 1.0,
          y: this.pressedLevelId === level.id ? 0.95 : 1.0
        })
        .animation({ duration: 100 })
      } else {
        // 未解锁
        Column() {
          Text('🔒')
            .fontSize(16)
            .opacity(0.3)
          Text(`${level.id}`)
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 4 })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .backgroundColor('#EEEEEE')
        .borderRadius($r('app.float.radius_m'))
      }
    }
    .width('100%')
    .aspectRatio(1)
    .onTouch((event: TouchEvent) => {
      if (!this.isLevelUnlocked(level.id)) return;
      if (event.type === TouchType.Down) {
        this.pressedLevelId = level.id;
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.pressedLevelId = 0;
        if (event.type === TouchType.Up) {
          this.onLevelClick(level);
        }
      }
    })
  }

  build() {
    Column() {
      // 标题栏
      Row() {
        // 返回按钮 - 确保 48x48 点击区域
        Stack() {
          Circle()
            .width(40)
            .height(40)
            .fill('#00000008')
          
          Path()
            .commands('M24 12 L16 20 L24 28')
            .stroke($r('app.color.text_primary'))
            .strokeWidth(3)
            .strokeLineCap(LineCapStyle.Round)
            .strokeLineJoin(LineJoinStyle.Round)
            .fill(Color.Transparent)
        }
        .width(48)
        .height(48)
        .onClick(() => {
          router.back();
        })
        
        Text('选择关卡')
          .fontSize(22)
          .fontWeight(700)
          .fontColor($r('app.color.text_primary'))
          .margin({ left: $r('app.float.spacing_xs') })
        
        Blank()
        
        // 进度显示
        Column() {
          Text(`${this.unlockedLevels.size}/${this.totalLevels}`)
            .fontSize(14)
            .fontWeight(600)
            .fontColor($r('app.color.secondary_color'))
          Progress({ value: this.unlockedLevels.size, total: this.totalLevels, type: ProgressType.Linear })
            .width(80)
            .color($r('app.color.secondary_color'))
            .backgroundColor('#E0E0E0')
            .style({ strokeWidth: 4 })
        }
        .alignItems(HorizontalAlign.End)
      }
      .width('100%')
      .height(64)
      .padding({ left: $r('app.float.spacing_s'), right: $r('app.float.spacing_s') })
      .backgroundColor('#FFFFFF')
      .shadow({ radius: 8, color: '#00000008', offsetY: 2 })

      if (this.isLoading) {
        Column() {
          LoadingProgress()
            .width(48)
            .height(48)
            .color($r('app.color.primary_color'))
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .width('100%')
      } else {
        Scroll() {
          Grid() {
            ForEach(this.levels, (level: Level) => {
              GridItem() {
                this.LevelCard(level)
              }
            }, (level: Level) => level.id.toString())
          }
          .columnsTemplate('1fr 1fr 1fr 1fr')
          .columnsGap($r('app.float.spacing_s'))
          .rowsGap($r('app.float.spacing_s'))
          .padding($r('app.float.spacing_s'))
        }
        .width('100%')
        .layoutWeight(1)
        .edgeEffect(EdgeEffect.Spring)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_color'))
  }
}

