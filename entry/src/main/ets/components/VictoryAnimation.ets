/**
 * 通关动画组件 - 专业极简 & 炫酷动效
 */
import router from '@ohos.router';
import { LevelData } from '../models/GameModels';

@Component
export struct VictoryAnimation {
  @Prop levelId: number = 1;
  @Prop moves: number = 0;
  
  @State titleScale: number = 0;
  @State bgOpacity: number = 0;
  @State cardOpacity: number = 0;
  @State cardScale: number = 0.8;
  @State starsScale: number[] = [0, 0, 0];
  @State starsRotate: number[] = [-30, -30, -30];
  @State showConfetti: boolean = false;
  @State nextButtonPressed: boolean = false;
  @State backButtonPressed: boolean = false;

  aboutToAppear() {
    this.startSequence();
  }

  startSequence() {
    // 1. 背景渐入 (柔和深色)
    animateTo({ duration: 400, curve: Curve.Sharp }, () => {
      this.bgOpacity = 1;
    });

    // 2. 卡片 Q 弹进入
    animateTo({ 
      duration: 800, 
      curve: Curve.Friction, 
      delay: 100
    }, () => {
      this.cardOpacity = 1;
      this.cardScale = 1;
    });

    // 3. 胜利标题“爆破”进入
    animateTo({ 
      duration: 600, 
      curve: Curve.Friction,
      delay: 300
    }, () => {
      this.titleScale = 1;
    });

    // 4. 星星弹性弹出
    for (let i = 0; i < 3; i++) {
      setTimeout(() => {
        animateTo({ 
          duration: 600, 
          curve: Curve.Friction
        }, () => {
          this.starsScale[i] = 1;
          this.starsRotate[i] = 0;
        });
      }, 600 + i * 150);
    }

    // 5. 触发彩带
    setTimeout(() => {
      this.showConfetti = true;
    }, 1000);
  }

  build() {
    Stack() {
      // 全屏模糊背景遮罩
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#00000095')
        .opacity(this.bgOpacity)
        .blur(10)

      // 结果呈现区域
      Column() {
        // 顶部可爱标题
        Text('太棒了！')
          .fontSize(52)
          .fontWeight(800)
          .fontColor('#FFFFFF')
          .scale({ x: this.titleScale, y: this.titleScale })
          .textShadow({ radius: 15, color: '#4ECDC4', offsetY: 4 })
          .margin({ bottom: 40 })

        // 核心成绩卡片 (圆润可爱风)
        Column() {
          // 星星荣誉栏
          Row() {
            ForEach([0, 1, 2], (index: number) => {
              Stack() {
                // 星星背后的云朵状底座
                Circle()
                  .width(70)
                  .height(70)
                  .fill(this.starsScale[index] > 0 ? '#E0F7F6' : '#F5F5F5')
                  .scale({ x: this.starsScale[index] * 1.2, y: this.starsScale[index] * 1.2 })
                
                Text('⭐')
                  .fontSize(44)
                  .scale({ x: this.starsScale[index], y: this.starsScale[index] })
                  .rotate({ angle: this.starsRotate[index] })
              }
              .margin({ left: 8, right: 8 })
            })
          }
          .margin({ top: -35, bottom: 20 })

          // 成绩信息
          Column({ space: 8 }) {
            Text('恭喜你通关啦')
              .fontSize(18)
              .fontWeight(600)
              .fontColor('#4ECDC4')
            
            Row() {
              Text(`${this.moves}`)
                .fontSize(96)
                .fontWeight(900)
                .fontColor('#FF6B6B')
              Text(' 步')
                .fontSize(20)
                .fontWeight(600)
                .fontColor($r('app.color.text_secondary'))
                .margin({ bottom: 10 })
            }
            .alignItems(VerticalAlign.Bottom)
            
            Text('这就是超能力！')
              .fontSize(14)
              .fontWeight(500)
              .fontColor($r('app.color.text_secondary'))
              .opacity(0.8)
          }
          .margin({ bottom: 40 })

          // 交互按钮 (糖果色圆润按钮)
          Column({ space: 16 }) {
            // 下一关按钮 (活力橙)
            Button('下一关', { type: ButtonType.Capsule })
              .width('75%')
              .height(64)
              .backgroundColor('#FFAD60')
              .fontColor('#FFFFFF')
              .fontSize(22)
              .fontWeight(700)
              .shadow({ radius: 20, color: '#FFAD6040', offsetY: 8 })
              .scale({ x: this.nextButtonPressed ? 0.92 : 1, y: this.nextButtonPressed ? 0.92 : 1 })
              .onTouch((event: TouchEvent) => {
                if (event.type === TouchType.Down) this.nextButtonPressed = true;
                if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
                  this.nextButtonPressed = false;
                  if (event.type === TouchType.Up) {
                    const totalLevels = LevelData.getLevels().length;
                    if (this.levelId < totalLevels) {
                      router.replaceUrl({
                        url: 'pages/GamePage',
                        params: { levelId: this.levelId + 1 }
                      });
                    } else {
                      router.back();
                    }
                  }
                }
              })

            // 选关按钮 (清新蓝)
            Button('返回地图', { type: ButtonType.Capsule })
              .width('75%')
              .height(56)
              .backgroundColor('#B2E0DF')
              .fontColor('#4ECDC4')
              .fontSize(18)
              .fontWeight(600)
              .scale({ x: this.backButtonPressed ? 0.92 : 1, y: this.backButtonPressed ? 0.92 : 1 })
              .onTouch((event: TouchEvent) => {
                if (event.type === TouchType.Down) this.backButtonPressed = true;
                if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
                  this.backButtonPressed = false;
                  if (event.type === TouchType.Up) {
                    router.back();
                  }
                }
              })
          }
          .margin({ bottom: 30 })
        }
        .width('88%')
        .backgroundColor('#FFFFFF')
        .borderRadius(40) // 极大圆角，更友好
        .shadow({ radius: 50, color: '#4ECDC420', offsetY: 15 })
        .opacity(this.cardOpacity)
        .scale({ x: this.cardScale, y: this.cardScale })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)

      // 炫酷彩带喷发效果
      if (this.showConfetti) {
        ConfettiEffect()
      }
    }
    .width('100%')
    .height('100%')
  }
}

/**
 * 炫酷彩带装饰组件
 */
@Component
struct ConfettiEffect {
  @State particles: number[] = [];

  aboutToAppear() {
    for (let i = 0; i < 40; i++) {
      this.particles.push(i);
    }
  }

  build() {
    Stack() {
      ForEach(this.particles, (i: number) => {
        ConfettiPiece({ index: i })
      }, (i: number) => i.toString())
    }
    .width('100%')
    .height('100%')
    .hitTestBehavior(HitTestMode.None)
  }
}

@Component
struct ConfettiPiece {
  @Prop index: number;
  @State x: number = 50;
  @State y: number = 50;
  @State pOpacity: number = 1;
  @State pScale: number = 1;
  @State pRotate: number = 0;

  aboutToAppear() {
    // 随机喷发路径
    const angle: number = Math.random() * Math.PI * 2;
    const distance: number = 150 + Math.random() * 250;
    const targetX: number = 50 + Math.cos(angle) * (distance / 5); // 转换为百分比
    const targetY: number = 50 + Math.sin(angle) * (distance / 5);

    animateTo({
      duration: 1500 + Math.random() * 1000,
      curve: Curve.EaseOut,
    }, () => {
      this.x = targetX;
      this.y = targetY + 20; // 稍微下落
      this.pOpacity = 0;
      this.pScale = 0.5;
      this.pRotate = Math.random() * 720;
    });
  }

  build() {
    Circle({ width: 8, height: 8 })
      .fill(this.getRandomColor())
      .position({ x: `${this.x}%`, y: `${this.y}%` })
      .opacity(this.pOpacity)
      .scale({ x: this.pScale, y: this.pScale })
      .rotate({ angle: this.pRotate })
  }

  getRandomColor(): string {
    const colors = ['#FF6B6B', '#4ECDC4', '#FFD700', '#FF8C00', '#FFFFFF'];
    return colors[Math.floor(Math.random() * colors.length)];
  }
}
