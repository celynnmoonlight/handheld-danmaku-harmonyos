/*
 * Copyright (c) 2026 Huawei Device Co., Ltd.
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

import { window } from '@kit.ArkUI';

const DANMAKU_FONT_SIZE: number = 104;
const DANMAKU_SPEED: number = 150;

@Entry
@Component
struct Index {
  @State inputText: string = '';
  @State danmakuText: string = '';
  @State isDisplaying: boolean = false;
  @State danmakuOffset: number = 0;
  @State screenWidth: number = 0;
  private animationToken: number = 0;

  private showToast(message: string): void {
    try {
      this.getUIContext().getPromptAction().showToast({
        message: message,
        duration: 2000
      });
    } catch {
    }
  }

  private showEmptyInputTip(): void {
    this.showToast('请输入弹幕内容');
  }

  private async setDisplayWindow(isDisplay: boolean): Promise<boolean> {
    try {
      const hostContext = this.getUIContext().getHostContext();
      if (!hostContext) {
        this.showToast(isDisplay ? '无法进入横屏展示，请稍后重试' : '无法恢复窗口显示');
        return false;
      }
      const mainWindow = await window.getLastWindow(hostContext);
      if (isDisplay) {
        await mainWindow.setPreferredOrientation(window.Orientation.LANDSCAPE);
        await mainWindow.setWindowLayoutFullScreen(true);
        await mainWindow.setWindowSystemBarEnable([]);
      } else {
        await mainWindow.setWindowSystemBarEnable(['status', 'navigation']);
        await mainWindow.setWindowLayoutFullScreen(false);
        await mainWindow.setPreferredOrientation(window.Orientation.PORTRAIT);
      }
      return true;
    } catch {
      this.showToast(isDisplay ? '无法进入横屏展示，请稍后重试' : '无法恢复窗口显示');
      return false;
    }
  }

  private async sendDanmaku(): Promise<void> {
    const content = this.inputText.trim();
    if (content.length === 0) {
      this.showEmptyInputTip();
      return;
    }

    if (!await this.setDisplayWindow(true)) {
      return;
    }

    this.danmakuText = content;
    this.isDisplaying = true;
  }

  private getTextWidth(): number {
    const measuredWidth = this.getUIContext().getMeasureUtils().measureText({
      textContent: this.danmakuText,
      fontSize: DANMAKU_FONT_SIZE,
      fontWeight: FontWeight.Bold,
      letterSpacing: 3
    });
    return Math.max(this.getUIContext().px2vp(measuredWidth), 1);
  }

  private startDanmakuAnimation(): void {
    if (!this.isDisplaying || this.screenWidth <= 0 || this.danmakuText.length === 0) {
      return;
    }

    const textWidth = this.getTextWidth();
    const travelDistance = this.screenWidth + textWidth;
    const duration = Math.max(Math.round(travelDistance / DANMAKU_SPEED * 1000), 1000);
    const currentToken = ++this.animationToken;
    this.danmakuOffset = this.screenWidth;

    setTimeout(() => {
      if (!this.isDisplaying || currentToken !== this.animationToken) {
        return;
      }
      this.getUIContext().animateTo({
        duration: duration,
        curve: Curve.Linear,
        iterations: -1,
        playMode: PlayMode.Normal
      }, () => {
        this.danmakuOffset = -textWidth;
      });
    }, 50);
  }

  private async exitDanmaku(): Promise<void> {
    if (!this.isDisplaying) {
      return;
    }

    this.animationToken++;
    this.isDisplaying = false;
    this.danmakuOffset = 0;
    this.screenWidth = 0;
    await this.setDisplayWindow(false);
  }

  onBackPress(): boolean {
    if (this.isDisplaying) {
      this.exitDanmaku();
      return true;
    }
    return false;
  }

  @Builder
  private editorPage() {
    Stack({ alignContent: Alignment.TopStart }) {
      Column()
        .width(220)
        .height(220)
        .borderRadius(110)
        .backgroundColor('#19FFD166')
        .blur(70)
        .position({ x: -70, y: -90 })

      Column()
        .width(180)
        .height(180)
        .borderRadius(90)
        .backgroundColor('#1647D7FF')
        .blur(60)
        .position({ x: '72%', y: '72%' })

      Column() {
        Row() {
          Text('LIVE')
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor('#101114')
            .letterSpacing(1)
            .backgroundColor('#FFD166')
            .borderRadius(6)
            .padding({ left: 8, right: 8, top: 5, bottom: 5 })

          Blank()

          Text('手持弹幕')
            .fontSize(14)
            .fontColor('#9DA3B4')
            .fontWeight(FontWeight.Medium)
        }
        .width('100%')

        Column({ space: 8 }) {
          Text('让想说的话')
            .fontSize(38)
            .fontWeight(FontWeight.Bold)
            .fontColor('#F7F8FC')
            .letterSpacing(-1)
          Text('被看见。')
            .fontSize(38)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFD166')
            .letterSpacing(-1)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .margin({ top: 28 })

        Text('输入一句话，手机会自动切换横屏并循环滚动展示。')
          .fontSize(15)
          .fontColor('#8A91A3')
          .lineHeight(23)
          .width('100%')
          .margin({ top: 12, bottom: 28 })

        Column({ space: 10 }) {
          Text('弹幕内容')
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor('#C8CCDA')
            .width('100%')

          TextInput({
            text: this.inputText,
            placeholder: '例如：欢迎来到我们的活动现场！'
          })
            .id('danmakuInput')
            .width('100%')
            .height(58)
            .fontSize(17)
            .fontColor('#F7F8FC')
            .placeholderColor('#62697B')
            .caretColor('#FFD166')
            .backgroundColor('#161920')
            .borderWidth(1)
            .borderColor('#2A2E39')
            .borderRadius(16)
            .padding({ left: 18, right: 18 })
            .maxLength(100)
            .enterKeyType(EnterKeyType.Send)
            .onChange((value: string) => {
              this.inputText = value;
            })
            .onSubmit(() => {
              this.sendDanmaku();
            })

          Row() {
            Text(`${this.inputText.length}/100`)
              .fontSize(12)
              .fontColor('#62697B')
            Blank()
            Text('展示时点击屏幕即可返回')
              .fontSize(12)
              .fontColor('#62697B')
          }
          .width('100%')
        }
        .width('100%')

        Button('发送弹幕')
          .id('sendDanmakuButton')
          .width('100%')
          .height(56)
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor('#101114')
          .backgroundColor('#FFD166')
          .borderRadius(16)
          .margin({ top: 24 })
          .stateEffect(true)
          .onClick(() => {
            this.sendDanmaku();
          })

        Blank()

        Row({ space: 8 }) {
          Circle()
            .width(6)
            .height(6)
            .fill('#55D98A')
          Text('API 20 · 本地运行 · 无需网络')
            .fontSize(11)
            .fontColor('#62697B')
        }
      }
      .width('100%')
      .height('100%')
      .padding({ left: 24, right: 24, top: 28, bottom: 20 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#0D0F14')
  }

  @Builder
  private displayPage() {
    Stack({ alignContent: Alignment.Start }) {
      Text(this.danmakuText)
        .fontSize(DANMAKU_FONT_SIZE)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFD43B')
        .letterSpacing(3)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Clip })
        .textShadow({
          radius: 18,
          color: '#99FF9F1C',
          offsetX: 0,
          offsetY: 0
        })
        .translate({ x: this.danmakuOffset })
    }
    .id('danmakuDisplay')
    .width('100%')
    .height('100%')
    .clip(true)
    .backgroundColor('#050505')
    .onAreaChange((oldValue: Area, newValue: Area) => {
      const width = Number(newValue.width);
      if (width > 0 && width !== this.screenWidth) {
        this.screenWidth = width;
        this.startDanmakuAnimation();
      }
    })
    .onClick(() => {
      this.exitDanmaku();
    })
  }

  build() {
    if (this.isDisplaying) {
      this.displayPage();
    } else {
      this.editorPage();
    }
  }
}
