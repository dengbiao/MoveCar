# 关键修复：页面状态重置问题

## 🔴 严重问题

用户报告的现象：
- **图1（通关后自动进入关卡2）**: 车辆布局错乱，步数显示0
- **图2（从关卡列表点击进入关卡2）**: 车辆布局不同，步数显示3

这说明：**页面实例被复用，状态没有完全重置**！

## 🔍 根本原因

在HarmonyOS/ArkTS中，当使用以下方式切换页面时：
```typescript
// ❌ 错误方式：直接修改状态
this.levelId = nextLevelId;
this.initLevel();
```

**页面实例会被复用**，导致：
1. `aboutToAppear()` 不会被重新调用
2. 旧的状态数据残留
3. 车辆位置数据污染

## ✅ 解决方案

### 修复1：使用 `router.replaceUrl()` 强制页面重新加载

**修改前**：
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

**修改后**：
```typescript
async onNextLevel() {
  if (this.currentLevel && this.levelId < 5) {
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
    router.back();
  }
}
```

**关键点**：
- ✅ 使用 `router.replaceUrl()` 替换当前页面
- ✅ 强制触发页面销毁和重新创建
- ✅ `aboutToAppear()` 会被重新调用
- ✅ 所有状态完全重置

---

### 修复2：添加 `aboutToDisappear()` 生命周期清理

```typescript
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
```

**作用**：
- 在页面销毁时清理所有状态
- 防止内存泄漏
- 确保下次进入时是干净状态

---

### 修复3：增强日志输出

```typescript
async aboutToAppear() {
  console.log('========== GamePage aboutToAppear ==========');
  // ...
  console.log(`路由参数: levelId = ${this.levelId}`);
  // ...
  console.log(`========== 进入关卡 ${this.levelId} 完成 ==========`);
}
```

**便于调试**：通过控制台日志可以清楚看到页面生命周期的执行。

---

## 🎯 修复后的执行流程

### 场景1：从关卡选择页面进入关卡2
```
1. router.pushUrl('pages/GamePage', {levelId: 2})
2. GamePage实例创建
3. aboutToAppear()
   ├─ 获取路由参数: levelId = 2
   ├─ 清空所有状态: cars=[], grid=[], moves=0
   └─ initLevel(2)
4. 显示关卡2初始布局
```

### 场景2：通关关卡1后进入关卡2
```
1. checkVictory() 触发通关
2. 点击"下一关"按钮
3. onNextLevel()
   └─ router.replaceUrl('pages/GamePage', {levelId: 2})
4. 当前GamePage实例销毁
   └─ aboutToDisappear() 清理状态
5. 新的GamePage实例创建
6. aboutToAppear()
   ├─ 获取路由参数: levelId = 2
   ├─ 清空所有状态: cars=[], grid=[], moves=0
   └─ initLevel(2)
7. 显示关卡2初始布局
```

**结果**：两种方式完全一致！✨

---

## 📋 预期的关卡2初始布局

```
   0  1  2  3  4  5
0  粉 紫  .  蓝  .  橙 
1  粉 紫  .  蓝  .  橙 
2  🚓 🚓  .  蓝  .  .   ← 警车在左侧
3  绿 金 金  .  .  . 
4  绿  .  .  .  白  . 
5  .  .  .  .  白  . 
```

**关键特征**：
- ✅ 警车在左上角第三行：位置(0,2)
- ✅ 步数显示：0步
- ✅ 车辆总数：8辆
- ✅ 没有黄色车辆在底部中间（那是关卡1的布局）

---

## 🔍 如何验证修复

### 1. 查看控制台日志

**从关卡选择进入**：
```
========== GamePage aboutToAppear ==========
路由参数: levelId = 2
=== initLevel: 初始化关卡 2 ===
关卡 2 车辆数量: 8
警车初始位置: (0, 2)
========== 进入关卡 2 完成 ==========
```

**通关后进入下一关**：
```
准备进入关卡 2
========== GamePage aboutToDisappear ==========
页面状态已清理
========== GamePage aboutToAppear ==========
路由参数: levelId = 2
=== initLevel: 初始化关卡 2 ===
关卡 2 车辆数量: 8
警车初始位置: (0, 2)
========== 进入关卡 2 完成 ==========
成功跳转到关卡 2
```

**注意**：通关后会看到 `aboutToDisappear` 和 `aboutToAppear` 都被调用。

---

### 2. 检查游戏画面

两种进入方式应该看到**完全相同**的画面：
- ✅ 步数显示：**0步**
- ✅ 警车位置：左上角第三行（两格红色车辆）
- ✅ 车辆分布：与上面的布局图一致
- ✅ 没有黄色车辆在中下部

---

## 🚨 如果问题依然存在

如果修复后仍然看到不同的布局，请检查：

1. **清除应用缓存**
   - 在设备上卸载应用
   - 重新安装并测试

2. **检查日志输出**
   - 确认 `aboutToDisappear` 被调用
   - 确认 `aboutToAppear` 被调用
   - 确认 `levelId` 参数正确

3. **检查路由配置**
   - 确保 `main_pages.json` 中有 `pages/GamePage` 路由

---

## 🎯 总结

### 问题
- 页面实例复用导致状态残留
- 不同进入方式看到不同的布局

### 解决方案
- ✅ 使用 `router.replaceUrl()` 强制重新创建页面
- ✅ 添加 `aboutToDisappear()` 清理状态
- ✅ 增强日志便于调试

### 效果
- ✅ 确保每次进入关卡都是全新状态
- ✅ 从任何途径进入都看到相同的初始布局
- ✅ 步数正确显示为0

---

**修复日期**: 2025-12-27  
**状态**: ✅ 关键修复已完成

