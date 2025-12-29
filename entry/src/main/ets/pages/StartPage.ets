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
            .selectedColor('#4FACFE')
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
            .selectedColor('#4FACFE')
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
        .backgroundColor('#4FACFE')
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
      // 背景 - 渐变背景 (采用更高级的蓝紫色调)
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 135,
          colors: [['#667eea', 0], ['#764ba2', 1]]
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
            Image($r('app.media.1_2_10'))
              .width(180)
              .height(180)
              .objectFit(ImageFit.Contain)
              .shadow({ radius: 30, color: '#00000030', offsetY: 15 })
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
            .width(260)
            .height(72)
            .backgroundColor(this.playButtonPressed ? '#3D84FF' : '#4FACFE')
            .fontSize(26)
            .fontWeight(700)
            .fontColor('#FFFFFF')
            .borderRadius(36)
            .shadow({
              radius: 20,
              color: '#4FACFE40',
              offsetY: 10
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
        }
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)

      // 顶部设置按钮
      Button({ type: ButtonType.Normal }) {
        Image($r('app.media.ic_settings'))
          .width(26)
          .height(26)
          .fillColor('#E6FFFFFF') // 90% 不透明度的白色，更具系统质感
      }
      .width(44)
      .height(44)
      .backgroundColor(Color.Transparent)
      .borderRadius(8)
      .position({ x: '100%', y: 0 })
      .markAnchor({ x: '100%', y: 0 })
      .offset({ x: -20, y: 56 }) 
      .onClick(() => {
        this.settingsDialog.open();
      })
      .stateStyles({
        pressed: {
          .backgroundColor('#1AFFFFFF') // 极轻微的背景反馈
          .scale({ x: 0.95, y: 0.95 })
        },
        normal: {
          .backgroundColor(Color.Transparent)
          .scale({ x: 1, y: 1 })
        }
      })
    }
    .width('100%')
    .height('100%')
  }
}

