/**
 * 游戏数据模型
 */

// 车辆方向
export enum CarDirection {
  HORIZONTAL = 0, // 横向
  VERTICAL = 1    // 纵向
}

// 格子坐标接口
export interface CellPosition {
  x: number;
  y: number;
}

// 车辆位置信息接口
export interface CarPositionInfo {
  left: string;
  top: string;
  width: string;
  height: string;
}

// 车辆位置信息接口（包含可见性）
export interface CarPosition extends CarPositionInfo {
  visible: boolean;
}

// 车辆信息
@Observed
export class Car {
  id: number = 0;              // 车辆ID
  x: number = 0;                // 起始X坐标 (0-5)
  y: number = 0;                // 起始Y坐标 (0-5)
  length: number = 2;           // 车辆长度 (2或3)
  direction: CarDirection = CarDirection.HORIZONTAL; // 车辆在格子的方向
  imageRes: Resource = $r('app.media.1_2_1'); // 图片资源
  isTarget: boolean = false;    // 是否是目标车辆（警车）
  color: string = '#FFFFFF';    // 车辆背景色

  constructor(id: number, x: number, y: number, length: number, 
              direction: CarDirection, imageRes: Resource, isTarget: boolean = false, 
              color: string = '#FFFFFF') {
    this.id = id;
    this.x = x;
    this.y = y;
    this.length = length;
    this.direction = direction;
    this.imageRes = imageRes;
    this.isTarget = isTarget;
    this.color = color;
  }

  // 获取车辆占用的所有格子
  getOccupiedCells(): CellPosition[] {
    const cells: CellPosition[] = [];
    for (let i = 0; i < this.length; i++) {
      if (this.direction === CarDirection.HORIZONTAL) {
        const cell: CellPosition = { x: this.x + i, y: this.y };
        cells.push(cell);
      } else {
        const cell: CellPosition = { x: this.x, y: this.y + i };
        cells.push(cell);
      }
    }
    return cells;
  }

  // 检查是否可以移动到指定位置
  canMoveTo(newX: number, newY: number, grid: number[][]): boolean {
    for (let i = 0; i < this.length; i++) {
      let cellX: number, cellY: number;
      if (this.direction === CarDirection.HORIZONTAL) {
        cellX = newX + i;
        cellY = newY;
      } else {
        cellX = newX;
        cellY = newY + i;
      }
      
      // 检查边界
      if (cellX < 0 || cellX >= 6 || cellY < 0 || cellY >= 6) {
        return false;
      }
      
      // 检查是否被其他车辆占用（除了自己）
      if (grid[cellY][cellX] !== 0 && grid[cellY][cellX] !== this.id) {
        return false;
      }
    }
    return true;
  }
}

// 关卡配置
export class Level {
  id: number = 0;
  name: string = '';
  cars: Car[] = [];
  targetCarId: number = 0; // 目标车辆ID（警车）

  constructor(id: number, name: string, cars: Car[]) {
    this.id = id;
    this.name = name;
    this.cars = cars;
    
    // 从车辆列表中查找目标车辆ID
    const targetCar = cars.find(car => car.isTarget);
    if (targetCar) {
      this.targetCarId = targetCar.id;
    }
  }
}

// 关卡数据
export class LevelData {
  static getLevels(): Level[] {
    const allLevelsCars: Car[][] = [
      // 关卡 1
      [
        new Car(1, 0, 0, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_1'), false, '#90EE90'),
        new Car(2, 0, 1, 2, CarDirection.VERTICAL, $r('app.media.1_2_2'), false, '#D8BFD8'),
        new Car(3, 1, 1, 2, CarDirection.VERTICAL, $r('app.media.1_2_3'), false, '#ADD8E6'),
        new Car(10, 3, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_10'), true, '#FFD700'),
        new Car(5, 3, 3, 3, CarDirection.HORIZONTAL, $r('app.media.1_3_5'), false, '#FFA500'),
        new Car(6, 5, 0, 3, CarDirection.VERTICAL, $r('app.media.1_3_1'), false, '#FFFFFF'),
      ],
      // 关卡 2
      [
        new Car(1, 0, 0, 3, CarDirection.VERTICAL, $r('app.media.1_3_1'), false, '#90EE90'),
        new Car(2, 1, 3, 3, CarDirection.VERTICAL, $r('app.media.1_3_2'), false, '#D8BFD8'),
        new Car(3, 1, 2, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_3'), false, '#ADD8E6'),
        new Car(10, 3, 1, 2, CarDirection.VERTICAL, $r('app.media.1_2_10'), true, '#FFD700'),
        new Car(5, 2, 3, 3, CarDirection.HORIZONTAL, $r('app.media.1_3_5'), false, '#FFA500'),
        new Car(6, 3, 5, 3, CarDirection.HORIZONTAL, $r('app.media.1_3_1'), false, '#FFFFFF'),
      ],
      // 关卡 3
      [
        new Car(10, 3, 1, 2, CarDirection.VERTICAL, $r('app.media.1_2_10'), true, '#FFD700'),
        new Car(2, 1, 1, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_2'), false, '#D8BFD8'),
        new Car(3, 1, 2, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_3'), false, '#ADD8E6'),
        new Car(4, 2, 5, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_4'), false, '#FFB6C1'),
        new Car(5, 1, 3, 3, CarDirection.VERTICAL, $r('app.media.1_3_5'), false, '#FFA500'),
        new Car(6, 5, 0, 3, CarDirection.VERTICAL, $r('app.media.1_3_1'), false, '#FFFFFF'),
        new Car(7, 3, 4, 3, CarDirection.HORIZONTAL, $r('app.media.1_3_2'), false, '#333333'),
      ],
      // 关卡 4
      [
        new Car(10, 3, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_10'), true, '#FFD700'),
        new Car(2, 1, 2, 2, CarDirection.VERTICAL, $r('app.media.1_2_2'), false, '#D8BFD8'),
        new Car(3, 1, 4, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_3'), false, '#ADD8E6'),
        new Car(4, 3, 4, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_4'), false, '#FFB6C1'),
        new Car(5, 1, 1, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_5'), false, '#FFA500'),
        new Car(6, 0, 0, 3, CarDirection.VERTICAL, $r('app.media.1_3_1'), false, '#FFFFFF'),
        new Car(7, 3, 2, 3, CarDirection.HORIZONTAL, $r('app.media.1_3_2'), false, '#333333'),
      ],
      // 关卡 5
      [
        new Car(10, 3, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_10'), true, '#FFD700'),
        new Car(2, 2, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_2'), false, '#D8BFD8'),
        new Car(3, 5, 1, 2, CarDirection.VERTICAL, $r('app.media.1_2_3'), false, '#ADD8E6'),
        new Car(4, 1, 2, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_4'), false, '#FFB6C1'),
        new Car(5, 3, 2, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_5'), false, '#FFA500'),
        new Car(6, 4, 3, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_1'), false, '#FFFFFF'),
        new Car(7, 4, 4, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_2'), false, '#333333'),
        new Car(8, 4, 0, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_3'), false, '#90EE90'),
        new Car(9, 1, 3, 3, CarDirection.VERTICAL, $r('app.media.1_3_4'), false, '#D8BFD8'),
      ],
      // 关卡 6
      [
        new Car(10, 3, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_10'), true, '#FFD700'),
        new Car(1, 0, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_1'), false, '#90EE90'),
        new Car(2, 1, 0, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_2'), false, '#D8BFD8'),
        new Car(3, 4, 1, 3, CarDirection.VERTICAL, $r('app.media.1_3_1'), false, '#333333'),
        new Car(4, 5, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_3'), false, '#ADD8E6'),
        new Car(5, 1, 3, 2, CarDirection.VERTICAL, $r('app.media.1_2_4'), false, '#FFA500'),
        new Car(6, 2, 4, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_5'), false, '#FFFFFF'),
      ],
      // 关卡 7
      [
        new Car(10, 3, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_10'), true, '#FFD700'),
        new Car(1, 2, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_1'), false, '#90EE90'),
        new Car(2, 3, 2, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_2'), false, '#D8BFD8'),
        new Car(3, 5, 1, 2, CarDirection.VERTICAL, $r('app.media.1_2_3'), false, '#ADD8E6'),
        new Car(4, 0, 3, 2, CarDirection.VERTICAL, $r('app.media.1_2_4'), false, '#FFA500'),
        new Car(5, 2, 3, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_5'), false, '#FFB6C1'),
        new Car(6, 2, 4, 3, CarDirection.VERTICAL, $r('app.media.1_3_1'), false, '#333333'),
        new Car(7, 4, 4, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_6'), false, '#FFFFFF'),
      ],
      // 关卡 8
      [
        new Car(10, 3, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_10'), true, '#FFD700'),
        new Car(1, 0, 0, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_1'), false, '#90EE90'),
        new Car(2, 4, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_2'), false, '#D8BFD8'),
        new Car(3, 0, 1, 2, CarDirection.VERTICAL, $r('app.media.1_2_3'), false, '#ADD8E6'),
        new Car(4, 5, 1, 2, CarDirection.VERTICAL, $r('app.media.1_2_4'), false, '#FFA500'),
        new Car(5, 1, 3, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_5'), false, '#FFB6C1'),
        new Car(6, 4, 3, 2, CarDirection.VERTICAL, $r('app.media.1_2_6'), false, '#FFD700'),
        new Car(7, 0, 4, 3, CarDirection.VERTICAL, $r('app.media.1_3_1'), false, '#333333'),
        new Car(8, 2, 5, 3, CarDirection.HORIZONTAL, $r('app.media.1_3_2'), false, '#FFFFFF'),
      ],
      // 关卡 9
      [
        new Car(10, 3, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_10'), true, '#FFD700'),
        new Car(1, 2, 0, 3, CarDirection.HORIZONTAL, $r('app.media.1_3_1'), false, '#333333'),
        new Car(2, 0, 1, 2, CarDirection.VERTICAL, $r('app.media.1_2_1'), false, '#90EE90'),
        new Car(3, 4, 1, 2, CarDirection.VERTICAL, $r('app.media.1_2_2'), false, '#D8BFD8'),
        new Car(4, 5, 1, 2, CarDirection.VERTICAL, $r('app.media.1_2_3'), false, '#ADD8E6'),
        new Car(5, 1, 3, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_4'), false, '#FFA500'),
        new Car(6, 4, 3, 3, CarDirection.VERTICAL, $r('app.media.1_3_2'), false, '#333333'),
        new Car(7, 0, 4, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_5'), false, '#FFB6C1'),
      ],
      // 关卡 10
      [
        new Car(10, 3, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_10'), true, '#FFD700'),
        new Car(1, 0, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_1'), false, '#90EE90'),
        new Car(2, 1, 0, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_2'), false, '#D8BFD8'),
        new Car(3, 5, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_3'), false, '#ADD8E6'),
        new Car(4, 4, 1, 3, CarDirection.VERTICAL, $r('app.media.1_3_1'), false, '#333333'),
        new Car(5, 1, 2, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_4'), false, '#FFA500'),
        new Car(6, 0, 3, 3, CarDirection.VERTICAL, $r('app.media.1_3_2'), false, '#333333'),
        new Car(7, 1, 5, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_5'), false, '#FFB6C1'),
      ],
      // 关卡 11
      [
        new Car(10, 3, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_10'), true, '#FFD700'),
        new Car(1, 0, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_1'), false, '#90EE90'),
        new Car(2, 2, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_2'), false, '#D8BFD8'),
        new Car(3, 4, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_3'), false, '#ADD8E6'),
        new Car(4, 5, 0, 3, CarDirection.VERTICAL, $r('app.media.1_3_1'), false, '#333333'),
        new Car(5, 1, 1, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_4'), false, '#FFA500'),
        new Car(6, 2, 3, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_5'), false, '#FFB6C1'),
        new Car(7, 2, 4, 3, CarDirection.HORIZONTAL, $r('app.media.1_3_2'), false, '#FFD700'),
      ],
      // 关卡 12
      [
        new Car(10, 3, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_10'), true, '#FFD700'),
        new Car(1, 0, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_1'), false, '#90EE90'),
        new Car(2, 2, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_2'), false, '#D8BFD8'),
        new Car(3, 4, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_3'), false, '#ADD8E6'),
        new Car(4, 5, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_4'), false, '#333333'),
        new Car(5, 1, 2, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_5'), false, '#FFA500'),
        new Car(6, 3, 2, 3, CarDirection.VERTICAL, $r('app.media.1_3_1'), false, '#333333'),
        new Car(7, 0, 3, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_6'), false, '#FFB6C1'),
        new Car(8, 1, 4, 2, CarDirection.VERTICAL, $r('app.media.1_2_7'), false, '#FFD700'),
        new Car(9, 4, 4, 2, CarDirection.VERTICAL, $r('app.media.1_2_8'), false, '#FFFFFF'),
      ],
      // 关卡 13
      [
        new Car(10, 3, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_10'), true, '#FFD700'),
        new Car(1, 0, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_1'), false, '#90EE90'),
        new Car(2, 1, 0, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_2'), false, '#D8BFD8'),
        new Car(3, 4, 0, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_3'), false, '#ADD8E6'),
        new Car(4, 5, 1, 2, CarDirection.VERTICAL, $r('app.media.1_2_4'), false, '#FFA500'),
        new Car(5, 0, 3, 2, CarDirection.VERTICAL, $r('app.media.1_2_5'), false, '#FFB6C1'),
        new Car(6, 1, 3, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_6'), false, '#FFD700'),
        new Car(7, 3, 3, 2, CarDirection.VERTICAL, $r('app.media.1_2_7'), false, '#FFFFFF'),
        new Car(8, 4, 2, 3, CarDirection.VERTICAL, $r('app.media.1_3_1'), false, '#333333'),
        new Car(9, 1, 5, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_8'), false, '#E0E0E0'),
      ],
      // 关卡 14
      [
        new Car(10, 3, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_10'), true, '#FFD700'),
        new Car(1, 0, 0, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_1'), false, '#90EE90'),
        new Car(2, 2, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_2'), false, '#D8BFD8'),
        new Car(3, 4, 0, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_3'), false, '#ADD8E6'),
        new Car(4, 5, 1, 2, CarDirection.VERTICAL, $r('app.media.1_2_4'), false, '#FFA500'),
        new Car(5, 0, 1, 2, CarDirection.VERTICAL, $r('app.media.1_2_5'), false, '#FFB6C1'),
        new Car(6, 1, 1, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_6'), false, '#FFD700'),
        new Car(7, 3, 2, 3, CarDirection.VERTICAL, $r('app.media.1_3_1'), false, '#333333'),
        new Car(8, 4, 3, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_7'), false, '#FFFFFF'),
        new Car(9, 0, 5, 3, CarDirection.HORIZONTAL, $r('app.media.1_3_2'), false, '#E0E0E0'),
      ],
      // 关卡 15
      [
        new Car(10, 3, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_10'), true, '#FFD700'),
        new Car(1, 0, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_1'), false, '#90EE90'),
        new Car(2, 1, 0, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_2'), false, '#D8BFD8'),
        new Car(3, 4, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_3'), false, '#ADD8E6'),
        new Car(4, 5, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_4'), false, '#FFA500'),
        new Car(5, 1, 2, 3, CarDirection.VERTICAL, $r('app.media.1_3_1'), false, '#333333'),
        new Car(6, 2, 3, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_5'), false, '#FFB6C1'),
        new Car(7, 4, 2, 3, CarDirection.VERTICAL, $r('app.media.1_3_2'), false, '#FFD700'),
        new Car(8, 0, 4, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_6'), false, '#FFFFFF'),
        new Car(9, 3, 5, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_7'), false, '#E0E0E0'),
      ],
      // 关卡 16
      [
        new Car(10, 3, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_10'), true, '#FFD700'),
        new Car(1, 0, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_1'), false, '#90EE90'),
        new Car(2, 1, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_2'), false, '#D8BFD8'),
        new Car(3, 4, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_3'), false, '#ADD8E6'),
        new Car(4, 5, 0, 3, CarDirection.VERTICAL, $r('app.media.1_3_1'), false, '#333333'),
        new Car(5, 2, 1, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_4'), false, '#FFA500'),
        new Car(6, 2, 3, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_5'), false, '#FFB6C1'),
        new Car(7, 2, 4, 3, CarDirection.HORIZONTAL, $r('app.media.1_3_2'), false, '#FFD700'),
        new Car(8, 0, 5, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_6'), false, '#FFFFFF'),
      ],
      // 关卡 17
      [
        new Car(10, 3, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_10'), true, '#FFD700'),
        new Car(1, 0, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_1'), false, '#90EE90'),
        new Car(2, 2, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_2'), false, '#D8BFD8'),
        new Car(3, 4, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_3'), false, '#ADD8E6'),
        new Car(4, 5, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_4'), false, '#333333'),
        new Car(5, 1, 2, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_5'), false, '#FFA500'),
        new Car(6, 3, 2, 3, CarDirection.VERTICAL, $r('app.media.1_3_1'), false, '#333333'),
        new Car(7, 0, 3, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_6'), false, '#FFB6C1'),
        new Car(8, 1, 4, 2, CarDirection.VERTICAL, $r('app.media.1_2_7'), false, '#FFD700'),
        new Car(9, 4, 4, 2, CarDirection.VERTICAL, $r('app.media.1_2_8'), false, '#FFFFFF'),
      ],
      // 关卡 18
      [
        new Car(10, 3, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_10'), true, '#FFD700'),
        new Car(1, 4, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_1'), false, '#90EE90'),
        new Car(2, 5, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_2'), false, '#D8BFD8'),
        new Car(3, 0, 1, 3, CarDirection.VERTICAL, $r('app.media.1_3_1'), false, '#333333'),
        new Car(4, 1, 1, 2, CarDirection.VERTICAL, $r('app.media.1_2_3'), false, '#ADD8E6'),
        new Car(5, 4, 2, 2, CarDirection.VERTICAL, $r('app.media.1_2_4'), false, '#FFA500'),
        new Car(6, 0, 4, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_5'), false, '#FFB6C1'),
        new Car(7, 2, 4, 3, CarDirection.HORIZONTAL, $r('app.media.1_3_2'), false, '#FFD700'),
        new Car(8, 5, 4, 2, CarDirection.VERTICAL, $r('app.media.1_2_6'), false, '#FFFFFF'),
      ],
      // 关卡 19
      [
        new Car(10, 3, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_10'), true, '#FFD700'),
        new Car(1, 0, 0, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_1'), false, '#90EE90'),
        new Car(2, 2, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_2'), false, '#D8BFD8'),
        new Car(3, 4, 0, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_3'), false, '#ADD8E6'),
        new Car(4, 5, 1, 2, CarDirection.VERTICAL, $r('app.media.1_2_4'), false, '#FFA500'),
        new Car(5, 0, 1, 2, CarDirection.VERTICAL, $r('app.media.1_2_5'), false, '#FFB6C1'),
        new Car(6, 1, 1, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_6'), false, '#FFD700'),
        new Car(7, 3, 2, 3, CarDirection.VERTICAL, $r('app.media.1_3_1'), false, '#333333'),
        new Car(8, 4, 2, 3, CarDirection.VERTICAL, $r('app.media.1_3_2'), false, '#FFFFFF'),
        new Car(9, 0, 5, 3, CarDirection.HORIZONTAL, $r('app.media.1_3_3'), false, '#E0E0E0'),
      ],
      // 关卡 20
      [
        new Car(10, 3, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_10'), true, '#FFD700'),
        new Car(1, 0, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_1'), false, '#90EE90'),
        new Car(2, 1, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_2'), false, '#D8BFD8'),
        new Car(3, 2, 0, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_3'), false, '#ADD8E6'),
        new Car(4, 4, 0, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_4'), false, '#FFA500'),
        new Car(5, 5, 0, 3, CarDirection.VERTICAL, $r('app.media.1_3_1'), false, '#333333'),
        new Car(6, 2, 1, 2, CarDirection.VERTICAL, $r('app.media.1_2_5'), false, '#FFB6C1'),
        new Car(7, 0, 3, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_6'), false, '#FFD700'),
        new Car(8, 2, 3, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_7'), false, '#FFFFFF'),
        new Car(9, 1, 4, 2, CarDirection.VERTICAL, $r('app.media.1_2_8'), false, '#E0E0E0'),
        new Car(11, 4, 4, 2, CarDirection.VERTICAL, $r('app.media.1_2_9'), false, '#D3D3D3'),
      ],
    ];

    return allLevelsCars.map((cars, index) => new Level(index + 1, `关卡 ${index + 1}`, cars));
  }
}

