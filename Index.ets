import { display, promptAction } from '@kit.ArkUI';

const COLOR_PRIMARY: string = '#0B6B5C';
const COLOR_PRIMARY_LIGHT: string = '#13937F';
const COLOR_ORANGE: string = '#EE8A3C';
const COLOR_BG: string = '#F1F6F4';
const COLOR_TEXT: string = '#172B26';
const COLOR_SUB: string = '#6B7F79';
const COLOR_LINE: string = '#E3ECE9';
const COLOR_MUTED: string = '#9AA9A5';
const COLOR_WHITE: string = '#FFFFFF';

interface QuickItem {
  icon: string;
  title: string;
  desc: string;
  tint: string;
  target: number;
}

interface InfoRow {
  label: string;
  value: string;
}

interface CleanItem {
  icon: string;
  title: string;
  desc: string;
  size: string;
  percent: number;
  tint: string;
}

interface SettingRow {
  icon: string;
  title: string;
  value: string;
}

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

  onTabChange(): void {
    this.updateRefresh();
  }

  updateRefresh(): void {
    const now = new Date();
    const h = now.getHours().toString().padStart(2, '0');
    const m = now.getMinutes().toString().padStart(2, '0');
    const s = now.getSeconds().toString().padStart(2, '0');
    this.lastRefresh = h + ':' + m + ':' + s;
  }

  @Builder
  tabBar(index: number, title: string, icon: string) {
    Column({ space: 3 }) {
      Text(icon)
        .fontSize(21)
        .fontColor(this.currentIndex === index ? COLOR_PRIMARY : COLOR_MUTED)
      Text(title)
        .fontSize(11)
        .fontWeight(this.currentIndex === index ? FontWeight.Bold : FontWeight.Regular)
        .fontColor(this.currentIndex === index ? COLOR_PRIMARY : COLOR_MUTED)
      Row()
        .width(this.currentIndex === index ? 18 : 0)
        .height(3)
        .backgroundColor(COLOR_PRIMARY)
        .borderRadius(2)
    }
    .width('100%')
    .height(64)
    .justifyContent(FlexAlign.Center)
  }

  build() {
    Column() {
      Tabs({ barPosition: BarPosition.End, index: this.currentIndex }) {
        TabContent() {
          HomeTab({ isWide: this.isWide, lastRefresh: this.lastRefresh })
        }
        .tabBar(this.tabBar(0, '首页', '⌂'))

        TabContent() {
          PrivacyTab({ isWide: this.isWide })
        }
        .tabBar(this.tabBar(1, '隐私空间', '◈'))

        TabContent() {
          SlimTab({ isWide: this.isWide })
        }
        .tabBar(this.tabBar(2, '手机瘦身', '✦'))

        TabContent() {
          ProfileTab({ isWide: this.isWide, lastRefresh: this.lastRefresh })
        }
        .tabBar(this.tabBar(3, '我的', '◎'))
      }
      .barHeight(72)
      .barMode(BarMode.Fixed)
      .scrollable(false)
      .backgroundColor(COLOR_BG)
      .onChange((index: number) => {
        this.currentIndex = index;
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(COLOR_BG)
  }
}

@Component
struct HomeTab {
  @Consume('currentIndex') currentIndex: number;
  @Prop isWide: boolean = false;
  @Prop lastRefresh: string = '';

  private quickItems: QuickItem[] = [
    { icon: '🛡', title: '隐私空间', desc: '加密相册与备忘', tint: '#E7EEF9', target: 1 },
    { icon: '✦', title: '手机瘦身', desc: '缓存与重复照片清理', tint: '#FFF0E1', target: 2 },
    { icon: '⚙', title: '硬件信息', desc: '设备与系统能力卡片', tint: '#E1F3EE', target: -1 },
    { icon: '⚡', title: '电池管家', desc: '电量估算与省电建议', tint: '#EAF1DD', target: -1 }
  ];

  @Builder
  quickCard(item: QuickItem) {
    Column() {
      Row() {
        Text(item.icon)
          .fontSize(22)
          .width(44)
          .height(44)
          .textAlign(TextAlign.Center)
          .backgroundColor(item.tint)
          .borderRadius(14)
        Blank()
        Text('›')
          .fontSize(20)
          .fontColor(COLOR_MUTED)
      }
      .width('100%')
      Text(item.title)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor(COLOR_TEXT)
        .margin({ top: 12 })
      Text(item.desc)
        .fontSize(11)
        .fontColor(COLOR_SUB)
        .margin({ top: 4 })
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
    }
    .width(this.isWide ? '48.5%' : '48.5%')
    .alignItems(HorizontalAlign.Start)
    .padding(14)
    .margin({ bottom: 10 })
    .backgroundColor(COLOR_WHITE)
    .borderRadius(20)
    .shadow({ radius: 10, color: '#140B6B5C', offsetY: 3 })
    .onClick(() => {
      if (item.target >= 0) {
        this.currentIndex = item.target;
      } else {
        promptAction.showToast({ message: item.title + '侧重设备能力展示，本实验重点完成 UI 与 Tabs 联动' });
      }
    })
  }

  @Builder
  statCard(label: string, value: string, sub: string, color: string) {
    Column() {
      Text(label)
        .fontSize(11)
        .fontColor(COLOR_SUB)
      Text(value)
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor(color)
        .margin({ top: 4 })
      Text(sub)
        .fontSize(10)
        .fontColor(COLOR_SUB)
        .margin({ top: 3 })
    }
    .alignItems(HorizontalAlign.Start)
    .layoutWeight(1)
    .padding(14)
    .backgroundColor(COLOR_WHITE)
    .borderRadius(18)
  }

  build() {
    Scroll() {
      Column() {
        Column() {
          Row() {
            Column() {
              Text('守护助手')
                .fontSize(24)
                .fontWeight(FontWeight.Bold)
                .fontColor(COLOR_WHITE)
              Text('ArkUI 基础与 UI 设计 · 实验二')
                .fontSize(12)
                .fontColor('#D6F0E9')
                .margin({ top: 5 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            Text('CJK · UI')
              .fontSize(11)
              .fontColor(COLOR_WHITE)
              .padding({ left: 9, right: 9, top: 5, bottom: 5 })
              .backgroundColor('#33FFFFFF')
              .borderRadius(12)
          }
          .width('100%')

          Row() {
            Column() {
              Text('你好，cjk')
                .fontSize(30)
                .fontWeight(FontWeight.Bold)
                .fontColor(COLOR_WHITE)
              Text('24123132 · 物联网工程技术')
                .fontSize(13)
                .fontColor('#E6FFF8')
                .margin({ top: 7 })
              Text('联合创新产业学院 · 1班')
                .fontSize(11)
                .fontColor('#BFE8DE')
                .margin({ top: 4 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            Text('CJ')
              .fontSize(26)
              .fontWeight(FontWeight.Bold)
              .fontColor(COLOR_PRIMARY)
              .width(62)
              .height(62)
              .textAlign(TextAlign.Center)
              .backgroundColor(COLOR_WHITE)
              .borderRadius(31)
          }
          .width('100%')
          .margin({ top: 22 })
          .alignItems(VerticalAlign.Center)
        }
        .width('100%')
        .padding(22)
        .linearGradient({ angle: 135, colors: [[COLOR_PRIMARY, 0], [COLOR_PRIMARY_LIGHT, 1]] })
        .borderRadius(28)
        .shadow({ radius: 16, color: '#330B6B5C', offsetY: 6 })

        Row({ space: 10 }) {
          this.statCard('安全评分', '92', '状态良好', COLOR_PRIMARY)
          this.statCard('权限就绪', '3/7', '待授权 4 项', COLOR_ORANGE)
          this.statCard('守护天数', '8', '连续使用', COLOR_PRIMARY)
        }
        .width('100%')
        .margin({ top: 12 })

        Row() {
          Text('今日守护')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(COLOR_TEXT)
          Blank()
          Text('实时状态')
            .fontSize(11)
            .fontColor(COLOR_PRIMARY)
            .padding({ left: 9, right: 9, top: 4, bottom: 4 })
            .backgroundColor('#E1F3EE')
            .borderRadius(10)
        }
        .width('100%')
        .margin({ top: 20, bottom: 10 })

        Row() {
          Text('🛡')
            .fontSize(24)
            .width(48)
            .height(48)
            .textAlign(TextAlign.Center)
            .backgroundColor('#E1F3EE')
            .borderRadius(15)
          Column() {
            Text('设备状态良好')
              .fontSize(17)
              .fontWeight(FontWeight.Bold)
              .fontColor(COLOR_TEXT)
            Text('权限与隐私空间均已就绪，今日无异常')
              .fontSize(11)
              .fontColor(COLOR_SUB)
              .margin({ top: 5 })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
          .margin({ left: 12 })
          Text('92分')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(COLOR_PRIMARY)
        }
        .width('100%')
        .padding(16)
        .backgroundColor(COLOR_WHITE)
        .borderRadius(20)
        .shadow({ radius: 8, color: '#100B6B5C', offsetY: 2 })

        Row() {
          Text('核心页面')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(COLOR_TEXT)
          Blank()
          Text('Tabs 联动')
            .fontSize(11)
            .fontColor(COLOR_SUB)
        }
        .width('100%')
        .margin({ top: 20, bottom: 10 })

        Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
          ForEach(this.quickItems, (item: QuickItem) => {
            this.quickCard(item)
          }, (item: QuickItem) => item.title)
        }
        .width('100%')

        Column() {
          Row() {
            Text('界面适配')
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor(COLOR_PRIMARY)
            Blank()
            Text(this.isWide ? '平板 · 双列布局' : '手机 · 紧凑布局')
              .fontSize(11)
              .fontColor(COLOR_PRIMARY)
          }
          .width('100%')
          Text('本页面使用 Tabs、自定义组件、@Provide/@Consume 与 @Watch 实现导航联动，并通过宽度检测切换双列/单列留白。')
            .fontSize(12)
            .fontColor(COLOR_SUB)
            .lineHeight(19)
            .margin({ top: 7 })
          Text('最近刷新：' + this.lastRefresh)
            .fontSize(11)
            .fontColor(COLOR_SUB)
            .margin({ top: 6 })
        }
        .alignItems(HorizontalAlign.Start)
        .width('100%')
        .padding(16)
        .margin({ top: 6 })
        .backgroundColor('#E8F4F0')
        .borderRadius(18)
      }
      .width('100%')
      .padding({ left: this.isWide ? 40 : 16, right: this.isWide ? 40 : 16, top: 18, bottom: 20 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
  }
}

@Component
struct PrivacyTab {
  @Prop isWide: boolean = false;
  @State entered: boolean = false;

  @Builder
  securityRow(icon: string, title: string, value: string, state: string, active: boolean) {
    Row() {
      Text(icon)
        .fontSize(20)
        .width(40)
        .height(40)
        .textAlign(TextAlign.Center)
        .backgroundColor(active ? '#E1F3EE' : '#F1F4F3')
        .borderRadius(12)
      Column() {
        Text(title)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor(COLOR_TEXT)
        Text(value)
          .fontSize(11)
          .fontColor(COLOR_SUB)
          .margin({ top: 3 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: 12 })
      Text(state)
        .fontSize(11)
        .fontWeight(FontWeight.Medium)
        .fontColor(active ? COLOR_PRIMARY : COLOR_SUB)
        .padding({ left: 9, right: 9, top: 4, bottom: 4 })
        .backgroundColor(active ? '#E1F3EE' : '#F1F4F3')
        .borderRadius(10)
      Text('›')
        .fontSize(18)
        .fontColor(COLOR_MUTED)
        .margin({ left: 6 })
    }
    .width('100%')
    .padding({ top: 10, bottom: 10 })
    .onClick(() => {
      promptAction.showToast({ message: title + '：' + state + '（界面演示）' })
    })
  }

  build() {
    Scroll() {
      Column() {
        Row() {
          Column() {
            Text('隐私空间')
              .fontSize(26)
              .fontWeight(FontWeight.Bold)
              .fontColor(COLOR_TEXT)
            Text('只有你能打开的加密空间')
              .fontSize(12)
              .fontColor(COLOR_SUB)
              .margin({ top: 5 })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
          Text('已开启')
            .fontSize(11)
            .fontColor(COLOR_PRIMARY)
            .padding({ left: 10, right: 10, top: 5, bottom: 5 })
            .backgroundColor('#E1F3EE')
            .borderRadius(11)
        }
        .width('100%')
        .margin({ top: 4, bottom: 14 })

        Column() {
          Row() {
            Text('🔒')
              .fontSize(28)
              .width(58)
              .height(58)
              .textAlign(TextAlign.Center)
              .backgroundColor('#22FFFFFF')
              .borderRadius(18)
            Column() {
              Text('12 项私密内容已保护')
                .fontSize(21)
                .fontWeight(FontWeight.Bold)
                .fontColor(COLOR_WHITE)
              Text('图案锁 · 指纹 · 本地加密')
                .fontSize(12)
                .fontColor('#D6F0E9')
                .margin({ top: 5 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            .margin({ left: 12 })
          }
          .width('100%')

          Row({ space: 8 }) {
            Column() {
              Text('8').fontSize(20).fontWeight(FontWeight.Bold).fontColor(COLOR_WHITE)
              Text('私密相册').fontSize(10).fontColor('#D6F0E9').margin({ top: 3 })
            }
            .layoutWeight(1)
            .padding(11)
            .backgroundColor('#22FFFFFF')
            .borderRadius(14)
            Column() {
              Text('3').fontSize(20).fontWeight(FontWeight.Bold).fontColor(COLOR_WHITE)
              Text('私密备忘').fontSize(10).fontColor('#D6F0E9').margin({ top: 3 })
            }
            .layoutWeight(1)
            .padding(11)
            .backgroundColor('#22FFFFFF')
            .borderRadius(14)
            Column() {
              Text('1').fontSize(20).fontWeight(FontWeight.Bold).fontColor(COLOR_WHITE)
              Text('加密录音').fontSize(10).fontColor('#D6F0E9').margin({ top: 3 })
            }
            .layoutWeight(1)
            .padding(11)
            .backgroundColor('#22FFFFFF')
            .borderRadius(14)
          }
          .width('100%')
          .margin({ top: 16 })
        }
        .width('100%')
        .padding(20)
        .linearGradient({ angle: 135, colors: [['#08463F', 0], [COLOR_PRIMARY, 0.6], [COLOR_PRIMARY_LIGHT, 1]] })
        .borderRadius(26)
        .shadow({ radius: 16, color: '#330B6B5C', offsetY: 6 })

        if (this.entered) {
          Row() {
            Text('✓')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(COLOR_PRIMARY)
              .width(32)
              .height(32)
              .textAlign(TextAlign.Center)
              .backgroundColor('#E1F3EE')
              .borderRadius(16)
            Column() {
              Text('验证通过 · 欢迎回来，cjk')
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor(COLOR_TEXT)
              Text('仅本次会话内展示私密内容占位')
                .fontSize(11)
                .fontColor(COLOR_SUB)
                .margin({ top: 3 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            .margin({ left: 10 })
          }
          .width('100%')
          .padding(14)
          .margin({ top: 12 })
          .backgroundColor('#E8F4F0')
          .borderRadius(18)
        }

        Button(this.entered ? '退出隐私空间' : '进入隐私空间')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .height(48)
          .width('100%')
          .margin({ top: 12 })
          .backgroundColor(this.entered ? COLOR_WHITE : COLOR_PRIMARY)
          .fontColor(this.entered ? COLOR_PRIMARY : COLOR_WHITE)
          .border({ width: this.entered ? 1 : 0, color: COLOR_LINE })
          .borderRadius(16)
          .onClick(() => {
            animateTo({ duration: 260, curve: Curve.EaseOut }, () => {
              this.entered = !this.entered;
            });
            promptAction.showToast({ message: this.entered ? '图案锁验证通过（界面演示）' : '隐私空间已锁定退出' });
          })

        Row() {
          Text('安全验证')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(COLOR_TEXT)
          Blank()
          Text('3 项')
            .fontSize(11)
            .fontColor(COLOR_SUB)
        }
        .width('100%')
        .margin({ top: 20, bottom: 4 })

        Column() {
          this.securityRow('◉', '图案锁', '九宫格手势 · 已设置 5 个点', '已开启', true)
          Divider().color(COLOR_LINE).strokeWidth(0.5)
          this.securityRow('☝', '指纹识别', '可用于快速解锁隐私空间', '已设置', true)
          Divider().color(COLOR_LINE).strokeWidth(0.5)
          this.securityRow('☺', '人脸识别', '当前设备暂未录入人脸', '未设置', false)
        }
        .width('100%')
        .padding({ left: 14, right: 14 })
        .backgroundColor(COLOR_WHITE)
        .borderRadius(20)

        Column() {
          Text('隐私贴士')
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor(COLOR_PRIMARY)
          Text('• 离开“隐私空间”后自动回到验证页，避免他人直接查看。')
            .fontSize(12)
            .fontColor(COLOR_SUB)
            .lineHeight(20)
            .margin({ top: 6 })
          Text('• 图案锁错误 5 次会锁定 60 秒，降低连续猜测风险。')
            .fontSize(12)
            .fontColor(COLOR_SUB)
            .lineHeight(20)
            .margin({ top: 3 })
        }
        .alignItems(HorizontalAlign.Start)
        .width('100%')
        .padding(16)
        .margin({ top: 14 })
        .backgroundColor(COLOR_WHITE)
        .borderRadius(18)
      }
      .width('100%')
      .padding({ left: this.isWide ? 40 : 16, right: this.isWide ? 40 : 16, top: 18, bottom: 20 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
  }
}

@Component
struct SlimTab {
  @Prop isWide: boolean = false;
  @State cleaned: boolean = false;

  private cleanItems: CleanItem[] = [
    { icon: '▣', title: '应用缓存', desc: '视频、购物与工具类缓存', size: '1.2 GB', percent: 72, tint: '#E1F3EE' },
    { icon: '▧', title: '冗余照片', desc: '重复截图与相似照片', size: '860 MB', percent: 48, tint: '#FFF0E1' },
    { icon: '◇', title: '临时文件', desc: '安装包与下载残留', size: '540 MB', percent: 30, tint: '#E7EEF9' }
  ];

  @Builder
  cleanCard(item: CleanItem) {
    Column() {
      Row() {
        Text(item.icon)
          .fontSize(20)
          .width(42)
          .height(42)
          .textAlign(TextAlign.Center)
          .backgroundColor(item.tint)
          .borderRadius(13)
        Column() {
          Text(item.title)
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor(COLOR_TEXT)
          Text(item.desc)
            .fontSize(11)
            .fontColor(COLOR_SUB)
            .margin({ top: 3 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        .margin({ left: 11 })
        Text(item.size)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(COLOR_ORANGE)
      }
      .width('100%')
      Progress({ value: this.cleaned ? 0 : item.percent, total: 100, type: ProgressType.Linear })
        .color(item.tint)
        .backgroundColor('#EFF3F2')
        .width('100%')
        .height(6)
        .margin({ top: 12 })
    }
    .width(this.isWide ? '48.5%' : '100%')
    .padding(15)
    .margin({ bottom: 10 })
    .backgroundColor(COLOR_WHITE)
    .borderRadius(18)
  }

  @Builder
  tipRow(text: string) {
    Row() {
      Text('✓')
        .fontSize(12)
        .fontWeight(FontWeight.Bold)
        .fontColor(COLOR_PRIMARY)
        .width(22)
        .height(22)
        .textAlign(TextAlign.Center)
        .backgroundColor('#E1F3EE')
        .borderRadius(11)
      Text(text)
        .fontSize(12)
        .fontColor(COLOR_SUB)
        .layoutWeight(1)
        .margin({ left: 10 })
        .lineHeight(19)
    }
    .width('100%')
    .margin({ top: 10 })
  }

  build() {
    Scroll() {
      Column() {
        Row() {
          Column() {
            Text('手机瘦身')
              .fontSize(26)
              .fontWeight(FontWeight.Bold)
              .fontColor(COLOR_TEXT)
            Text('清理缓存、重复照片与临时文件')
              .fontSize(12)
              .fontColor(COLOR_SUB)
              .margin({ top: 5 })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
          Text('可释放 2.6 GB')
            .fontSize(11)
            .fontColor(COLOR_ORANGE)
            .padding({ left: 10, right: 10, top: 5, bottom: 5 })
            .backgroundColor('#FFF0E1')
            .borderRadius(11)
        }
        .width('100%')
        .margin({ top: 4, bottom: 14 })

        Column() {
          Row() {
            Column() {
              Text('2.6 GB')
                .fontSize(32)
                .fontWeight(FontWeight.Bold)
                .fontColor(COLOR_WHITE)
              Text(this.cleaned ? '已清理完成，设备轻快如新' : '可释放空间 · 建议立即清理')
                .fontSize(12)
                .fontColor('#FFF4E8')
                .margin({ top: 6 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            Text(this.cleaned ? '100%' : '34%')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor(COLOR_WHITE)
              .width(68)
              .height(68)
              .textAlign(TextAlign.Center)
              .backgroundColor('#22FFFFFF')
              .borderRadius(34)
          }
          .width('100%')
          Progress({ value: this.cleaned ? 100 : 34, total: 100, type: ProgressType.Linear })
            .color(COLOR_WHITE)
            .backgroundColor('#33FFFFFF')
            .width('100%')
            .height(8)
            .margin({ top: 16 })
          Row() {
            Text(this.cleaned ? '上次清理：刚刚 · 已释放 2.6 GB' : '上次清理：今日 09:20 · 已释放 860 MB')
              .fontSize(11)
              .fontColor('#FFF4E8')
              .layoutWeight(1)
            Button(this.cleaned ? '再次体检' : '一键清理')
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .height(38)
              .backgroundColor(COLOR_WHITE)
              .fontColor(COLOR_ORANGE)
              .borderRadius(14)
              .onClick(() => {
                animateTo({ duration: 420, curve: Curve.EaseOut }, () => {
                  this.cleaned = !this.cleaned;
                });
                promptAction.showToast({ message: this.cleaned ? '已清理 2.6 GB 垃圾文件' : '重新扫描完成，发现 2.6 GB 可清理' });
              })
          }
          .width('100%')
          .margin({ top: 12 })
          .alignItems(VerticalAlign.Center)
        }
        .width('100%')
        .padding(20)
        .linearGradient({ angle: 135, colors: [['#F6A15B', 0], [COLOR_ORANGE, 1]] })
        .borderRadius(26)
        .shadow({ radius: 16, color: '#33EE8A3C', offsetY: 6 })

        Row() {
          Text('占用分析')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(COLOR_TEXT)
          Blank()
          Text(this.cleaned ? '已清理' : '3 类垃圾')
            .fontSize(11)
            .fontColor(COLOR_SUB)
        }
        .width('100%')
        .margin({ top: 20, bottom: 10 })

        Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
          ForEach(this.cleanItems, (item: CleanItem) => {
            this.cleanCard(item)
          }, (item: CleanItem) => item.title)
        }
        .width('100%')

        Column() {
          Text('清理建议')
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor(COLOR_TEXT)
          this.tipRow('每周清理一次应用缓存，避免视频与购物软件占用过多空间。')
          this.tipRow('重复截图建议保留原图，删除模糊与相似照片。')
          this.tipRow('安装包与临时文件清理后可释放约 540 MB。')
        }
        .alignItems(HorizontalAlign.Start)
        .width('100%')
        .padding(16)
        .margin({ top: 4 })
        .backgroundColor(COLOR_WHITE)
        .borderRadius(20)
      }
      .width('100%')
      .padding({ left: this.isWide ? 40 : 16, right: this.isWide ? 40 : 16, top: 18, bottom: 20 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
  }
}

@Component
struct ProfileTab {
  @Prop isWide: boolean = false;
  @Prop lastRefresh: string = '';
  @State deviceRows: InfoRow[] = [
    { label: '设备型号', value: 'HUAWEI 模拟器' },
    { label: '系统版本', value: 'OpenHarmony 5.1' },
    { label: '屏幕尺寸', value: '1260 × 2720' },
    { label: '屏幕密度', value: '520 DPI' },
    { label: '可用存储', value: '5.49 GB' },
    { label: '电池状态', value: '100% · 25.0℃' }
  ];
  private settings: SettingRow[] = [
    { icon: '◐', title: '深色模式', value: '跟随系统' },
    { icon: '字', title: '字体大小', value: '标准' },
    { icon: '◈', title: '隐私提示', value: '已开启' },
    { icon: 'ⓘ', title: '关于版本', value: 'v1.0.0 · 实验二' }
  ];

  @Builder
  deviceCard(item: InfoRow) {
    Column() {
      Text(item.label)
        .fontSize(11)
        .fontColor(COLOR_SUB)
      Text(item.value)
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor(COLOR_TEXT)
        .margin({ top: 6 })
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
    }
    .alignItems(HorizontalAlign.Start)
    .width(this.isWide ? '31.5%' : '48.5%')
    .padding(14)
    .margin({ bottom: 10 })
    .backgroundColor(COLOR_WHITE)
    .borderRadius(18)
    .shadow({ radius: 8, color: '#100B6B5C', offsetY: 2 })
  }

  @Builder
  settingRow(item: SettingRow) {
    Row() {
      Text(item.icon)
        .fontSize(18)
        .width(36)
        .height(36)
        .textAlign(TextAlign.Center)
        .backgroundColor('#E8F4F0')
        .borderRadius(11)
      Text(item.title)
        .fontSize(14)
        .fontColor(COLOR_TEXT)
        .layoutWeight(1)
        .margin({ left: 11 })
      Text(item.value)
        .fontSize(12)
        .fontColor(COLOR_SUB)
      Text('›')
        .fontSize(18)
        .fontColor(COLOR_MUTED)
        .margin({ left: 6 })
    }
    .width('100%')
    .padding({ top: 10, bottom: 10 })
    .onClick(() => {
      promptAction.showToast({ message: item.title + '：' + item.value });
    })
  }

  build() {
    Scroll() {
      Column() {
        Row() {
          Column() {
            Text('我的')
              .fontSize(26)
              .fontWeight(FontWeight.Bold)
              .fontColor(COLOR_TEXT)
            Text('个人中心 · 设备信息展示卡片')
              .fontSize(12)
              .fontColor(COLOR_SUB)
              .margin({ top: 5 })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
          Text('CJK')
            .fontSize(11)
            .fontColor(COLOR_PRIMARY)
            .padding({ left: 10, right: 10, top: 5, bottom: 5 })
            .backgroundColor('#E1F3EE')
            .borderRadius(11)
        }
        .width('100%')
        .margin({ top: 4, bottom: 14 })

        Column() {
          Row() {
            Text('CJ')
              .fontSize(28)
              .fontWeight(FontWeight.Bold)
              .fontColor(COLOR_WHITE)
              .width(68)
              .height(68)
              .textAlign(TextAlign.Center)
              .backgroundColor('#22FFFFFF')
              .borderRadius(34)
            Column() {
              Text('cjk')
                .fontSize(25)
                .fontWeight(FontWeight.Bold)
                .fontColor(COLOR_WHITE)
              Text('24123132 · 物联网工程技术')
                .fontSize(12)
                .fontColor('#D6F0E9')
                .margin({ top: 5 })
              Text('2024级 · 1班')
                .fontSize(11)
                .fontColor('#BFE8DE')
                .margin({ top: 4 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            .margin({ left: 14 })
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)

          Row({ space: 8 }) {
            Column() {
              Text('学号')
                .fontSize(10)
                .fontColor('#BFE8DE')
              Text('24123132')
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor(COLOR_WHITE)
                .margin({ top: 3 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            .padding(11)
            .backgroundColor('#22FFFFFF')
            .borderRadius(14)
            Column() {
              Text('学院')
                .fontSize(10)
                .fontColor('#BFE8DE')
              Text('联合创新产业学院')
                .fontSize(13)
                .fontWeight(FontWeight.Bold)
                .fontColor(COLOR_WHITE)
                .margin({ top: 4 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            .padding(11)
            .backgroundColor('#22FFFFFF')
            .borderRadius(14)
          }
          .width('100%')
          .margin({ top: 18 })
        }
        .width('100%')
        .padding(20)
        .linearGradient({ angle: 135, colors: [[COLOR_PRIMARY, 0], [COLOR_PRIMARY_LIGHT, 1]] })
        .borderRadius(26)
        .shadow({ radius: 16, color: '#330B6B5C', offsetY: 6 })

        Row() {
          Text('设备信息')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(COLOR_TEXT)
          Blank()
          Text('最近刷新 ' + this.lastRefresh)
            .fontSize(10)
            .fontColor(COLOR_SUB)
        }
        .width('100%')
        .margin({ top: 20, bottom: 10 })

        Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
          ForEach(this.deviceRows, (item: InfoRow) => {
            this.deviceCard(item)
          }, (item: InfoRow) => item.label)
        }
        .width('100%')

        Row() {
          Text('偏好设置')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(COLOR_TEXT)
          Blank()
          Text('4 项')
            .fontSize(11)
            .fontColor(COLOR_SUB)
        }
        .width('100%')
        .margin({ top: 10, bottom: 4 })

        Column() {
          ForEach(this.settings, (item: SettingRow) => {
            this.settingRow(item)
          }, (item: SettingRow) => item.title)
        }
        .width('100%')
        .padding({ left: 14, right: 14 })
        .backgroundColor(COLOR_WHITE)
        .borderRadius(20)

        Column() {
          Row() {
            Text('个人标识')
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor(COLOR_PRIMARY)
            Blank()
            Text(this.isWide ? '平板双列' : '手机单列')
              .fontSize(11)
              .fontColor(COLOR_PRIMARY)
          }
          .width('100%')
          Row({ space: 8 }) {
            Row().width(24).height(24).backgroundColor(COLOR_PRIMARY).borderRadius(12)
            Row().width(24).height(24).backgroundColor(COLOR_PRIMARY_LIGHT).borderRadius(12)
            Row().width(24).height(24).backgroundColor(COLOR_ORANGE).borderRadius(12)
            Row().width(24).height(24).backgroundColor('#E1F3EE').borderRadius(12)
            Text('CJK · 青黛绿主题')
              .fontSize(11)
              .fontColor(COLOR_SUB)
              .margin({ left: 4 })
          }
          .width('100%')
          .margin({ top: 10 })
          Text('所有页面统一使用 cjk 的青黛绿配色、圆角卡片和 CJ 标识，形成个人化视觉记忆。')
            .fontSize(12)
            .fontColor(COLOR_SUB)
            .lineHeight(19)
            .margin({ top: 8 })
        }
        .alignItems(HorizontalAlign.Start)
        .width('100%')
        .padding(16)
        .margin({ top: 14 })
        .backgroundColor('#E8F4F0')
        .borderRadius(18)
      }
      .width('100%')
      .padding({ left: this.isWide ? 40 : 16, right: this.isWide ? 40 : 16, top: 18, bottom: 20 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
  }
}
