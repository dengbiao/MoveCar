/**
 * 开始界面
 */
import router from '@ohos.router';

@Entry
@Component
struct StartPage {
  @State buttonScale: number = 1.0;
  @State car1X: number = -100;
  @State car2X: number = 400;
  @State titleOpacity: number = 0;
  @State titleTranslateY: number = -20;

  aboutToAppear() {
    // 启动动画
    this.startAnimations();
  }

  startAnimations() {
    // 按钮缩放动画
    animateTo({
      duration: 1200,
      curve: Curve.EaseInOut,
      iterations: -1,
      playMode: PlayMode.Alternate
    }, () => {
      this.buttonScale = 1.1;
    });

    // 标题入场动画
    animateTo({
      duration: 1000,
      curve: Curve.EaseOut,
      delay: 200
    }, () => {
      this.titleOpacity = 1;
      this.titleTranslateY = 0;
    });

    // 背景小车动画 1
    this.moveCar1();
    // 背景小车动画 2
    this.moveCar2();
  }

  moveCar1() {
    this.car1X = -100;
    animateTo({
      duration: 8000,
      curve: Curve.Linear,
      iterations: -1,
      playMode: PlayMode.Normal
    }, () => {
      this.car1X = 500;
    });
  }

  moveCar2() {
    this.car2X = 500;
    animateTo({
      duration: 10000,
      curve: Curve.Linear,
      iterations: -1,
      playMode: PlayMode.Normal,
      delay: 1000
    }, () => {
      this.car2X = -200;
    });
  }

  build() {
    Stack() {
      // 背景
      Column() {
        Image($r('app.media.background'))
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Cover)
      }
      .width('100%')
      .height('100%')

      // 装饰性背景小车
      Image($r('app.media.1_2_1'))
        .width(120)
        .height(60)
        .position({ x: this.car1X, y: '20%' })
        .opacity(0.4)
        .objectFit(ImageFit.Contain)

      Image($r('app.media.1_3_1'))
        .width(120)
        .height(60)
        .position({ x: this.car2X, y: '75%' })
        .opacity(0.3)
        .objectFit(ImageFit.Contain)
        .rotate({ angle: 180 })

      // 渐变蒙层，增加层次感
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 180,
          colors: [['#00000000', 0], ['#00000066', 1]]
        })

      // 内容区域
      Column() {
        // 游戏 Logo / 装饰
        Column() {
          Stack() {
            Circle({ width: 150, height: 150 })
              .fill('#FFFFFF20')
              .blur(20)
            
            Image($r('app.media.1_2_10'))
              .width(160)
              .height(160)
              .objectFit(ImageFit.Contain)
          }
          .margin({ bottom: 30 })
        }
        .opacity(this.titleOpacity)
        .translate({ y: this.titleTranslateY })

        // 游戏标题
        Column() {
          Text('极速解围')
            .fontSize(56)
            .fontWeight(FontWeight.Bolder)
            .fontColor('#FFFFFF')
            .fontStyle(FontStyle.Italic)
            .textShadow({
              radius: 15,
              color: '#4CAF50',
              offsetX: 0,
              offsetY: 0
            })
          
          Text('MOVE CAR PUZZLE')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor('#E0E0E0')
            .letterSpacing(4)
            .margin({ top: 8 })
        }
        .margin({ bottom: 80 })
        .opacity(this.titleOpacity)
        .translate({ y: this.titleTranslateY })

        // 按钮组
        Column({ space: 20 }) {
          // 开始按钮
          Stack() {
            Button()
              .width(240)
              .height(72)
              .backgroundColor('#4CAF50')
              .borderRadius(36)
              .shadow({
                radius: 20,
                color: '#4CAF5066',
                offsetX: 0,
                offsetY: 8
              })
            
            Text('开始挑战')
              .fontSize(28)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
          }
          .scale({ x: this.buttonScale, y: this.buttonScale })
          .onClick(() => {
            router.pushUrl({
              url: 'pages/LevelSelectPage'
            });
          })

          // 底部辅助按钮
          Row({ space: 40 }) {
            this.MenuIcon('⚙️', '设置')
            this.MenuIcon('🏆', '排行')
            this.MenuIcon('ℹ️', '关于')
          }
          .margin({ top: 40 })
        }
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  MenuIcon(icon: string, label: string) {
    Column({ space: 4 }) {
      Stack() {
        Circle({ width: 48, height: 48 })
          .fill('#FFFFFF20')
        Text(icon)
          .fontSize(24)
      }
      Text(label)
        .fontSize(12)
        .fontColor('#FFFFFF')
        .opacity(0.8)
    }
  }
}

