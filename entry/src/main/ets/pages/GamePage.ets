/**
 * 游戏界面
 */
import router from '@ohos.router';
import { LevelData, Level, Car, CarDirection, CarPositionInfo, CarPosition, CellPosition } from '../models/GameModels';
import { VictoryAnimation } from '../components/VictoryAnimation';

@Entry
@Component
struct GamePage {
  @State currentLevel: Level | null = null;
  @State cars: Car[] = [];
  @State grid: number[][] = [];
  @State selectedCar: Car | null = null;
  @State showVictory: boolean = false;
  @State moves: number = 0;
  @State carPositions: Map<number, CarPositionInfo> = new Map();
  @State gridWidth: number = 0;
  
  // 用于滑动的临时状态
  private dragStartX: number = 0;
  private dragStartY: number = 0;
  private isDragging: boolean = false;
  private dragCarId: number = -1;

  private levelId: number = 1;
  private gridSize: number = 6;

  aboutToAppear() {
    const params = router.getParams() as Record<string, Object>;
    if (params && params['levelId']) {
      this.levelId = params['levelId'] as number;
    }
    this.initLevel();
  }

  initLevel() {
    const levels: Level[] = LevelData.getLevels();
    this.currentLevel = levels.find((level: Level) => level.id === this.levelId) || levels[0];
    
    if (this.currentLevel) {
      // 深拷贝车辆数组
      this.cars = this.currentLevel.cars.map((car: Car) => {
        return new Car(car.id, car.x, car.y, car.length, car.direction, car.imageRes, car.isTarget, car.color);
      });
      this.updateGrid();
      this.updateCarPositions();
      this.moves = 0;
    }
  }

  updateCarPositions() {
    this.carPositions.clear();
    this.cars.forEach((car: Car) => {
      const pos: CarPosition = this.getCarPosition(car);
      if (pos.visible) {
        const positionInfo: CarPositionInfo = {
          left: pos.left,
          top: pos.top,
          width: pos.width,
          height: pos.height
        };
        this.carPositions.set(car.id, positionInfo);
      }
    });
  }

  updateGrid() {
    // 初始化网格
    this.grid = [];
    for (let i = 0; i < this.gridSize; i++) {
      this.grid.push(new Array<number>(this.gridSize).fill(0));
    }

    // 填充车辆位置
    this.cars.forEach((car: Car) => {
      const cells: CellPosition[] = car.getOccupiedCells();
      cells.forEach((cell: CellPosition) => {
        if (cell.x >= 0 && cell.x < this.gridSize && cell.y >= 0 && cell.y < this.gridSize) {
          this.grid[cell.y][cell.x] = car.id;
        }
      });
    });
    
    // 更新车辆位置信息
    this.updateCarPositions();
  }

  onCarClick(car: Car) {
    this.selectedCar = car;
  }

  onCellClick(row: number, col: number) {
    // 如果点击的是已选中的车辆，取消选择
    if (this.selectedCar) {
      const cells: CellPosition[] = this.selectedCar.getOccupiedCells();
      const isClickOnCar = cells.some((cell: CellPosition) => cell.x === col && cell.y === row);
      if (isClickOnCar) {
        this.selectedCar = null;
        return;
      }
    }

    // 如果没有选中车辆，检查点击的是否是车辆
    if (!this.selectedCar) {
      const clickedCar = this.cars.find((car: Car) => {
        const cells: CellPosition[] = car.getOccupiedCells();
        return cells.some((cell: CellPosition) => cell.x === col && cell.y === row);
      });
      if (clickedCar) {
        this.selectedCar = clickedCar;
        return;
      }
      return;
    }

    // 尝试移动选中的车辆
    this.trySlideMove(this.selectedCar, row, col);
  }

  trySlideMove(car: Car, targetRow: number, targetCol: number) {
    if (car.direction === CarDirection.HORIZONTAL) {
      // 横向车辆，只能左右移动
      if (targetRow === car.y) {
        if (targetCol < car.x) {
          // 向左移动 - 找到最远可以移动的位置
          let bestX = car.x;
          for (let newX = car.x - 1; newX >= 0; newX--) {
            if (car.canMoveTo(newX, car.y, this.grid)) {
              bestX = newX;
            } else {
              break;
            }
          }
          if (bestX !== car.x) {
            car.x = bestX;
            this.updateGrid();
            this.moves++;
            this.selectedCar = null;
            this.checkVictory();
          }
        } else if (targetCol >= car.x + car.length) {
          // 向右移动 - 找到最远可以移动的位置
          let bestX = car.x;
          for (let newX = car.x + 1; newX <= this.gridSize - car.length; newX++) {
            if (car.canMoveTo(newX, car.y, this.grid)) {
              bestX = newX;
            } else {
              break;
            }
          }
          if (bestX !== car.x) {
            car.x = bestX;
            this.updateGrid();
            this.moves++;
            this.selectedCar = null;
            this.checkVictory();
          }
        }
      }
    } else {
      // 纵向车辆，只能上下移动
      if (targetCol === car.x) {
        if (targetRow < car.y) {
          // 向上移动 - 找到最远可以移动的位置
          let bestY = car.y;
          for (let newY = car.y - 1; newY >= 0; newY--) {
            if (car.canMoveTo(car.x, newY, this.grid)) {
              bestY = newY;
            } else {
              break;
            }
          }
          if (bestY !== car.y) {
            car.y = bestY;
            this.updateGrid();
            this.moves++;
            this.selectedCar = null;
            this.checkVictory();
          }
        } else if (targetRow >= car.y + car.length) {
          // 向下移动 - 找到最远可以移动的位置
          let bestY = car.y;
          for (let newY = car.y + 1; newY <= this.gridSize - car.length; newY++) {
            if (car.canMoveTo(car.x, newY, this.grid)) {
              bestY = newY;
            } else {
              break;
            }
          }
          if (bestY !== car.y) {
            car.y = bestY;
            this.updateGrid();
            this.moves++;
            this.selectedCar = null;
            this.checkVictory();
          }
        }
      }
    }
  }

  checkVictory() {
    if (!this.currentLevel) return;

    const targetCar = this.cars.find((car: Car) => car.id === this.currentLevel!.targetCarId);
    if (!targetCar) return;

    // 检查警车是否到达出口（左侧边缘）
    if (targetCar.direction === CarDirection.HORIZONTAL) {
      if (targetCar.x === 0) {
        this.showVictory = true;
      }
    }
  }

  onReset() {
    this.initLevel();
    this.selectedCar = null;
    this.showVictory = false;
  }

  onBack() {
    router.back();
  }

  onNextLevel() {
    if (this.currentLevel && this.levelId < 5) {
      this.levelId = this.currentLevel.id + 1;
      this.showVictory = false;
      this.initLevel();
    } else {
      // 返回关卡选择
      router.back();
    }
  }

  build() {
    Stack() {
      Column() {
        // 顶部栏
        Row() {
          Image($r('app.media.foreground')) // 返回图标
            .width(30)
            .height(30)
            .onClick(() => {
              this.onBack();
            })
            .fillColor('#FFFFFF')

          Text(this.currentLevel?.name || '关卡')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .layoutWeight(1)
            .textAlign(TextAlign.Center)

          Row() {
            Text(`${this.moves}`)
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
            Text(' 步')
              .fontSize(14)
              .fontColor('#E0E0E0')
              .margin({ bottom: 2 })
          }
          .margin({ right: 16 })

          Image($r('app.media.foreground')) // 重置图标，暂时复用
            .width(24)
            .height(24)
            .onClick(() => {
              this.onReset();
            })
            .fillColor('#FFFFFF')
        }
        .width('100%')
        .height(64)
        .padding({ left: 16, right: 16 })
        .backgroundColor('#1976D2')
        .shadow({ radius: 10, color: '#33000000', offsetY: 5 })

        // 游戏区域容器
        Stack({ alignContent: Alignment.Center }) {
          // 右侧网格区域
          Stack() {
            // 背景网格线层
            Column() {
              ForEach([0, 1, 2, 3, 4, 5], (row: number) => {
                Row() {
                  ForEach([0, 1, 2, 3, 4, 5], (col: number) => {
                    Stack() {
                      // 格子背景 - 使用极高对比度的边框线
                      Rect()
                        .width('100%')
                        .height('100%')
                        .fill((row + col) % 2 === 0 ? '#FFFFFF' : '#F5F5F5')
                        .stroke('#444444') // 极深灰色，确保清晰
                        .strokeWidth(2.5)
                      
                      // row 2 col 0 的特别标识
                      if (row === 2 && col === 0) {
                        Image($r('app.media.foreground'))
                          .width('50%')
                          .height('50%')
                          .rotate({ angle: 180 })
                          .opacity(0.2)
                          .fillColor('#E53935')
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
            .backgroundColor('#E0E0E0')
            .border({ width: 6, color: '#808080' }) // 更粗的外边框
            .borderRadius(4)
            .onAreaChange((_oldArea: Area, newArea: Area) => {
              this.gridWidth = newArea.width as number;
            })

            // 车辆层 (与网格层完全重合)
            Stack() {
              ForEach(this.cars, (car: Car) => {
                this.buildCar(car, this.selectedCar, this.carPositions.get(car.id), 
                              this.gridWidth, 
                              () => { this.onCarClick(car); },
                              (stepsX: number, stepsY: number) => { this.tryMoveSteps(car, stepsX, stepsY); })
              }, (car: Car) => car.id.toString())
            }
            .width('100%')
            .height('100%')
            .hitTestBehavior(HitTestMode.Transparent)
          }
          .width('95%')
          .aspectRatio(1)
          .backgroundColor('#C0C0C0') // 更深的背景色
          .padding(10)
          .borderRadius(12)
          .shadow({ radius: 15, color: '#66000000', offsetX: 6, offsetY: 6 })
        }
        .width('100%')
        .layoutWeight(1)
        .backgroundColor('#F0F0F0')
      }
      .width('100%')
      .height('100%')

      // 通关动画
      if (this.showVictory) {
        Stack() {
          VictoryAnimation()

          // 按钮区域
          Column() {
            if (this.currentLevel && this.levelId < 5) {
              Button('下一关')
                .type(ButtonType.Capsule)
                .fontSize(20)
                .width(150)
                .height(50)
                .backgroundColor('#4CAF50')
                .onClick(() => {
                  this.onNextLevel();
                })
            }

            Button('返回')
              .type(ButtonType.Capsule)
              .fontSize(20)
              .width(150)
              .height(50)
              .backgroundColor('#2196F3')
              .margin({ top: 16 })
              .onClick(() => {
                this.onBack();
              })
          }
          .margin({ top: 400 })
        }
        .width('100%')
        .height('100%')
        .backgroundColor('#80000000')
      }
    }
    .width('100%')
    .height('100%')
  }

  // 计算车辆位置和大小
  getCarPosition(car: Car): CarPosition {
    let cells: CellPosition[] = car.getOccupiedCells();
    if (cells.length === 0) {
      const result: CarPosition = { left: '0%', top: '0%', width: '0%', height: '0%', visible: false };
      return result;
    }
    let firstCell: CellPosition = cells[0];
    
    if (firstCell.x < 0 || firstCell.x >= this.gridSize || 
        firstCell.y < 0 || firstCell.y >= this.gridSize) {
      const result: CarPosition = { left: '0%', top: '0%', width: '0%', height: '0%', visible: false };
      return result;
    }

    // 计算位置和大小（相对于父容器）
    let cellSizePercent: number = 100 / this.gridSize; // 约16.66%
    let leftPercent: number = (firstCell.x * cellSizePercent);
    let topPercent: number = (firstCell.y * cellSizePercent);
    let widthPercent: number = car.direction === CarDirection.HORIZONTAL ? 
                         (car.length * cellSizePercent) : cellSizePercent;
    let heightPercent: number = car.direction === CarDirection.VERTICAL ? 
                          (car.length * cellSizePercent) : cellSizePercent;
    
    const result: CarPosition = {
      left: `${leftPercent}%`,
      top: `${topPercent}%`,
      width: `${widthPercent}%`,
      height: `${heightPercent}%`,
      visible: true
    };
    return result;
  }

  @Builder
  buildCar(car: Car, selectedCar: Car | null, carPosition: CarPositionInfo | undefined, 
           gridWidth: number, onCarClick: () => void, onCarMove: (stepsX: number, stepsY: number) => void) {
    Stack() {
      // 1. 车辆背景色块 (物理边界)
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor(car.color)
        .borderRadius(8)
        .shadow({ radius: 4, color: '#33000000', offsetX: 2, offsetY: 2 })

      // 2. 车辆图片 (所有资源均为横向资源，纵向格子需旋转填充)
      Image(car.imageRes)
        // 关键点：如果是纵向，图片宽度设为容器宽度的 L 倍，高度设为容器高度的 1/L 倍
        .width((car.direction === CarDirection.VERTICAL) ? `${car.length * 100}%` : '100%')
        .height((car.direction === CarDirection.VERTICAL) ? `${(1 / car.length) * 100}%` : '100%')
        .objectFit(ImageFit.Fill)
        .rotate({ angle: (car.direction === CarDirection.VERTICAL) ? 90 : 0 })
        .borderRadius(8)
      
      if (selectedCar?.id === car.id) {
        Rect()
          .width('100%')
          .height('100%')
          .fill(Color.Transparent)
          .stroke('#FF0000')
          .strokeWidth(3)
          .borderRadius(8)
      }
    }
    .width(carPosition?.width || '0%')
    .height(carPosition?.height || '0%')
    .position({
      x: carPosition?.left || '0%',
      y: carPosition?.top || '0%'
    })
    .padding(4)
    .alignContent(Alignment.Center) // 确保旋转中心在格子正中央
    .gesture(
      PanGesture({ fingers: 1, direction: car.direction === CarDirection.HORIZONTAL ? PanDirection.Horizontal : PanDirection.Vertical })
        .onActionStart(() => {
          onCarClick();
        })
        .onActionEnd((event: GestureEvent) => {
          const offsetX: number = event.offsetX as number;
          const offsetY: number = event.offsetY as number;
          // 减去两侧各 6px 的边框
          const usableGridWidth: number = gridWidth - 12;
          const cellSize: number = usableGridWidth / 6;
          
          if (car.direction === CarDirection.HORIZONTAL) {
            // 增加灵敏度：只要移动超过 1/3 个格子就尝试移动
            const moveX: number = Math.round(offsetX / cellSize);
            if (moveX !== 0) {
              onCarMove(moveX, 0);
            }
          } else {
            const moveY: number = Math.round(offsetY / cellSize);
            if (moveY !== 0) {
              onCarMove(0, moveY);
            }
          }
        })
    )
    .onClick(() => {
      onCarClick();
    })
    .animation({ duration: 200, curve: Curve.EaseOut })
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
      car.x = currentX;
      car.y = currentY;
      this.moves++;
      this.updateGrid();
      this.checkVictory();
    }
  }
}
