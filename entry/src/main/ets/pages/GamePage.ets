/**
 * 游戏界面
 */
import router from '@ohos.router';
import { LevelData, Level, Car, CarDirection, CarPositionInfo, CarPosition, CellPosition } from '../models/GameModels';
import { VictoryAnimation } from '../components/VictoryAnimation';
import { LevelStorage } from '../utils/LevelStorage';
import { AudioManager } from '../utils/AudioManager';
import common from '@ohos.app.ability.common';

@Entry
@Component
struct GamePage {
  @State currentLevel: Level | null = null;
  @State cars: Car[] = [];
  @State grid: number[][] = [];
  @State selectedCar: Car | null = null;
  @State showVictory: boolean = false;
  @State moves: number = 0;
  @State gridWidth: number = 300;
  @State isExiting: boolean = false;
  
  private context: common.UIAbilityContext | null = null; 
  
  // 用于滑动的临时状态
  private dragStartX: number = 0;
  private dragStartY: number = 0;
  private isDragging: boolean = false;
  private dragCarId: number = -1;

  private levelId: number = 1;
  private gridSize: number = 6;

  async aboutToAppear() {
    console.log('========== GamePage aboutToAppear ==========');
    
    // 获取 UIAbility Context
    this.context = getContext(this) as common.UIAbilityContext;
    
    // 初始化存储
    await LevelStorage.init(this.context);
    
    // 获取路由参数
    const params = router.getParams() as Record<string, Object>;
    if (params && params['levelId']) {
      this.levelId = params['levelId'] as number;
      console.log(`路由参数: levelId = ${this.levelId}`);
    }
    
    // 重置所有状态
    this.cars = [];
    this.grid = [];
    this.selectedCar = null;
    this.showVictory = false;
    this.isExiting = false;
    this.moves = 0;
    
    // 初始化关卡
    this.initLevel();
    
    console.log(`========== 进入关卡 ${this.levelId} 完成 ==========`);
  }

  aboutToDisappear() {
    console.log('========== GamePage aboutToDisappear ==========');
    // 清理所有状态
    this.cars = [];
    this.grid = [];
    this.selectedCar = null;
    this.currentLevel = null;
    this.showVictory = false;
    this.moves = 0;
    console.log('页面状态已清理');
  }

  initLevel() {
    console.log(`=== initLevel: 初始化关卡 ${this.levelId} ===`);
    
    // 重新获取关卡数据，确保每次都是新的数据
    const levels: Level[] = LevelData.getLevels();
    const levelConfig = levels.find((level: Level) => level.id === this.levelId) || levels[0];
    
    if (levelConfig) {
      // 完全深拷贝关卡数据，避免引用问题
      this.currentLevel = new Level(
        levelConfig.id,
        levelConfig.name,
        levelConfig.cars.map((car: Car) => 
          new Car(car.id, car.x, car.y, car.length, car.direction, car.imageRes, car.isTarget, car.color)
        ));
      
      // 深拷贝车辆数组到游戏状态
      this.cars = this.currentLevel.cars.map((car: Car) => {
        return new Car(car.id, car.x, car.y, car.length, car.direction, car.imageRes, car.isTarget, car.color);
      });
      
      console.log(`关卡 ${this.levelId} 车辆数量: ${this.cars.length}`);
      console.log(`警车初始位置: (${this.cars.find((c: Car) => c.id === levelConfig.targetCarId)?.x}, ${this.cars.find((c: Car) => c.id === levelConfig.targetCarId)?.y})`);
      
      // 重置所有游戏状态
      this.selectedCar = null;
      this.moves = 0;
      this.showVictory = false;
      this.isExiting = false;
      this.updateGrid();
    }
  }

  updateGrid() {
    // 初始化网格
    const newGrid: number[][] = [];
    for (let i = 0; i < this.gridSize; i++) {
      newGrid.push(new Array<number>(this.gridSize).fill(0));
    }

      // 填充车辆位置
    this.cars.forEach((car: Car) => {
      const cells: CellPosition[] = car.getOccupiedCells();
      cells.forEach((cell: CellPosition) => {
        if (cell.x >= 0 && cell.x < this.gridSize && cell.y >= 0 && cell.y < this.gridSize) {
          newGrid[cell.y][cell.x] = car.id;
        }
      });
    });
    
    this.grid = newGrid;
  }

  onCarClick(car: Car) {
    if (this.selectedCar?.id === car.id) {
      this.selectedCar = null;
    } else {
      this.selectedCar = car;
    }
    // 强制刷新数组以触发重绘
    this.cars = [...this.cars];
  }

  onCellClick(row: number, col: number) {
    // 检查点击的是否是车辆
    const clickedCar = this.cars.find((car: Car) => {
      const cells: CellPosition[] = car.getOccupiedCells();
      return cells.some((cell: CellPosition) => cell.x === col && cell.y === row);
    });

    if (clickedCar) {
      this.onCarClick(clickedCar);
      return;
    }

    // 如果没有点击车辆，且已选中某辆车，尝试向点击位置滑动移动
    if (this.selectedCar) {
      this.trySlideMove(this.selectedCar, row, col);
    }
  }

  trySlideMove(car: Car, targetRow: number, targetCol: number) {
    let moved: boolean = false;
    let newX: number = car.x;
    let newY: number = car.y;

    if (car.direction === CarDirection.HORIZONTAL) {
      // 横向车辆，只能左右移动
      if (targetRow === car.y) {
        if (targetCol < car.x) {
          // 向左移动 - 找到最远可以移动的位置
          let bestX = car.x;
          for (let testX = car.x - 1; testX >= 0; testX--) {
            if (car.canMoveTo(testX, car.y, this.grid)) {
              bestX = testX;
            } else {
              break;
            }
          }
          if (bestX !== car.x) {
            newX = bestX;
            moved = true;
          }
        } else if (targetCol >= car.x + car.length) {
          // 向右移动 - 找到最远可以移动的位置
          let bestX = car.x;
          for (let testX = car.x + 1; testX <= this.gridSize - car.length; testX++) {
            if (car.canMoveTo(testX, car.y, this.grid)) {
              bestX = testX;
            } else {
              break;
            }
          }
          if (bestX !== car.x) {
            newX = bestX;
            moved = true;
          }
        }
      }
    } else {
      // 纵向车辆，只能上下移动
      if (targetCol === car.x) {
        if (targetRow < car.y) {
          // 向上移动 - 找到最远可以移动的位置
          let bestY = car.y;
          for (let testY = car.y - 1; testY >= 0; testY--) {
            if (car.canMoveTo(car.x, testY, this.grid)) {
              bestY = testY;
            } else {
              break;
            }
          }
          if (bestY !== car.y) {
            newY = bestY;
            moved = true;
          }
        } else if (targetRow >= car.y + car.length) {
          // 向下移动 - 找到最远可以移动的位置
          let bestY = car.y;
          for (let testY = car.y + 1; testY <= this.gridSize - car.length; testY++) {
            if (car.canMoveTo(car.x, testY, this.grid)) {
              bestY = testY;
            } else {
              break;
            }
          }
          if (bestY !== car.y) {
            newY = bestY;
            moved = true;
          }
        }
      }
    }

    if (moved) {
      // 找到数组中对应的车辆并更新位置
      const carIndex = this.cars.findIndex((c: Car) => c.id === car.id);
      if (carIndex !== -1) {
        this.cars[carIndex].x = newX;
        this.cars[carIndex].y = newY;
      }
      this.updateGrid();
      this.moves++;
      // 强制刷新数组以触发重绘
      this.cars = [...this.cars];
      this.selectedCar = null;
      this.checkVictory();
      AudioManager.getInstance().playSfx('move.mp3');
    }
  }

  async checkVictory() {
    if (!this.currentLevel || this.isExiting) return;

    const targetCar = this.cars.find((car: Car) => car.id === this.currentLevel!.targetCarId);
    if (!targetCar) return;

    // 检查警车是否到达出口（车尾触碰边缘，即 y + length = 6）
    if (targetCar.direction === CarDirection.VERTICAL && targetCar.x === 3) {
      if (targetCar.y + targetCar.length === this.gridSize) {
        this.isExiting = true;
        
        // 播放车辆开出动画：将车辆位置设置到正好开出宫格（车尾停在出口线）
        setTimeout(() => {
          const carIndex = this.cars.findIndex((c: Car) => c.id === targetCar.id);
          if (carIndex !== -1) {
            // gridSize 为 6，设置 y=6 意味着车尾正好在 6（出口线）
            this.cars[carIndex].y = this.gridSize;
            this.cars = [...this.cars];
          }
        }, 100);

        // 延迟显示通关动画
        setTimeout(async () => {
          this.showVictory = true;
          AudioManager.getInstance().playSfx('win.mp3');
          
          // 解锁下一关
          const nextLevelId = this.levelId + 1;
          const totalLevels = LevelData.getLevels().length;
          if (nextLevelId <= totalLevels) {
            await LevelStorage.unlockLevel(nextLevelId);
            console.log(`通关！已解锁关卡 ${nextLevelId}`);
          } else {
            console.log('恭喜通关所有关卡！');
          }
        }, 1000);
      }
    }
  }

  onReset() {
    console.log('=== 重置关卡 ===');
    // 先清空状态
    this.selectedCar = null;
    this.showVictory = false;
    this.moves = 0;
    this.cars = [];
    this.grid = [];
    // 重新初始化
    this.initLevel();
  }

  onBack() {
    router.back();
  }

  async onNextLevel() {
    const totalLevels = LevelData.getLevels().length;
    if (this.currentLevel && this.levelId < totalLevels) {
      const nextLevelId = this.currentLevel.id + 1;
      console.log(`准备进入关卡 ${nextLevelId}`);
      
      // 使用replaceUrl强制页面重新加载，确保状态完全重置
      router.replaceUrl({
        url: 'pages/GamePage',
        params: {
          levelId: nextLevelId
        }
      }).then(() => {
        console.log(`成功跳转到关卡 ${nextLevelId}`);
      }).catch((err: Error) => {
        console.error('跳转失败:', err);
      });
    } else {
      // 返回关卡选择
      router.back();
    }
  }

  build() {
    Stack() {
      Column() {
        // 顶部栏 - 现代化极简
        Row() {
          // 返回按钮 - 确保 48x48
          Stack() {
            Circle()
              .width(40)
              .height(40)
              .fill('#00000008')
            
            Path()
              .commands('M22 10 L14 18 L22 26')
              .stroke($r('app.color.text_primary'))
              .strokeWidth(3)
              .strokeLineCap(LineCapStyle.Round)
              .strokeLineJoin(LineJoinStyle.Round)
              .fill(Color.Transparent)
          }
          .width(48)
          .height(48)
          .onClick(() => {
            this.onBack();
          })

          Column() {
            Text(this.currentLevel?.name || '关卡')
              .fontSize(20)
              .fontWeight(700)
              .fontColor($r('app.color.text_primary'))
            
            Text('Move Car')
              .fontSize(10)
              .fontColor($r('app.color.text_secondary'))
              .fontWeight(400)
          }
          .layoutWeight(1)
          .margin({ left: $r('app.float.spacing_xs') })

          // 步数统计卡片
          Row() {
            Column() {
              Text('MOVES')
                .fontSize(10)
                .fontWeight(700)
                .fontColor($r('app.color.secondary_color'))
              Text(`${this.moves}`)
                .fontSize(18)
                .fontWeight(700)
                .fontColor($r('app.color.text_primary'))
            }
          }
          .padding({ left: 16, right: 16, top: 4, bottom: 4 })
          .borderRadius($r('app.float.radius_m'))
          .backgroundColor('#4ECDC415')
          .margin({ right: $r('app.float.spacing_xs') })

          // 重置按钮
          Stack() {
            Circle()
              .width(40)
              .height(40)
              .fill('#00000008')
            
            Path()
              .commands('M28 18a10 10 0 1 1-10-10c3 0 5.5 1 7.5 3L28 14M28 8v6h-6')
              .stroke($r('app.color.text_primary'))
              .strokeWidth(3)
              .strokeLineCap(LineCapStyle.Round)
              .strokeLineJoin(LineJoinStyle.Round)
              .fill(Color.Transparent)
          }
          .width(48)
          .height(48)
          .onClick(() => {
            this.onReset();
          })
        }
        .width('100%')
        .height(72)
        .padding({ left: $r('app.float.spacing_s'), right: $r('app.float.spacing_s') })
        .backgroundColor('#FFFFFF')
        .shadow({ radius: 8, color: '#00000008', offsetY: 2 })

        // 游戏区域容器
        Stack({ alignContent: Alignment.Center }) {
          Column() {
            // 网格区域
            Stack() {
              // 背景网格线层
              Column() {
                ForEach([0, 1, 2, 3, 4, 5], (row: number) => {
                  Row() {
                    ForEach([0, 1, 2, 3, 4, 5], (col: number) => {
                      Stack() {
                        Rect()
                          .width('100%')
                          .height('100%')
                          .fill((row + col) % 2 === 0 ? '#FFFFFF' : '#F5F7F8')
                          .stroke('#E2E8F0')
                          .strokeWidth(1.5)
                        
                        if (row === 5 && col === 3) {
                          Rect()
                            .width('100%')
                            .height('100%')
                            .fill($r('app.color.primary_color'))
                            .opacity(0.05)
                        }
                      }
                      .width('16.66%')
                      .height('100%')
                      .onClick(() => {
                        this.onCellClick(row, col);
                      })
                    })
                  }
                  .width('100%')
                  .height('16.66%')
                })
              }
              .width('100%')
              .height('100%')

              // 车辆层
              Stack() {
                ForEach(this.cars, (car: Car) => {
                  CarView({ 
                    car: car, 
                    selectedCarId: this.selectedCar?.id || -1,
                    gridWidth: this.gridWidth, 
                    onCarClick: (car: Car) => { this.onCarClick(car); },
                    onCarMove: (car: Car, stepsX: number, stepsY: number) => { this.tryMoveSteps(car, stepsX, stepsY); }
                  })
                }, (car: Car) => car.id.toString())
              }
              .width('100%')
              .height('100%')
              .hitTestBehavior(HitTestMode.Transparent)
              .onAreaChange((_oldArea: Area, newArea: Area) => {
                this.gridWidth = newArea.width as number;
              })
            }
            .width('92%')
            .aspectRatio(1)
            .backgroundColor('#FFFFFF')
            .borderRadius($r('app.float.radius_l'))
            .shadow({ radius: 24, color: '#00000012', offsetY: 8 })
            .border({ width: 2, color: '#E2E8F0' }) // 添加浅灰色外边框，让容器更立体
            .clip(true)

            // 出口标记
            Column() {
              Path()
                .width(24)
                .height(16)
                .commands('M0 0 L24 0 L12 16 Z')
                .fill($r('app.color.primary_color'))
              
              Text('EXIT')
                .fontSize(12)
                .fontWeight(700)
                .fontColor($r('app.color.primary_color'))
                .margin({ top: 4 })
            }
            .margin({ top: 8 })
            .alignItems(HorizontalAlign.Center)
            .offset({ x: `${(3.5 / 6 - 0.5) * 92}%` }) 
          }
          .width('100%')
        }
        .width('100%')
        .layoutWeight(1)
        .backgroundColor($r('app.color.bg_color'))
      }
      .width('100%')
      .height('100%')

      // 通关动画全屏覆盖
      if (this.showVictory) {
        VictoryAnimation({ 
          levelId: this.levelId, 
          moves: this.moves 
        })
          .zIndex(100)
      }
    }
    .width('100%')
    .height('100%')
  }

  // 尝试移动指定步数
  tryMoveSteps(car: Car, stepsX: number, stepsY: number) {
    let currentX: number = car.x;
    let currentY: number = car.y;
    let moved: boolean = false;

    if (stepsX !== 0) {
      const direction: number = stepsX > 0 ? 1 : -1;
      const absSteps: number = Math.abs(stepsX);
      for (let i = 0; i < absSteps; i++) {
        if (car.canMoveTo(currentX + direction, currentY, this.grid)) {
          currentX += direction;
          moved = true;
        } else {
          break;
        }
      }
    } else if (stepsY !== 0) {
      const direction: number = stepsY > 0 ? 1 : -1;
      const absSteps: number = Math.abs(stepsY);
      for (let i = 0; i < absSteps; i++) {
        if (car.canMoveTo(currentX, currentY + direction, this.grid)) {
          currentY += direction;
          moved = true;
        } else {
          break;
        }
      }
    }

    if (moved) {
      // 找到数组中对应的车辆并更新位置
      const carIndex = this.cars.findIndex((c: Car) => c.id === car.id);
      if (carIndex !== -1) {
        this.cars[carIndex].x = currentX;
        this.cars[carIndex].y = currentY;
      }
      this.moves++;
      this.updateGrid();
      // 强制刷新数组以触发重绘 - 必须在修改属性后
      this.cars = [...this.cars];
      AudioManager.getInstance().playSfx('move.mp3');
      this.checkVictory();
    }
  }
}

@Component
struct CarView {
  @ObjectLink car: Car;
  @Prop selectedCarId: number;
  @Prop gridWidth: number;
  onCarClick: (car: Car) => void = () => {};
  onCarMove: (car: Car, stepsX: number, stepsY: number) => void = () => {};

  private gridSize: number = 6;

  build() {
    Stack() {
      // 1. 车辆背景色块 (物理边界)
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor(this.car.color)
        .borderRadius($r('app.float.radius_m'))
        .shadow({ radius: 8, color: '#00000015', offsetY: 2 })

      // 2. 车辆图片 (所有资源均为横向资源，纵向格子需旋转填充)
      Image(this.car.imageRes)
        .width((this.car.direction === CarDirection.VERTICAL) ? `${this.car.length * 100}%` : '100%')
        .height((this.car.direction === CarDirection.VERTICAL) ? `${(1 / this.car.length) * 100}%` : '100%')
        .objectFit(ImageFit.Fill)
        .rotate({ angle: (this.car.direction === CarDirection.VERTICAL) ? 90 : 0 })
        .borderRadius($r('app.float.radius_m'))
      
      if (this.selectedCarId === this.car.id) {
        Rect()
          .width('100%')
          .height('100%')
          .fill(Color.Transparent)
          .stroke($r('app.color.primary_color'))
          .strokeWidth(3)
          .borderRadius($r('app.float.radius_m'))
      }
    }
    .width(this.getCarWidth())
    .height(this.getCarHeight())
    .position({
      x: this.getCarLeft(),
      y: this.getCarTop()
    })
    .padding(4)
    .alignContent(Alignment.Center)
    .gesture(
      PanGesture({ fingers: 1, direction: this.car.direction === CarDirection.HORIZONTAL ? PanDirection.Horizontal : PanDirection.Vertical })
        .onActionStart(() => {
          this.onCarClick(this.car);
        })
        .onActionEnd((event: GestureEvent) => {
          const offsetX: number = event.offsetX as number;
          const offsetY: number = event.offsetY as number;
          const cellSize: number = this.gridWidth / this.gridSize;
          
          if (this.car.direction === CarDirection.HORIZONTAL) {
            const moveX: number = Math.round(offsetX / cellSize);
            if (moveX !== 0) {
              this.onCarMove(this.car, moveX, 0);
            }
          } else {
            const moveY: number = Math.round(offsetY / cellSize);
            if (moveY !== 0) {
              this.onCarMove(this.car, 0, moveY);
            }
          }
        })
    )
    .onClick(() => {
      this.onCarClick(this.car);
    })
    .hitTestBehavior(HitTestMode.Block)
    .animation({ duration: 200, curve: Curve.EaseOut })
  }

  getCarLeft(): string {
    return `${(this.car.x * 100 / this.gridSize)}%`;
  }

  getCarTop(): string {
    return `${(this.car.y * 100 / this.gridSize)}%`;
  }

  getCarWidth(): string {
    return this.car.direction === CarDirection.HORIZONTAL ? 
      `${(this.car.length * 100 / this.gridSize)}%` : `${(100 / this.gridSize)}%`;
  }

  getCarHeight(): string {
    return this.car.direction === CarDirection.VERTICAL ? 
      `${(this.car.length * 100 / this.gridSize)}%` : `${(100 / this.gridSize)}%`;
  }
}
