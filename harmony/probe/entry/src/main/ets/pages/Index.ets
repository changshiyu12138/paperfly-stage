import { common } from '@kit.AbilityKit';
import { ProbeRunner, ProbeResult } from '../service/ProbeRunner';

@Entry
@Component
struct Index {
  @State results: ProbeResult[] = [];
  @State running: boolean = false;
  @State message: string = '点「运行全部探针」开始；结果同时写入 hilog 标签 PaperFlyProbe。';

  private async runAll(): Promise<void> {
    if (this.running) {
      return;
    }
    this.running = true;
    this.message = '正在运行 P1–P5 探针（需要几秒）…';
    try {
      this.results = await ProbeRunner.runAll(this.getUIContext().getHostContext() as common.UIAbilityContext);
      this.message = '完成：共 ' + this.results.length + ' 项。请下拉查看，或 hdc shell hilog | grep PaperFlyProbe 取证。';
    } catch (err) {
      this.message = '探针异常: ' + JSON.stringify(err);
    }
    this.running = false;
  }

  private count(status: string): number {
    let n = 0;
    for (let i = 0; i < this.results.length; i++) {
      if (this.results[i].status === status) {
        n++;
      }
    }
    return n;
  }

  private colorOf(status: string): string {
    if (status === 'PASS') {
      return '#1C7C3F';
    }
    if (status === 'FAIL' || status === 'ERROR') {
      return '#C0392B';
    }
    return '#6B7280';
  }

  private bgOf(status: string): string {
    if (status === 'PASS') {
      return '#E9F8EE';
    }
    if (status === 'FAIL' || status === 'ERROR') {
      return '#FDEDEB';
    }
    return '#F1F3F7';
  }

  build() {
    Column() {
      Row() {
        Column() {
          Text('纸飞探针 · PaperFly Probe').fontSize(30).fontWeight(FontWeight.Bold).fontColor('#1B2430')
          Text('HarmonyOS 7 真机能力实测 · P1–P5 · 逐项 PASS / FAIL / 原始码').fontSize(14).fontColor('#7A8699').margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)
        Blank()
        Button(this.running ? '运行中…' : '▶ 运行全部探针')
          .fontSize(16).height(44)
          .backgroundColor('#2F6BFF').fontColor('#FFFFFF')
          .enabled(!this.running)
          .onClick(() => { this.runAll(); })
      }
      .width('100%')
      .margin({ bottom: 10 })

      Text(this.message).fontSize(13).fontColor('#33445C').margin({ bottom: 8 })

      if (this.results.length > 0) {
        Row({ space: 10 }) {
          Text('PASS ' + this.count('PASS')).fontSize(13).fontColor('#1C7C3F')
          Text('FAIL ' + this.count('FAIL')).fontSize(13).fontColor('#C0392B')
          Text('INFO ' + this.count('INFO')).fontSize(13).fontColor('#6B7280')
          Text('ERROR ' + this.count('ERROR')).fontSize(13).fontColor('#C0392B')
        }.width('100%').margin({ bottom: 8 })
      }

      List({ space: 10 }) {
        ForEach(this.results, (r: ProbeResult) => {
          ListItem() {
            Row() {
              Text(r.status)
                .fontSize(12).fontWeight(FontWeight.Bold).fontColor(this.colorOf(r.status))
                .backgroundColor(this.bgOf(r.status)).borderRadius(8)
                .padding({ left: 8, right: 8, top: 4, bottom: 4 }).width(64).textAlign(TextAlign.Center)
              Column() {
                Text(r.id + '  ' + r.title).fontSize(16).fontWeight(FontWeight.Medium).fontColor('#1B2430')
                Text(r.detail).fontSize(13).fontColor('#5B6B82').margin({ top: 3 })
              }
              .layoutWeight(1).alignItems(HorizontalAlign.Start).margin({ left: 10 })
            }
            .width('100%').padding(12).backgroundColor('#FFFFFF').borderRadius(12).border({ width: 1, color: '#E3E8F0' })
            .alignItems(VerticalAlign.Top)
          }
        }, (r: ProbeResult) => r.id + r.status)
      }
      .width('100%')
      .layoutWeight(1)

      Text('取证: hdc shell "hilog | grep PaperFlyProbe"   ·   结果需人工点击「运行全部探针」触发，P5.3 会实际拉起 5 个候选 App')
        .fontSize(12).fontColor('#8A94A6').margin({ top: 8 })
    }
    .width('100%')
    .height('100%')
    .padding(24)
    .backgroundColor('#F4F5F8')
  }
}
