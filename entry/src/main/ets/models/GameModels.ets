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

  constructor(id: number, name: string, cars: Car[], targetCarId: number) {
    this.id = id;
    this.name = name;
    this.cars = cars;
    this.targetCarId = targetCarId;
  }
}

// 关卡数据
export class LevelData {
  static getLevels(): Level[] {
    const levels: Level[] = [];

    // 关卡1 (新关卡)
    const level1Cars: Car[] = [
        new Car(1, 0, 0, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_1'), false, '#90EE90'),
        new Car(2, 0, 1, 2, CarDirection.VERTICAL, $r('app.media.1_2_2'), false, '#D8BFD8'),
        new Car(3, 1, 1, 2, CarDirection.VERTICAL, $r('app.media.1_2_3'), false, '#ADD8E6'),
        new Car(10, 3, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_10'), true, '#FFD700'),
        new Car(5, 3, 3, 3, CarDirection.HORIZONTAL, $r('app.media.1_3_5'), false, '#FFA500'),
        new Car(6, 5, 0, 3, CarDirection.VERTICAL, $r('app.media.1_3_1'), false, '#FFFFFF'),
    ];
    levels.push(new Level(1, '关卡 1', level1Cars, 10));

    // 关卡2 (基于 127)
    const level2Cars: Car[] = [
      new Car(10, 3, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_10'), true, '#FFD700'),
      new Car(1, 0, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_1'), false, '#90EE90'),
      new Car(2, 2, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_2'), false, '#D8BFD8'),
      new Car(3, 4, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_3'), false, '#ADD8E6'),
      new Car(4, 5, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_4'), false, '#333333'),
      new Car(5, 1, 2, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_5'), false, '#ADD8E6'),
      new Car(6, 3, 2, 3, CarDirection.VERTICAL, $r('app.media.1_3_1'), false, '#333333'),
      new Car(7, 0, 3, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_6'), false, '#FFB6C1'),
      new Car(8, 1, 4, 2, CarDirection.VERTICAL, $r('app.media.1_2_7'), false, '#FFD700'),
      new Car(9, 4, 4, 2, CarDirection.VERTICAL, $r('app.media.1_2_8'), false, '#FFFFFF'),
    ];
    levels.push(new Level(2, '关卡 2', level2Cars, 10));

    // 关卡3 (基于 128)
    const level3Cars: Car[] = [
      new Car(10, 3, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_10'), true, '#FFD700'),
      new Car(1, 0, 0, 3, CarDirection.VERTICAL, $r('app.media.1_3_1'), false, '#333333'),
      new Car(2, 1, 1, 2, CarDirection.VERTICAL, $r('app.media.1_2_1'), false, '#D8BFD8'),
      new Car(3, 4, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_2'), false, '#ADD8E6'),
      new Car(4, 5, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_3'), false, '#90EE90'),
      new Car(5, 1, 0, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_4'), false, '#FFB6C1'),
      new Car(6, 2, 2, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_5'), false, '#FFA500'),
      new Car(7, 4, 2, 2, CarDirection.VERTICAL, $r('app.media.1_2_6'), false, '#FFD700'),
      new Car(8, 1, 3, 3, CarDirection.VERTICAL, $r('app.media.1_3_2'), false, '#333333'),
      new Car(9, 2, 3, 2, CarDirection.VERTICAL, $r('app.media.1_2_7'), false, '#FFFFFF'),
      new Car(11, 3, 5, 3, CarDirection.HORIZONTAL, $r('app.media.1_3_3'), false, '#E0E0E0'),
    ];
    levels.push(new Level(3, '关卡 3', level3Cars, 10));

    // 关卡4 (基于 129)
    const level4Cars: Car[] = [
      new Car(10, 3, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_10'), true, '#FFD700'),
      new Car(1, 0, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_1'), false, '#90EE90'),
      new Car(2, 1, 0, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_2'), false, '#D8BFD8'),
      new Car(3, 4, 1, 3, CarDirection.VERTICAL, $r('app.media.1_3_1'), false, '#333333'),
      new Car(4, 5, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_3'), false, '#ADD8E6'),
      new Car(5, 2, 1, 2, CarDirection.VERTICAL, $r('app.media.1_2_4'), false, '#FFA500'),
      new Car(6, 0, 3, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_5'), false, '#FFB6C1'),
      new Car(7, 2, 4, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_6'), false, '#FFFFFF'),
    ];
    levels.push(new Level(4, '关卡 4', level4Cars, 10));

    // 关卡5 (基于 130)
    const level5Cars: Car[] = [
      new Car(10, 3, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_10'), true, '#FFD700'),
      new Car(1, 0, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_1'), false, '#90EE90'),
      new Car(2, 1, 0, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_2'), false, '#D8BFD8'),
      new Car(3, 5, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_3'), false, '#ADD8E6'),
      new Car(4, 1, 1, 2, CarDirection.VERTICAL, $r('app.media.1_2_4'), false, '#FFA500'),
      new Car(5, 4, 1, 2, CarDirection.VERTICAL, $r('app.media.1_2_5'), false, '#FFD700'),
      new Car(6, 0, 3, 3, CarDirection.VERTICAL, $r('app.media.1_3_1'), false, '#333333'),
      new Car(7, 2, 4, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_6'), false, '#FFFFFF'),
      new Car(8, 4, 5, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_7'), false, '#E0E0E0'),
    ];
    levels.push(new Level(5, '关卡 5', level5Cars, 10));

    // 关卡6 (基于 131)
    const level6Cars: Car[] = [
      new Car(10, 3, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_10'), true, '#FFD700'),
      new Car(1, 0, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_1'), false, '#90EE90'),
      new Car(2, 1, 0, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_2'), false, '#D8BFD8'),
      new Car(3, 4, 1, 3, CarDirection.VERTICAL, $r('app.media.1_3_1'), false, '#333333'),
      new Car(4, 5, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_3'), false, '#ADD8E6'),
      new Car(5, 1, 3, 2, CarDirection.VERTICAL, $r('app.media.1_2_4'), false, '#FFA500'),
      new Car(6, 2, 4, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_5'), false, '#FFFFFF'),
    ];
    levels.push(new Level(6, '关卡 6', level6Cars, 10));

    // 关卡7 (基于 132)
    const level7Cars: Car[] = [
      new Car(10, 3, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_10'), true, '#FFD700'),
      new Car(1, 2, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_1'), false, '#90EE90'),
      new Car(2, 3, 2, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_2'), false, '#D8BFD8'),
      new Car(3, 5, 1, 2, CarDirection.VERTICAL, $r('app.media.1_2_3'), false, '#ADD8E6'),
      new Car(4, 0, 3, 2, CarDirection.VERTICAL, $r('app.media.1_2_4'), false, '#FFA500'),
      new Car(5, 2, 3, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_5'), false, '#FFB6C1'),
      new Car(6, 2, 4, 3, CarDirection.VERTICAL, $r('app.media.1_3_1'), false, '#333333'),
      new Car(7, 4, 4, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_6'), false, '#FFFFFF'),
    ];
    levels.push(new Level(7, '关卡 7', level7Cars, 10));

    // 关卡8 (基于 133)
    const level8Cars: Car[] = [
      new Car(10, 3, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_10'), true, '#FFD700'),
      new Car(1, 0, 0, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_1'), false, '#90EE90'),
      new Car(2, 4, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_2'), false, '#D8BFD8'),
      new Car(3, 0, 1, 2, CarDirection.VERTICAL, $r('app.media.1_2_3'), false, '#ADD8E6'),
      new Car(4, 5, 1, 2, CarDirection.VERTICAL, $r('app.media.1_2_4'), false, '#FFA500'),
      new Car(5, 1, 3, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_5'), false, '#FFB6C1'),
      new Car(6, 4, 3, 2, CarDirection.VERTICAL, $r('app.media.1_2_6'), false, '#FFD700'),
      new Car(7, 0, 4, 3, CarDirection.VERTICAL, $r('app.media.1_3_1'), false, '#333333'),
      new Car(8, 2, 5, 3, CarDirection.HORIZONTAL, $r('app.media.1_3_2'), false, '#FFFFFF'),
    ];
    levels.push(new Level(8, '关卡 8', level8Cars, 10));

    // 关卡9 (基于 134)
    const level9Cars: Car[] = [
      new Car(10, 3, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_10'), true, '#FFD700'),
      new Car(1, 2, 0, 3, CarDirection.HORIZONTAL, $r('app.media.1_3_1'), false, '#333333'),
      new Car(2, 0, 1, 2, CarDirection.VERTICAL, $r('app.media.1_2_1'), false, '#90EE90'),
      new Car(3, 4, 1, 2, CarDirection.VERTICAL, $r('app.media.1_2_2'), false, '#D8BFD8'),
      new Car(4, 5, 1, 2, CarDirection.VERTICAL, $r('app.media.1_2_3'), false, '#ADD8E6'),
      new Car(5, 1, 3, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_4'), false, '#FFA500'),
      new Car(6, 4, 3, 3, CarDirection.VERTICAL, $r('app.media.1_3_2'), false, '#333333'),
      new Car(7, 0, 4, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_5'), false, '#FFB6C1'),
    ];
    levels.push(new Level(9, '关卡 9', level9Cars, 10));

    // 关卡10 (基于 135)
    const level10Cars: Car[] = [
      new Car(10, 3, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_10'), true, '#FFD700'),
      new Car(1, 0, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_1'), false, '#90EE90'),
      new Car(2, 1, 0, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_2'), false, '#D8BFD8'),
      new Car(3, 5, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_3'), false, '#ADD8E6'),
      new Car(4, 4, 1, 3, CarDirection.VERTICAL, $r('app.media.1_3_1'), false, '#333333'),
      new Car(5, 1, 2, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_4'), false, '#FFA500'),
      new Car(6, 0, 3, 3, CarDirection.VERTICAL, $r('app.media.1_3_2'), false, '#333333'),
      new Car(7, 1, 5, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_5'), false, '#FFB6C1'),
    ];
    levels.push(new Level(10, '关卡 10', level10Cars, 10));

    // 关卡11 (基于 136)
    const level11Cars: Car[] = [
      new Car(10, 3, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_10'), true, '#FFD700'),
      new Car(1, 0, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_1'), false, '#90EE90'),
      new Car(2, 2, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_2'), false, '#D8BFD8'),
      new Car(3, 4, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_3'), false, '#ADD8E6'),
      new Car(4, 5, 0, 3, CarDirection.VERTICAL, $r('app.media.1_3_1'), false, '#333333'),
      new Car(5, 1, 1, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_4'), false, '#FFA500'),
      new Car(6, 2, 3, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_5'), false, '#FFB6C1'),
      new Car(7, 2, 4, 3, CarDirection.HORIZONTAL, $r('app.media.1_3_2'), false, '#FFD700'),
    ];
    levels.push(new Level(11, '关卡 11', level11Cars, 10));

    // 关卡12 (基于 137)
    const level12Cars: Car[] = [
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
    ];
    levels.push(new Level(12, '关卡 12', level12Cars, 10));

    // 关卡13 (基于 138)
    const level13Cars: Car[] = [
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
    ];
    levels.push(new Level(13, '关卡 13', level13Cars, 10));

    // 关卡14 (基于 139)
    const level14Cars: Car[] = [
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
    ];
    levels.push(new Level(14, '关卡 14', level14Cars, 10));

    // 关卡15 (基于 140)
    const level15Cars: Car[] = [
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
    ];
    levels.push(new Level(15, '关卡 15', level15Cars, 10));

    // 关卡16 (基于 141)
    const level16Cars: Car[] = [
      new Car(10, 3, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_10'), true, '#FFD700'),
      new Car(1, 0, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_1'), false, '#90EE90'),
      new Car(2, 1, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_2'), false, '#D8BFD8'),
      new Car(3, 4, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_3'), false, '#ADD8E6'),
      new Car(4, 5, 0, 3, CarDirection.VERTICAL, $r('app.media.1_3_1'), false, '#333333'),
      new Car(5, 2, 1, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_4'), false, '#FFA500'),
      new Car(6, 2, 3, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_5'), false, '#FFB6C1'),
      new Car(7, 2, 4, 3, CarDirection.HORIZONTAL, $r('app.media.1_3_2'), false, '#FFD700'),
      new Car(8, 0, 5, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_6'), false, '#FFFFFF'),
    ];
    levels.push(new Level(16, '关卡 16', level16Cars, 10));

    // 关卡17 (基于 142)
    const level17Cars: Car[] = [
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
    ];
    levels.push(new Level(17, '关卡 17', level17Cars, 10));

    // 关卡18 (基于 143)
    const level18Cars: Car[] = [
      new Car(10, 3, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_10'), true, '#FFD700'),
      new Car(1, 4, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_1'), false, '#90EE90'),
      new Car(2, 5, 0, 2, CarDirection.VERTICAL, $r('app.media.1_2_2'), false, '#D8BFD8'),
      new Car(3, 0, 1, 3, CarDirection.VERTICAL, $r('app.media.1_3_1'), false, '#333333'),
      new Car(4, 1, 1, 2, CarDirection.VERTICAL, $r('app.media.1_2_3'), false, '#ADD8E6'),
      new Car(5, 4, 2, 2, CarDirection.VERTICAL, $r('app.media.1_2_4'), false, '#FFA500'),
      new Car(6, 0, 4, 2, CarDirection.HORIZONTAL, $r('app.media.1_2_5'), false, '#FFB6C1'),
      new Car(7, 2, 4, 3, CarDirection.HORIZONTAL, $r('app.media.1_3_2'), false, '#FFD700'),
      new Car(8, 5, 4, 2, CarDirection.VERTICAL, $r('app.media.1_2_6'), false, '#FFFFFF'),
    ];
    levels.push(new Level(18, '关卡 18', level18Cars, 10));

    // 关卡19 (基于 144)
    const level19Cars: Car[] = [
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
    ];
    levels.push(new Level(19, '关卡 19', level19Cars, 10));

    // 关卡20 (基于 145)
    const level20Cars: Car[] = [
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
    ];
    levels.push(new Level(20, '关卡 20', level20Cars, 10));

    return levels;
  }
}

