/**
 * 开始界面
 */
import router from '@ohos.router';

@Entry
@Component
struct StartPage {
  @State buttonScale: number = 1.0;

  aboutToAppear() {
    // 启动动画
    this.startAnimation();
  }

  startAnimation() {
    // 缩放动画
    animateTo({
      duration: 1500,
      curve: Curve.EaseInOut,
      iterations: -1,
      playMode: PlayMode.Alternate
    }, () => {
      this.buttonScale = 1.15;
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

      // 内容区域
      Column() {
        // 游戏标题
        Text('移车游戏')
          .fontSize(48)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .margin({ bottom: 20 })
          .shadow({
            radius: 10,
            color: '#000000',
            offsetX: 2,
            offsetY: 2
          })

        // 副标题
        Text('Move Car Puzzle')
          .fontSize(20)
          .fontColor('#E0E0E0')
          .margin({ bottom: 60 })

        // 开始按钮
        Button('开始游戏')
          .type(ButtonType.Capsule)
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .width(200)
          .height(60)
          .backgroundColor('#4CAF50')
          .onClick(() => {
            router.pushUrl({
              url: 'pages/LevelSelectPage',
              params: {}
            });
          })
          .scale({ x: this.buttonScale, y: this.buttonScale })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .height('100%')
  }
}

