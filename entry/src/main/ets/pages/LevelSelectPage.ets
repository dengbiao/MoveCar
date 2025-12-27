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
  @State levels: Level[] = LevelData.getLevels();
  @State unlockedLevels: Set<number> = new Set([1]); // 默认解锁第一关
  @State pressedLevelId: number = 0; // 记录被按下的关卡
  @State isLoading: boolean = true; // 加载状态

  private context: common.UIAbilityContext | null = null;

  // 渐变色方案 - 不同关卡使用不同颜色
  private gradientColors = [
    ['#667eea', '#764ba2'], // 紫色系
    ['#f093fb', '#f5576c'], // 粉红系
    ['#4facfe', '#00f2fe'], // 蓝色系
    ['#43e97b', '#38f9d7'], // 绿色系
    ['#fa709a', '#fee140'], // 橙粉系
    ['#30cfd0', '#330867'], // 青紫系
    ['#a8edea', '#fed6e3'], // 薄荷粉系
    ['#ff9a9e', '#fecfef'], // 珊瑚粉系
    ['#ffecd2', '#fcb69f'], // 桃色系
    ['#ff6e7f', '#bfe9ff'], // 红蓝系
  ];

  async aboutToAppear() {
    // 获取 UIAbility Context
    this.context = getContext(this) as common.UIAbilityContext;
    
    // 初始化存储
    await LevelStorage.init(this.context);
    
    // 加载已解锁关卡
    await this.loadUnlockedLevels();
  }

  async loadUnlockedLevels() {
    try {
      this.unlockedLevels = await LevelStorage.getUnlockedLevels();
      console.log('Loaded unlocked levels:', Array.from(this.unlockedLevels));
    } catch (error) {
      console.error('Failed to load unlocked levels:', error);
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
        params: {
          levelId: level.id
        }
      });
    }
  }

  // 获取关卡对应的渐变色
  getLevelGradient(levelId: number): [string, string] {
    const index = (levelId - 1) % this.gradientColors.length;
    return this.gradientColors[index] as [string, string];
  }

  @Builder
  LevelCard(level: Level) {
    Column() {
      if (this.isLevelUnlocked(level.id)) {
        // 已解锁关卡 - 现代卡片设计
        Stack() {
          // 卡片主体
          Column() {
            // 渐变背景层
            Column()
              .width('100%')
              .height('100%')
              .linearGradient({
                angle: 135,
                colors: [
                  [this.getLevelGradient(level.id)[0], 0.0],
                  [this.getLevelGradient(level.id)[1], 1.0]
                ]
              })
              .borderRadius(20)
              .blur(this.pressedLevelId === level.id ? 10 : 0)
              .opacity(this.pressedLevelId === level.id ? 0.8 : 1.0)
          }
          .width('100%')
          .height('100%')
          .shadow({
            radius: this.pressedLevelId === level.id ? 15 : 25,
            color: this.getLevelGradient(level.id)[0] + '40',
            offsetX: 0,
            offsetY: this.pressedLevelId === level.id ? 4 : 8
          })
          .scale({
            x: this.pressedLevelId === level.id ? 0.95 : 1.0,
            y: this.pressedLevelId === level.id ? 0.95 : 1.0
          })
          .animation({
            duration: 200,
            curve: Curve.Sharp
          })

          // 关卡内容
          Column() {
            // 关卡图标
            Text('🎯')
              .fontSize(36)
              .margin({ bottom: 8 })

            // 关卡名称
            Text(level.name)
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
              .margin({ bottom: 4 })
              .textShadow({ radius: 2, color: '#00000050', offsetX: 0, offsetY: 2 })

            // 关卡编号
            Text(`Level ${level.id}`)
              .fontSize(12)
              .fontColor('#FFFFFF')
              .opacity(0.9)
              .fontWeight(FontWeight.Medium)
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)

          // 装饰光效
          Row()
            .width('60%')
            .height('60%')
            .backgroundColor('#FFFFFF')
            .opacity(0.1)
            .blur(30)
            .position({ x: '-10%', y: '-10%' })
            .borderRadius(50)
        }
        .width('100%')
        .height('100%')
        .onTouch((event: TouchEvent) => {
          if (event.type === TouchType.Down) {
            this.pressedLevelId = level.id;
          } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
            this.pressedLevelId = 0;
            if (event.type === TouchType.Up) {
              this.onLevelClick(level);
            }
          }
        })
      } else {
        // 未解锁关卡 - 现代设计
        Stack() {
          // 半透明背景
          Column()
            .width('100%')
            .height('100%')
            .backgroundColor('#FFFFFF')
            .borderRadius(20)
            .border({
              width: 2,
              color: '#E0E0E0',
              style: BorderStyle.Dashed
            })
            .shadow({
              radius: 10,
              color: '#10000000',
              offsetX: 0,
              offsetY: 4
            })

          // 锁定内容
          Column() {
            // 锁图标
            Text('🔒')
              .fontSize(40)
              .margin({ bottom: 12 })

            // 未解锁文字
            Text('未解锁')
              .fontSize(14)
              .fontColor('#999999')
              .fontWeight(FontWeight.Medium)

            // 关卡编号提示
            Text(`Level ${level.id}`)
              .fontSize(11)
              .fontColor('#BBBBBB')
              .margin({ top: 4 })
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
        }
        .width('100%')
        .height('100%')
        .opacity(0.6)
      }
    }
    .width('100%')
    .height(160)
    .padding(8)
  }

  build() {
    Column() {
      // 加载遮罩
      if (this.isLoading) {
        Stack() {
          Column() {
            LoadingProgress()
              .width(50)
              .height(50)
              .color('#667eea')
            
            Text('加载中...')
              .fontSize(14)
              .fontColor('#666666')
              .margin({ top: 12 })
          }
          .justifyContent(FlexAlign.Center)
        }
        .width('100%')
        .height('100%')
        .backgroundColor('#FFFFFF')
      } else {
        this.MainContent()
      }
    }
    .width('100%')
    .height('100%')
    .linearGradient({
      angle: 180,
      colors: [
        ['#F8F9FA', 0.0],
        ['#E9ECEF', 1.0]
      ]
    })
  }

  @Builder
  MainContent() {
    Column() {
      // 顶部装饰背景
      Stack() {
        // 渐变背景
        Column()
          .width('100%')
          .height('100%')
          .linearGradient({
            angle: 135,
            colors: [
              ['#667eea', 0.0],
              ['#764ba2', 1.0]
            ]
          })

        // 顶部标题栏
        Row() {
          // 返回按钮
          Row() {
            Text('←')
              .fontSize(24)
              .fontColor('#FFFFFF')
          }
          .width(40)
          .height(40)
          .borderRadius(12)
          .backgroundColor('#FFFFFF20')
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            router.back();
          })

          Blank()

          // 标题
          Column() {
            Text('选择关卡')
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
              .textShadow({ radius: 4, color: '#00000030', offsetX: 0, offsetY: 2 })

            Text('Select Level')
              .fontSize(11)
              .fontColor('#FFFFFF')
              .opacity(0.8)
              .margin({ top: 2 })
          }
          .alignItems(HorizontalAlign.Center)

          Blank()

          // 占位，保持居中
          Row()
            .width(40)
            .height(40)
        }
        .width('100%')
        .height('100%')
        .padding({ left: 20, right: 20 })
      }
      .width('100%')
      .height(100)

      // 关卡网格
      Scroll() {
        Grid() {
          ForEach(this.levels, (level: Level) => {
            GridItem() {
              this.LevelCard(level)
            }
          }, (level: Level) => level.id.toString())
        }
        .columnsTemplate('1fr 1fr')
        .rowsGap(16)
        .columnsGap(16)
        .padding(20)
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
    }
    .width('100%')
    .height('100%')
  }
}

