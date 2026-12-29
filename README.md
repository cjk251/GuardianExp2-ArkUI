# 守护助手 UI（GuardianExp2）

《鸿蒙移动应用开发综合实训》实验二：**ArkUI 基础与 UI 设计实验**。

- 姓名：cjk
- 学号：24123132
- 专业：物联网工程技术（2024级1班）
- 学院：联合创新产业学院
- 工程包名：`com.cjk.guardianui`
- 开发环境：DevEco Studio 5.1、HarmonyOS SDK API 19、ArkTS
- 运行设备：Huawei_Phone 模拟器（1260×2720，520DPI，OpenHarmony 5.1）

## 一、实验目标

本实验使用 ArkUI 声明式开发范式完成“守护助手”的 UI 设计，重点练习 `@State`、`@Prop`、`@Provide`、`@Consume`、`@Watch` 等状态装饰器，以及 `Tabs`、`Text`、`Button`、`Row`、`Column`、`Flex`、`Scroll`、`Progress` 等基础组件的组合使用，并实现手机/平板宽度自适应。

## 二、页面与功能

| 页签 | 说明 |
| --- | --- |
| 首页 | 渐变头卡与个人信息、安全评分统计、今日守护卡片、核心页面 2×2 入口、界面适配提示 |
| 隐私空间 | 私密内容概览（12 项，相册 8/备忘 3/录音 1）、进入/退出隐私空间的状态切换、图案锁/指纹/人脸安全验证说明、隐私贴士 |
| 手机瘦身 | 可释放空间 2.6 GB 概览、清理进度条、一键清理/再次体检的交互状态切换、应用缓存/冗余照片/临时文件占用分析与清理建议 |
| 我的 | 个人身份卡、6 项设备信息展示卡片（型号、系统、屏幕尺寸、DPI、存储、电池）、最近刷新时间、偏好设置列表 |

## 三、技术要点

1. **Tabs 底部导航**：`Tabs({ barPosition: BarPosition.End, index: this.currentIndex })` 固定四个页签，自定义 `@Builder tabBar()` 渲染图标、文字与选中指示条。
2. **跨组件状态共享**：父组件 `Index` 以 `@Provide('currentIndex') @Watch('onTabChange')` 提供当前页签索引；`HomeTab` 通过 `@Consume('currentIndex')` 读取并修改索引，点击首页的“隐私空间/手机瘦身”快捷卡片即可切换对应页签，`@Watch` 回调同步刷新最后操作时间。
3. **父子单向同步**：`isWide`、`lastRefresh` 等由 `Index` 传递到各子页面（`@Prop`），子页面内部交互状态（`entered`、`cleaned`、`deviceRows`）由各自 `@State` 管理。
4. **响应式适配**：`aboutToAppear()` 使用 `display.getDefaultDisplaySync()` 计算屏幕逻辑宽度 `width / densityPixels`，大于等于 600vp 时判定为平板宽屏，页面左右留白由 16vp 调整为 40vp，并显示“平板 · 双列布局 / 手机 · 紧凑布局”提示。
5. **统一视觉主题**：定义青黛绿 `#0B6B5C`、亮青绿 `#13937F`、暖橙 `#EE8A3C`、背景 `#F1F6F4` 等主题色常量，统一圆角、阴影、渐变、字号与卡片风格。
6. **动效与反馈**：使用 `animateTo()` 驱动“进入隐私空间”和“一键清理”的状态动效，使用 `Progress` 展示清理进度，使用 `promptAction.showToast()` 反馈操作结果。

## 四、运行方式

1. 使用 DevEco Studio 打开本工程根目录，等待依赖同步完成。
2. 选择 `entry` 模块和 `Huawei_Phone` 模拟器（或真机），点击 Run 运行。
3. 在底部四个页签间切换，点击首页“隐私空间/手机瘦身”卡片可联动跳转；在“手机瘦身”页点击“一键清理”，可看到 2.6 GB 可释放空间变为 100% 已清理状态。

## 五、目录结构

```text
GuardianExp2/
├── AppScope/                         # 应用级配置与图标
├── entry/
│   └── src/main/
│       ├── ets/
│       │   ├── entryability/EntryAbility.ets
│       │   ├── entrybackupability/EntryBackupAbility.ets
│       │   └── pages/Index.ets       # 实验二核心 UI 代码（四个页签）
│       ├── resources/                # 字符串、颜色、图标与页面配置
│       └── module.json5
├── hvigor/                           # 构建配置
├── build-profile.json5
├── oh-package.json5
└── README.md
```

## 六、核心代码示例

```typescript
@Entry
@Component
struct Index {
  @Provide('currentIndex') @Watch('onTabChange') currentIndex: number = 0;
  @State isWide: boolean = false;
  @State lastRefresh: string = '--:--:--';

  aboutToAppear(): void {
    try {
      const d = display.getDefaultDisplaySync();
      this.isWide = d.width / d.densityPixels >= 600;
    } catch (err) {
      this.isWide = false;
    }
    this.updateRefresh();
  }

  build() {
    Column() {
      Tabs({ barPosition: BarPosition.End, index: this.currentIndex }) {
        TabContent() { HomeTab({ isWide: this.isWide, lastRefresh: this.lastRefresh }) }
          .tabBar(this.tabBar(0, '首页', '⌂'))
        TabContent() { PrivacyTab({ isWide: this.isWide }) }
          .tabBar(this.tabBar(1, '隐私空间', '◈'))
        TabContent() { SlimTab({ isWide: this.isWide }) }
          .tabBar(this.tabBar(2, '手机瘦身', '✦'))
        TabContent() { ProfileTab({ isWide: this.isWide, lastRefresh: this.lastRefresh }) }
          .tabBar(this.tabBar(3, '我的', '◎'))
      }
      .barHeight(72)
      .barMode(BarMode.Fixed)
      .scrollable(false)
      .onChange((index: number) => { this.currentIndex = index; })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(COLOR_BG)
  }
}
```

首页快捷卡片使用 `Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween })` 与 `ForEach` 排成 2×2 网格，点击后通过 `@Consume` 修改 `currentIndex` 完成页签联动：

```typescript
Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
  ForEach(this.quickItems, (item: QuickItem) => {
    this.quickCard(item)
  }, (item: QuickItem) => item.title)
}
```

“我的”页面用 `@State deviceRows` 保存设备信息数组，并通过 `ForEach` 渲染六张展示卡片；`@Prop lastRefresh` 负责同步显示最近刷新时间。

“手机瘦身”页用 `@State cleaned` 切换清理前后状态，`Progress` 和 `animateTo` 展示从 34% 到 100% 的清理反馈：

```typescript
Progress({ value: this.cleaned ? 100 : 34, total: 100, type: ProgressType.Linear })
  .width('100%')
  .height(8)
  .color(COLOR_WHITE)
  .backgroundColor('#40FFFFFF')
```

## 七、运行截图

截图位于 `docs/screenshots/`：

- `01_首页.png`：首页与底部四页签
- `02_隐私空间.png`：隐私空间主页
- `03_手机瘦身.png`：手机瘦身主页（清理前 34%）
- `03b_手机瘦身_已清理.png`：点击一键清理后的完成状态（100%）
- `04_我的.png`：我的页面与设备信息展示卡片