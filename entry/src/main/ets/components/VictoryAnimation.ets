/**
 * 通关动画组件
 */
@Component
export struct VictoryAnimation {
  @State titleScale: number = 0.5;
  @State bgOpacity: number = 0;
  @State titleRotation: number = 0;
  @State starsScale: number[] = [0, 0, 0];
  @State confettiOpacity: number = 0;

  aboutToAppear() {
    this.startAnimation();
  }

  startAnimation() {
    // 主标题动画
    animateTo({
      duration: 800,
      curve: Curve.EaseOut
    }, () => {
      this.titleScale = 1.2;
      this.bgOpacity = 1;
    });

    // 旋转动画
    animateTo({
      duration: 1000,
      curve: Curve.EaseInOut,
      iterations: 2
    }, () => {
      this.titleRotation = 360;
    });

    // 星星动画（依次出现）
    for (let i = 0; i < 3; i++) {
      setTimeout(() => {
        animateTo({
          duration: 500,
          curve: Curve.EaseOut
        }, () => {
          this.starsScale[i] = 1.5;
        });
      }, 300 + i * 200);
    }

    // 彩带动画
    setTimeout(() => {
      animateTo({
        duration: 500
      }, () => {
        this.confettiOpacity = 1;
      });
    }, 500);
  }

  build() {
    Stack() {
      // 背景遮罩
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0, 0, 0, 0.7)')
        .opacity(this.bgOpacity)

      // 动画内容
      Column() {
        // 星星装饰
        Row() {
          ForEach([0, 1, 2], (index: number) => {
            Text('⭐')
              .fontSize(40)
              .scale({ x: this.starsScale[index], y: this.starsScale[index] })
              .margin({ left: 10, right: 10 })
          })
        }
        .margin({ bottom: 20 })

        // 胜利文字
        Text('恭喜通关！')
          .fontSize(48)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFD700')
          .scale({ x: this.titleScale, y: this.titleScale })
          .opacity(this.bgOpacity)
          .transform({ rotate: this.titleRotation })

        Text('Victory!')
          .fontSize(32)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .margin({ top: 16 })
          .opacity(this.bgOpacity)

        // 彩带效果
        Column() {
          ForEach([0, 1, 2, 3, 4], (index: number) => {
            Row() {
              ForEach([0, 1, 2, 3, 4, 5], () => {
                Column()
                  .width(8)
                  .height(20)
                  .backgroundColor(this.getRandomColor())
                  .margin(2)
                  .borderRadius(4)
              })
            }
            .margin({ top: 4, bottom: 4 })
          })
        }
        .width('100%')
        .height(200)
        .opacity(this.confettiOpacity)
        .margin({ top: 40 })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .height('100%')
  }

  getRandomColor(): string {
    const colors = ['#FF6B6B', '#4ECDC4', '#45B7D1', '#FFA07A', '#98D8C8', '#F7DC6F', '#BB8FCE'];
    return colors[Math.floor(Math.random() * colors.length)];
  }
}

