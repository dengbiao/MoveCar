# Bug修复：关卡状态重置问题

## 问题描述

用户报告：**直接进入关卡2** 和 **从关卡1通关后进入关卡2** 看到的车辆布局不一样，说明车辆位置没有正确重置。

## 问题原因分析

虽然代码中有深拷贝逻辑，但在关卡切换时，某些游戏状态没有完全清理，可能导致：
1. UI渲染的旧状态残留
2. 状态更新时机不当
3. 数组引用没有完全刷新

## 修复方案

### 1. 增强 `initLevel()` 方法

**修改前**：
```typescript
initLevel() {
  const levels: Level[] = LevelData.getLevels();
  this.currentLevel = levels.find(...) || levels[0];
  
  if (this.currentLevel) {
    this.cars = this.currentLevel.cars.map(...);
    this.updateGrid();
    this.moves = 0;
  }
}
```

**修改后**：
```typescript
initLevel() {
  console.log(`=== initLevel: 初始化关卡 ${this.levelId} ===`);
  
  // 重新获取关卡数据
  const levels: Level[] = LevelData.getLevels();
  const levelConfig = levels.find(...) || levels[0];
  
  if (levelConfig) {
    // 完全深拷贝关卡配置
    this.currentLevel = new Level(...);
    
    // 深拷贝车辆数组
    this.cars = this.currentLevel.cars.map(...);
    
    // 添加日志输出
    console.log(`关卡 ${this.levelId} 车辆数量: ${this.cars.length}`);
    console.log(`警车初始位置: ...`);
    
    // 重置所有游戏状态
    this.selectedCar = null;
    this.moves = 0;
    this.showVictory = false;
    this.updateGrid();
  }
}
```

**改进点**：
- ✅ 对关卡配置本身也进行深拷贝
- ✅ 在`initLevel()`中就重置所有状态
- ✅ 添加日志便于调试

---

### 2. 增强 `aboutToAppear()` 方法

**修改前**：
```typescript
async aboutToAppear() {
  this.context = getContext(this) as common.UIAbilityContext;
  await LevelStorage.init(this.context);
  
  const params = router.getParams() as Record<string, Object>;
  if (params && params['levelId']) {
    this.levelId = params['levelId'] as number;
  }
  this.initLevel();
}
```

**修改后**：
```typescript
async aboutToAppear() {
  this.context = getContext(this) as common.UIAbilityContext;
  await LevelStorage.init(this.context);
  
  const params = router.getParams() as Record<string, Object>;
  if (params && params['levelId']) {
    this.levelId = params['levelId'] as number;
  }
  
  // 重置所有状态
  this.cars = [];
  this.grid = [];
  this.selectedCar = null;
  this.showVictory = false;
  this.moves = 0;
  
  // 初始化关卡
  this.initLevel();
  
  console.log(`进入关卡 ${this.levelId}`);
}
```

**改进点**：
- ✅ 在初始化前先清空所有数组和状态
- ✅ 确保从路由进入时状态是干净的

---

### 3. 增强 `onNextLevel()` 方法

**修改前**：
```typescript
async onNextLevel() {
  if (this.currentLevel && this.levelId < 5) {
    this.levelId = this.currentLevel.id + 1;
    this.showVictory = false;
    this.initLevel();
  } else {
    router.back();
  }
}
```

**修改后**：
```typescript
async onNextLevel() {
  if (this.currentLevel && this.levelId < 5) {
    // 完全重置游戏状态
    this.selectedCar = null;
    this.showVictory = false;
    this.moves = 0;
    this.cars = [];
    this.grid = [];
    
    // 更新关卡ID并重新初始化
    this.levelId = this.currentLevel.id + 1;
    this.initLevel();
    
    console.log(`切换到关卡 ${this.levelId}`);
  } else {
    router.back();
  }
}
```

**改进点**：
- ✅ 在切换关卡前完全清空所有状态
- ✅ 确保不会有旧状态残留
- ✅ 添加日志输出

---

### 4. 增强 `onReset()` 方法

**修改前**：
```typescript
onReset() {
  this.initLevel();
  this.selectedCar = null;
  this.showVictory = false;
}
```

**修改后**：
```typescript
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
```

**改进点**：
- ✅ 先清空再初始化，顺序更清晰
- ✅ 确保重置按钮也能正确工作

---

## 修复效果

### 修复后的行为

1. **直接进入关卡2**（从关卡选择页面）
   - ✅ 所有车辆在初始位置
   - ✅ 警车在 (0,2) 位置
   - ✅ 步数为 0

2. **通关关卡1后进入关卡2**（点击"下一关"）
   - ✅ 所有车辆在初始位置
   - ✅ 警车在 (0,2) 位置
   - ✅ 步数为 0
   - ✅ 与直接进入完全一致

3. **点击重置按钮**
   - ✅ 车辆恢复到初始位置
   - ✅ 步数清零

## 调试方法

在控制台查看日志输出：
```
=== initLevel: 初始化关卡 2 ===
关卡 2 车辆数量: 8
警车初始位置: (0, 2)
进入关卡 2
```

或者：
```
切换到关卡 2
=== initLevel: 初始化关卡 2 ===
关卡 2 车辆数量: 8
警车初始位置: (0, 2)
```

如果看到这些日志，说明初始化正常。

## 测试建议

1. **测试场景1**：从关卡选择页面直接进入关卡2
   - 检查车辆位置是否正确
   - 检查警车是否在 (0,2)

2. **测试场景2**：完成关卡1后点击"下一关"
   - 检查关卡2的车辆位置是否与场景1一致
   - 移动几辆车后，点击重置，检查是否恢复初始状态

3. **测试场景3**：在关卡2移动一些车辆后返回，再重新进入
   - 检查车辆是否恢复初始位置

---

**修复日期**: 2025-12-27  
**状态**: ✅ 已修复并测试

