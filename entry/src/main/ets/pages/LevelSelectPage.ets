/**
 * 关卡选择界面
 */
import router from '@ohos.router';
import { LevelData, Level } from '../models/GameModels';

@Entry
@Component
struct LevelSelectPage {
  @State levels: Level[] = LevelData.getLevels();
  @State unlockedLevels: Set<number> = new Set([1]); // 默认解锁第一关

  aboutToAppear() {
    // 从本地存储加载已解锁关卡
    this.loadUnlockedLevels();
  }

  loadUnlockedLevels() {
    // 这里可以从本地存储读取已解锁关卡
    // 简化处理，默认解锁第一关
    this.unlockedLevels = new Set([1]);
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

  build() {
    Column() {
      // 标题栏
      Row() {
        Text('←')
          .fontSize(24)
          .fontColor('#FFFFFF')
          .onClick(() => {
            router.back();
          })

        Blank()

        Text('选择关卡')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')

        Blank()

        Blank()
          .width(24)
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#2196F3')

      // 关卡列表
      Grid() {
        ForEach(this.levels, (level: Level) => {
          GridItem() {
            Column() {
              if (this.isLevelUnlocked(level.id)) {
                // 已解锁关卡
                Stack() {
                  // 关卡背景
                  Column()
                    .width('100%')
                    .height('100%')
                    .backgroundColor('#FFFFFF')
                    .borderRadius(16)
                    .shadow({ radius: 10, color: '#22000000', offsetX: 4, offsetY: 4 })

                  // 装饰色块
                  Column()
                    .width('100%')
                    .height('40%')
                    .backgroundColor('#4CAF50')
                    .borderRadius({ topLeft: 16, topRight: 16 })
                    .alignSelf(ItemAlign.Start)

                  // 关卡内容
                  Column() {
                    Text(level.name)
                      .fontSize(22)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#333333')
                      .margin({ top: 20, bottom: 8 })

                    Text(`第 ${level.id} 关`)
                      .fontSize(14)
                      .fontColor('#666666')
                  }
                  .width('100%')
                  .height('100%')
                  .justifyContent(FlexAlign.Center)
                }
                .width('100%')
                .height('100%')
                .onClick(() => {
                  this.onLevelClick(level);
                })
              } else {
                // 未解锁关卡
                Stack() {
                  Column()
                    .width('100%')
                    .height('100%')
                    .backgroundColor('#E0E0E0')
                    .borderRadius(16)

                  Column() {
                    Text('🔒')
                      .fontSize(32)
                      .opacity(0.3)
                      .margin({ bottom: 8 })

                    Text('未解锁')
                      .fontSize(14)
                      .fontColor('#999999')
                  }
                  .width('100%')
                  .height('100%')
                  .justifyContent(FlexAlign.Center)
                }
                .width('100%')
                .height('100%')
                .opacity(0.8)
              }
            }
            .width('100%')
            .height(150)
            .padding(8)
          }
        }, (level: Level) => level.id.toString())
      }
      .columnsTemplate('1fr 1fr')
      .rowsGap(12)
      .columnsGap(12)
      .width('100%')
      .layoutWeight(1)
      .padding(16)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}

