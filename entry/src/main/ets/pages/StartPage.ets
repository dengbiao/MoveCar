/**
 * 开始界面
 */
import router from '@ohos.router';
import { AudioManager } from '../utils/AudioManager';

@CustomDialog
struct SettingsDialog {
  controller: CustomDialogController;
  @State musicEnabled: boolean = AudioManager.getInstance().isMusicEnabled();
  @State soundEnabled: boolean = AudioManager.getInstance().isSoundEnabled();

  build() {
    Column({ space: 24 }) {
      Text('游戏设置')
        .fontSize(24)
        .fontWeight(700)
        .fontColor('#333333')
        .margin({ top: 10 })

      Column({ space: 16 }) {
        // 背景音乐
        Row() {
          Row({ space: 12 }) {
            Text('🎵')
              .fontSize(24)
            Text('背景音乐')
              .fontSize(18)
              .fontColor('#333333')
          }
          Toggle({ type: ToggleType.Switch, isOn: this.musicEnabled })
            .selectedColor('#FF6B6B')
            .onChange((isOn: boolean) => {
              this.musicEnabled = isOn;
              AudioManager.getInstance().setMusicEnabled(isOn);
            })
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)

        // 音效
        Row() {
          Row({ space: 12 }) {
            Text('🔊')
              .fontSize(24)
            Text('操作音效')
              .fontSize(18)
              .fontColor('#333333')
          }
          Toggle({ type: ToggleType.Switch, isOn: this.soundEnabled })
            .selectedColor('#FF6B6B')
            .onChange((isOn: boolean) => {
              this.soundEnabled = isOn;
              AudioManager.getInstance().setSoundEnabled(isOn);
            })
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
      }
      .width('100%')
      .padding({ left: 16, right: 16 })

      Button('关闭', { type: ButtonType.Capsule })
        .width('60%')
        .height(48)
        .backgroundColor('#FF6B6B')
        .onClick(() => {
          this.controller.close();
        })
        .margin({ bottom: 10 })
    }
    .width('90%')
    .padding(24)
    .backgroundColor('#FFFFFF')
    .borderRadius(20)
  }
}

@Entry
@Component
struct StartPage {
  @State buttonScale: number = 1.0;
  @State playButtonPressed: boolean = false;
  @State car1X: number = -100;
  @State car2X: number = 400;
  @State titleOpacity: number = 0;
  @State titleTranslateY: number = -20;

  settingsDialog: CustomDialogController = new CustomDialogController({
    builder: SettingsDialog(),
    autoCancel: true,
    alignment: DialogAlignment.Center,
    customStyle: true
  });

  aboutToAppear() {
    this.startAnimations();
    // 播放 BGM
    AudioManager.getInstance().playBgm('bgm.mp3');
  }

  startAnimations() {
    // 标题入场动画
    animateTo({
      duration: 1000,
      curve: Curve.EaseOut,
      delay: 200
    }, () => {
      this.titleOpacity = 1;
      this.titleTranslateY = 0;
    });

    this.moveCar1();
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
      // 背景 - 渐变背景
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 135,
          colors: [['#FF6B6B', 0], ['#4ECDC4', 1]]
        })

      // 装饰性背景小车
      Image($r('app.media.1_2_1'))
        .width(120)
        .height(60)
        .position({ x: this.car1X, y: '25%' })
        .opacity(0.2)
        .objectFit(ImageFit.Contain)

      Image($r('app.media.1_3_1'))
        .width(120)
        .height(60)
        .position({ x: this.car2X, y: '70%' })
        .opacity(0.15)
        .objectFit(ImageFit.Contain)
        .rotate({ angle: 180 })

      // 内容区域
      Column() {
        // 游戏 Logo / 装饰
        Column() {
          Stack() {
            Circle({ width: 140, height: 140 })
              .fill('#FFFFFF30')
              .blur(10)
            
            Image($r('app.media.1_2_10'))
              .width(150)
              .height(150)
              .objectFit(ImageFit.Contain)
              .shadow({ radius: 20, color: '#00000020', offsetY: 10 })
          }
          .margin({ bottom: $r('app.float.spacing_l') })
        }
        .opacity(this.titleOpacity)
        .translate({ y: this.titleTranslateY })

        // 游戏标题
        Column() {
          Text('极速解围')
            .fontSize(52)
            .fontWeight(700)
            .fontColor('#FFFFFF')
            .textShadow({
              radius: 10,
              color: '#00000020',
              offsetY: 4
            })
          
          Text('MOVE CAR PUZZLE')
            .fontSize(16)
            .fontWeight(400)
            .fontColor('#FFFFFF')
            .opacity(0.9)
            .letterSpacing(6)
            .margin({ top: $r('app.float.spacing_xs') })
        }
        .margin({ bottom: 100 })
        .opacity(this.titleOpacity)
        .translate({ y: this.titleTranslateY })

        // 按钮组
        Column({ space: 24 }) {
          // 开始按钮
          Button('开始挑战', { type: ButtonType.Capsule, stateEffect: true })
            .width(240)
            .height(64)
            .backgroundColor(this.playButtonPressed ? '#E05E5E' : '#FF6B6B')
            .fontSize(24)
            .fontWeight(600)
            .fontColor('#FFFFFF')
            .borderRadius($r('app.float.radius_l'))
            .shadow({
              radius: 16,
              color: '#FF6B6B40',
              offsetY: 8
            })
            .scale({ x: this.playButtonPressed ? 0.95 : 1.0, y: this.playButtonPressed ? 0.95 : 1.0 })
            .onTouch((event: TouchEvent) => {
              if (event.type === TouchType.Down) {
                this.playButtonPressed = true;
              } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
                this.playButtonPressed = false;
                if (event.type === TouchType.Up) {
                  router.pushUrl({ url: 'pages/LevelSelectPage' });
                }
              }
            })

          // 底部辅助按钮
          Row({ space: 48 }) {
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
    Column({ space: 8 }) {
      Stack() {
        Circle({ width: 56, height: 56 })
          .fill('#FFFFFF20')
        Text(icon)
          .fontSize(24)
      }
      .shadow({ radius: 8, color: '#00000010', offsetY: 2 })
      
      Text(label)
        .fontSize(14)
        .fontWeight(400)
        .fontColor('#FFFFFF')
        .opacity(0.9)
    }
    .onClick(() => {
      if (label === '设置') {
        this.settingsDialog.open();
      }
    })
  }
}

