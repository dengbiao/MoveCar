/**
 * 关卡选择界面 - 现代化设计版本
 */
import router from '@ohos.router';
import { LevelData, Level } from '../models/GameModels';
import { LevelStorage } from '../utils/LevelStorage';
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
        allLevels.push(new Level(i, `关卡 ${i}`, [], 0));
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
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .backgroundColor(this.pressedLevelId === level.id ? '#45a049' : '#4CAF50')
        .borderRadius(12)
        .shadow({
          radius: 10,
          color: '#4CAF5040',
          offsetY: 4
        })
        .scale({
          x: this.pressedLevelId === level.id ? 0.9 : 1.0,
          y: this.pressedLevelId === level.id ? 0.9 : 1.0
        })
        .animation({ duration: 100 })
      } else {
        // 未解锁
        Column() {
          Text('🔒')
            .fontSize(16)
            .opacity(0.5)
          Text(`${level.id}`)
            .fontSize(12)
            .fontColor('#999999')
            .margin({ top: 2 })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .backgroundColor('#F0F0F0')
        .borderRadius(12)
        .border({ width: 1, color: '#E0E0E0' })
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
        // 返回按钮 - 现代极简风格
        Stack() {
          // 圆形背景
          Circle()
            .width(40)
            .height(40)
            .fill('#0A000000') // 极浅的灰色背景
          
          // Chevron 图标 (直接在 40x40 空间绘制居中坐标)
          Path()
            .commands('M24 12 L16 20 L24 28')
            .stroke('#333333')
            .strokeWidth(3)
            .strokeLineCap(LineCapStyle.Round)
            .strokeLineJoin(LineJoinStyle.Round)
            .fill(Color.Transparent)
        }
        .width(40)
        .height(40)
        .margin({ left: 4 })
        .onClick(() => router.back())
        
        Text('选择关卡')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1A1A1A')
          .margin({ left: 12 })
        
        Blank()
        
        // 进度显示
        Column() {
          Text(`${this.unlockedLevels.size}/${this.totalLevels}`)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor('#4CAF50')
          Progress({ value: this.unlockedLevels.size, total: this.totalLevels, type: ProgressType.Linear })
            .width(80)
            .color('#4CAF50')
            .backgroundColor('#E0E0E0')
            .style({ strokeWidth: 4 })
        }
        .alignItems(HorizontalAlign.End)
      }
      .width('100%')
      .height(60)
      .padding({ left: 20, right: 20 })
      .backgroundColor('#FFFFFF')

      if (this.isLoading) {
        Column() {
          LoadingProgress().width(40).height(40)
        }.layoutWeight(1).justifyContent(FlexAlign.Center).width('100%')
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
          .columnsGap(12)
          .rowsGap(12)
          .padding(16)
        }
        .width('100%')
        .layoutWeight(1)
        .edgeEffect(EdgeEffect.Spring)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F8F9FA')
  }
}

