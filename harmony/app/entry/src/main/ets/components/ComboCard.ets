import { AppEntry, Combo } from '../model/Models';

@Component
export struct ComboCard {
  @Prop combo: Combo;
  onLaunch: (combo: Combo) => void = () => {};
  onEdit: (combo: Combo) => void = () => {};
  onDelete: (combo: Combo) => void = () => {};
  onApp: (combo: Combo, index: number) => void = () => {};

  build() {
    Column() {
      Row() {
        Text(this.combo.icon)
          .fontSize(30)
          .width(52)
          .height(52)
          .textAlign(TextAlign.Center)
          .backgroundColor(this.combo.tint)
          .borderRadius(16)
        Column() {
          Text(this.combo.name)
            .fontSize(21)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1B2430')
          Text(this.combo.description)
            .fontSize(13)
            .fontColor('#7A8699')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .margin({ top: 3 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 12 })
      }
      .width('100%')

      Flex({ wrap: FlexWrap.Wrap }) {
        ForEach(this.combo.apps, (app: AppEntry, index: number) => {
          Text(app.displayName.length > 0 ? app.displayName : '未命名应用')
            .fontSize(13)
            .fontColor('#33445C')
            .backgroundColor('#F2F5FA')
            .borderRadius(12)
            .padding({ left: 10, right: 10, top: 4, bottom: 4 })
            .margin({ right: 6, top: 8 })
            .onClick(() => this.onApp(this.combo, index))
        }, (app: AppEntry, index: number) => index.toString() + '_' + app.bundleName)
      }
      .width('100%')
      .margin({ top: 10 })

      Row({ space: 8 }) {
        Button('一键拉起')
          .fontSize(14)
          .height(36)
          .layoutWeight(1)
          .backgroundColor('#2F6BFF')
          .fontColor('#FFFFFF')
          .onClick(() => this.onLaunch(this.combo))
        Button('编辑')
          .fontSize(14)
          .height(36)
          .backgroundColor('#EEF2F8')
          .fontColor('#22304A')
          .onClick(() => this.onEdit(this.combo))
        Button('删除')
          .fontSize(14)
          .height(36)
          .backgroundColor('#FFF0F0')
          .fontColor('#D54941')
          .onClick(() => this.onDelete(this.combo))
      }
      .width('100%')
      .margin({ top: 14 })
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(18)
    .border({ width: 1, color: '#E3E8F0' })
  }
}
