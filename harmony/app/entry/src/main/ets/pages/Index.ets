import { common } from '@kit.AbilityKit';
import { AppEntry, Combo, LastCard, copyCombo } from '../model/Models';
import { cloneDemoCombos, emptyApp } from '../model/DemoData';
import { WorkspaceRepo } from '../data/WorkspaceRepo';
import { LaunchService, LaunchResult } from '../service/LaunchService';
import { ComboCard } from '../components/ComboCard';

@Entry
@Component
struct Index {
  @State combos: Combo[] = [];
  @State lastCard: LastCard | null = null;
  @State page: string = 'home';
  @State editorVisible: boolean = false;
  @State isNew: boolean = true;
  @State draftId: string = '';
  @State draftName: string = '';
  @State draftDesc: string = '';
  @State draftIcon: string = '📌';
  @State draftTint: string = '#EEF2F8';
  @State draftApps: AppEntry[] = [];
  @State toastText: string = '';
  @State toastOk: boolean = true;
  @State busy: boolean = false;

  private repo: WorkspaceRepo = new WorkspaceRepo();

  aboutToAppear(): void {
    const ctx = this.getUIContext().getHostContext() as common.UIAbilityContext;
    this.repo.init(ctx);
    const saved = this.repo.loadCombos();
    if (saved !== null) {
      this.combos = saved;
    } else {
      this.combos = cloneDemoCombos();
      this.repo.saveCombos(this.combos);
    }
    this.lastCard = this.repo.loadLast();
  }

  private ctx(): common.UIAbilityContext {
    return this.getUIContext().getHostContext() as common.UIAbilityContext;
  }

  private notify(msg: string, ok: boolean): void {
    this.toastText = msg;
    this.toastOk = ok;
  }

  private lastSummary(): string {
    if (this.lastCard === null) {
      return '还没有使用记录';
    }
    return this.lastCard.comboName + ' · ' + this.lastCard.appName;
  }

  private quickApps(): AppEntry[] {
    const out: AppEntry[] = [];
    for (let i = 0; i < this.combos.length; i++) {
      const c = this.combos[i];
      for (let j = 0; j < c.apps.length; j++) {
        const a = c.apps[j];
        let seen = false;
        for (let k = 0; k < out.length; k++) {
          if (out[k].bundleName === a.bundleName && out[k].abilityName === a.abilityName) {
            seen = true;
            break;
          }
        }
        if (!seen) {
          out.push(a);
        }
      }
    }
    return out;
  }

  private rememberLast(combo: Combo, index: number): void {
    if (index < 0 || index >= combo.apps.length) {
      return;
    }
    const app = combo.apps[index];
    const last: LastCard = {
      comboId: combo.id,
      comboName: combo.name,
      appIndex: index,
      appName: app.displayName,
      bundleName: app.bundleName,
      abilityName: app.abilityName,
      launchedAt: Date.now()
    };
    this.lastCard = last;
    this.repo.saveLast(last);
  }

  private async launchOne(combo: Combo, index: number): Promise<void> {
    if (this.busy) {
      return;
    }
    this.busy = true;
    const result: LaunchResult = await LaunchService.launch(this.ctx(), combo.apps[index]);
    this.busy = false;
    this.notify(result.message, result.ok);
    if (result.ok) {
      this.rememberLast(combo, index);
    }
  }

  private async launchCombo(combo: Combo): Promise<void> {
    if (this.busy) {
      return;
    }
    this.busy = true;
    let okCount = 0;
    let failCount = 0;
    let firstError = '';
    for (let i = 0; i < combo.apps.length; i++) {
      const result = await LaunchService.launch(this.ctx(), combo.apps[i]);
      if (result.ok) {
        okCount++;
      } else {
        failCount++;
        if (firstError.length === 0) {
          firstError = result.message;
        }
      }
    }
    this.busy = false;
    if (failCount === 0) {
      this.notify('「' + combo.name + '」已拉起 ' + okCount + ' 个应用', true);
    } else {
      this.notify('「' + combo.name + '」：成功 ' + okCount + '，失败 ' + failCount + '（' + firstError + '）', false);
    }
    if (okCount > 0) {
      this.rememberLast(combo, 0);
    }
  }

  private async launchQuick(app: AppEntry): Promise<void> {
    if (this.busy) {
      return;
    }
    this.busy = true;
    const result = await LaunchService.launch(this.ctx(), app);
    this.busy = false;
    this.notify(result.message, result.ok);
  }

  private async relaunchLast(): Promise<void> {
    if (this.lastCard === null || this.busy) {
      return;
    }
    const app: AppEntry = {
      displayName: this.lastCard.appName,
      bundleName: this.lastCard.bundleName,
      abilityName: this.lastCard.abilityName
    };
    this.busy = true;
    const result = await LaunchService.launch(this.ctx(), app);
    this.busy = false;
    this.notify(result.message, result.ok);
  }

  private openNew(): void {
    this.isNew = true;
    this.draftId = '';
    this.draftName = '';
    this.draftDesc = '';
    this.draftIcon = '📌';
    this.draftTint = '#EEF2F8';
    this.draftApps = [emptyApp()];
    this.editorVisible = true;
  }

  private openEdit(combo: Combo): void {
    const copy = copyCombo(combo);
    this.isNew = false;
    this.draftId = copy.id;
    this.draftName = copy.name;
    this.draftDesc = copy.description;
    this.draftIcon = copy.icon;
    this.draftTint = copy.tint;
    this.draftApps = copy.apps;
    this.editorVisible = true;
  }

  private deleteCombo(combo: Combo): void {
    const next: Combo[] = [];
    for (let i = 0; i < this.combos.length; i++) {
      if (this.combos[i].id !== combo.id) {
        next.push(this.combos[i]);
      }
    }
    this.combos = next;
    this.repo.saveCombos(next);
    this.notify('已删除「' + combo.name + '」', true);
  }

  private restoreDemo(): void {
    this.combos = cloneDemoCombos();
    this.repo.saveCombos(this.combos);
    this.notify('已恢复 5 个内置演示组合', true);
  }

  private addDraftApp(): void {
    const next: AppEntry[] = [];
    for (let i = 0; i < this.draftApps.length; i++) {
      next.push(this.draftApps[i]);
    }
    next.push(emptyApp());
    this.draftApps = next;
  }

  private removeDraftApp(index: number): void {
    if (this.draftApps.length <= 1) {
      return;
    }
    const next: AppEntry[] = [];
    for (let i = 0; i < this.draftApps.length; i++) {
      if (i !== index) {
        next.push(this.draftApps[i]);
      }
    }
    this.draftApps = next;
  }

  private setDraftApp(index: number, field: number, value: string): void {
    const next: AppEntry[] = [];
    for (let i = 0; i < this.draftApps.length; i++) {
      const a = this.draftApps[i];
      if (i === index) {
        if (field === 0) {
          next.push({ displayName: value, bundleName: a.bundleName, abilityName: a.abilityName });
        } else if (field === 1) {
          next.push({ displayName: a.displayName, bundleName: value, abilityName: a.abilityName });
        } else {
          next.push({ displayName: a.displayName, bundleName: a.bundleName, abilityName: value });
        }
      } else {
        next.push(a);
      }
    }
    this.draftApps = next;
  }

  private saveDraft(): void {
    const name = this.draftName.trim();
    if (name.length === 0) {
      this.notify('请先填写组合名称', false);
      return;
    }
    const apps: AppEntry[] = [];
    for (let i = 0; i < this.draftApps.length; i++) {
      const a = this.draftApps[i];
      const dn = a.displayName.trim();
      const bn = a.bundleName.trim();
      const an = a.abilityName.trim();
      if (dn.length === 0 && bn.length === 0 && an.length === 0) {
        continue;
      }
      apps.push({ displayName: dn.length > 0 ? dn : bn, bundleName: bn, abilityName: an });
    }
    if (apps.length === 0) {
      this.notify('至少添加一个应用', false);
      return;
    }
    const combo: Combo = {
      id: this.isNew ? 'combo-' + Date.now() : this.draftId,
      name: name,
      description: this.draftDesc.trim(),
      icon: this.draftIcon.trim().length > 0 ? this.draftIcon.trim() : '📌',
      tint: this.draftTint,
      apps: apps
    };
    const next: Combo[] = [];
    if (this.isNew) {
      for (let i = 0; i < this.combos.length; i++) {
        next.push(this.combos[i]);
      }
      next.push(combo);
    } else {
      for (let i = 0; i < this.combos.length; i++) {
        if (this.combos[i].id === this.draftId) {
          next.push(combo);
        } else {
          next.push(this.combos[i]);
        }
      }
    }
    this.combos = next;
    this.repo.saveCombos(this.combos);
    this.editorVisible = false;
    this.notify('已保存「' + name + '」', true);
  }

  @Builder
  NavItem(icon: string, label: string, key: string) {
    Row() {
      Text(icon).fontSize(20).width(28).textAlign(TextAlign.Center)
      Text(label).fontSize(17).fontColor(this.page === key ? '#2F6BFF' : '#33445C').fontWeight(this.page === key ? FontWeight.Bold : FontWeight.Normal).margin({ left: 8 })
    }
    .width('100%')
    .padding({ left: 12, right: 12, top: 10, bottom: 10 })
    .borderRadius(12)
    .backgroundColor(this.page === key ? '#EAF2FF' : '#FFFFFF')
    .margin({ top: 6 })
    .onClick(() => { this.page = key; })
  }

  @Builder
  Sidebar() {
    Column() {
      Row() {
        Text('🪽').fontSize(30).width(48).height(48).textAlign(TextAlign.Center).backgroundColor('#EAF2FF').borderRadius(14)
        Column() {
          Text('纸飞工作台 · Lite').fontSize(22).fontWeight(FontWeight.Bold).fontColor('#1B2430')
          Text('PaperFly Stage · HarmonyOS 7').fontSize(11).fontColor('#8A94A6')
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 10 })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      Text('v0.1 · 应用组合 · 一键拉起').fontSize(12).fontColor('#8A94A6').margin({ top: 10, bottom: 14 })

      this.NavItem('🏠', '启动页', 'home')
      this.NavItem('🧩', '应用组合', 'combos')
      this.NavItem('⚡', '快捷入口', 'quick')

      Blank()

      Column() {
        Text('上次主卡').fontSize(12).fontColor('#8A94A6')
        Text(this.lastSummary()).fontSize(14).fontColor('#1B2430').fontWeight(FontWeight.Medium).margin({ top: 4 })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding(12)
      .backgroundColor('#F4F7FC')
      .borderRadius(12)

      Text('本地数据 · 无网络请求').fontSize(11).fontColor('#9AA6B8').margin({ top: 12 })
    }
    .width(272)
    .height('100%')
    .padding(20)
    .backgroundColor('#FFFFFF')
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  ToastBanner() {
    if (this.toastText.length > 0) {
      Row() {
        Text(this.toastOk ? '✅' : '⚠️').fontSize(16)
        Text(this.toastText).fontSize(14).fontColor(this.toastOk ? '#1C6B3A' : '#A03A2E').margin({ left: 6 })
      }
      .width('100%')
      .padding({ left: 14, right: 14, top: 8, bottom: 8 })
      .backgroundColor(this.toastOk ? '#E9F8EE' : '#FDEDEB')
      .borderRadius(10)
      .margin({ bottom: 12 })
    }
  }

  @Builder
  HomePage() {
    Column() {
      Text('你好，今天用哪套工作台？').fontSize(32).fontWeight(FontWeight.Bold).fontColor('#1B2430')
      Text('选一套应用组合，一键拉起常用应用；也可以从快捷入口单独打开。').fontSize(15).fontColor('#7A8699').margin({ top: 6 })

      if (this.lastCard !== null) {
        Column() {
          Text('继续上次').fontSize(13).fontColor('#7A8699')
          Text(this.lastSummary()).fontSize(22).fontWeight(FontWeight.Bold).fontColor('#1B2430').margin({ top: 4 })
          Text('上次使用于 ' + this.lastCard.launchedAt.toString()).fontSize(11).fontColor('#9AA6B8').margin({ top: 2 })
          Button('重新拉起 →')
            .fontSize(14).height(34)
            .backgroundColor('#2F6BFF').fontColor('#FFFFFF')
            .margin({ top: 10 })
            .onClick(() => { this.relaunchLast(); })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding(20)
        .backgroundColor('#FFFFFF')
        .borderRadius(18)
        .border({ width: 1, color: '#E3E8F0' })
        .margin({ top: 20 })
      }

      Row({ space: 14 }) {
        Column() {
          Text('🧩').fontSize(28)
          Text('应用组合').fontSize(20).fontWeight(FontWeight.Bold).fontColor('#1B2430').margin({ top: 8 })
          Text(this.combos.length + ' 套已保存组合').fontSize(13).fontColor('#7A8699').margin({ top: 4 })
        }
        .layoutWeight(1).alignItems(HorizontalAlign.Start).padding(18).backgroundColor('#EAF2FF').borderRadius(18)
        .onClick(() => { this.page = 'combos'; })

        Column() {
          Text('⚡').fontSize(28)
          Text('快捷入口').fontSize(20).fontWeight(FontWeight.Bold).fontColor('#1B2430').margin({ top: 8 })
          Text(this.quickApps().length + ' 个应用入口').fontSize(13).fontColor('#7A8699').margin({ top: 4 })
        }
        .layoutWeight(1).alignItems(HorizontalAlign.Start).padding(18).backgroundColor('#EAF7EF').borderRadius(18)
        .onClick(() => { this.page = 'quick'; })
      }
      .width('100%')
      .margin({ top: 16 })

      Text('快捷入口').fontSize(20).fontWeight(FontWeight.Bold).fontColor('#1B2430').margin({ top: 26 })
      Flex({ wrap: FlexWrap.Wrap }) {
        ForEach(this.quickApps(), (app: AppEntry) => {
          Text(app.displayName.length > 0 ? app.displayName : '未命名应用')
            .fontSize(14).fontColor('#22304A')
            .backgroundColor('#FFFFFF')
            .border({ width: 1, color: '#DDE4EE' })
            .borderRadius(16)
            .padding({ left: 14, right: 14, top: 7, bottom: 7 })
            .margin({ right: 8, top: 8 })
            .onClick(() => { this.launchQuick(app); })
        }, (app: AppEntry) => app.bundleName + '/' + app.abilityName)
      }
      .width('100%')

      Text('说明：v0.1 只做审计判「可做」的能力 —— 应用组合 · 一键拉起 · 快捷入口。实时预览 / 分屏编排需系统权限，未包含。')
        .fontSize(12).fontColor('#8A94A6').margin({ top: 24 })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .padding({ left: 4, right: 4, top: 4, bottom: 24 })
  }

  @Builder
  CombosPage() {
    Column() {
      Row() {
        Text('应用组合').fontSize(30).fontWeight(FontWeight.Bold).fontColor('#1B2430')
        Text('  ·  ' + this.combos.length + ' 套').fontSize(16).fontColor('#7A8699')
        Blank()
        Button('＋ 新建组合').fontSize(14).height(38).backgroundColor('#2F6BFF').fontColor('#FFFFFF')
          .onClick(() => { this.openNew(); })
        Button('恢复演示数据').fontSize(13).height(38).backgroundColor('#EEF2F8').fontColor('#22304A').margin({ left: 8 })
          .onClick(() => { this.restoreDemo(); })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
      .margin({ bottom: 14 })

      List({ space: 14 }) {
        ForEach(this.combos, (combo: Combo) => {
          ListItem() {
            ComboCard({
              combo: combo,
              onLaunch: (c: Combo) => { this.launchCombo(c); },
              onEdit: (c: Combo) => { this.openEdit(c); },
              onDelete: (c: Combo) => { this.deleteCombo(c); },
              onApp: (c: Combo, i: number) => { this.launchOne(c, i); }
            })
          }
          .width('100%')
        }, (combo: Combo) => combo.id + '_' + combo.name)
      }
      .lanes(2)
      .width('100%')
      .layoutWeight(1)
      .listDirection(Axis.Vertical)
    }
    .width('100%')
    .height('100%')
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  QuickPage() {
    Column() {
      Text('快捷入口').fontSize(30).fontWeight(FontWeight.Bold).fontColor('#1B2430')
      Text('所有组合里出现过的应用入口，点一下直接拉起。').fontSize(15).fontColor('#7A8699').margin({ top: 6, bottom: 16 })
      Flex({ wrap: FlexWrap.Wrap }) {
        ForEach(this.quickApps(), (app: AppEntry) => {
          Column() {
            Text(app.displayName.length > 0 ? app.displayName : '未命名应用').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#1B2430')
            Text(app.bundleName).fontSize(11).fontColor('#8A94A6').margin({ top: 4 }).maxLines(1)
            Text('点击拉起 →').fontSize(12).fontColor('#2F6BFF').margin({ top: 8 })
          }
          .alignItems(HorizontalAlign.Start)
          .width(260).padding(16).margin({ right: 12, bottom: 12 })
          .backgroundColor('#FFFFFF').borderRadius(16).border({ width: 1, color: '#E3E8F0' })
          .onClick(() => { this.launchQuick(app); })
        }, (app: AppEntry) => 'q_' + app.bundleName + app.abilityName)
      }
      .width('100%')
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  EditorOverlay() {
    Stack() {
      Column().width('100%').height('100%').backgroundColor('#66000000').onClick(() => { this.editorVisible = false; })

      Column() {
        Text(this.isNew ? '新建组合' : '编辑组合').fontSize(24).fontWeight(FontWeight.Bold).fontColor('#1B2430')
        TextInput({ text: this.draftName, placeholder: '组合名称（必填）' })
          .fontSize(16).height(44).margin({ top: 14 })
          .onChange((v: string) => { this.draftName = v; })
        TextInput({ text: this.draftDesc, placeholder: '一句话描述' })
          .fontSize(14).height(40).margin({ top: 10 })
          .onChange((v: string) => { this.draftDesc = v; })
        Row() {
          TextInput({ text: this.draftIcon, placeholder: '图标' }).fontSize(14).height(40).width(96)
            .onChange((v: string) => { this.draftIcon = v; })
          Text('图标可用 emoji，例如 📚 💼 📖').fontSize(12).fontColor('#8A94A6').margin({ left: 10 })
        }.width('100%').margin({ top: 10 }).alignItems(VerticalAlign.Center)

        Text('应用列表（点击某一行空白处可编辑；修改完点保存）').fontSize(13).fontColor('#7A8699').margin({ top: 16, bottom: 6 })

        Scroll() {
          Column() {
            ForEach(this.draftApps, (app: AppEntry, index: number) => {
              Row({ space: 6 }) {
                TextInput({ text: app.displayName, placeholder: '显示名称' }).fontSize(13).height(36).layoutWeight(1)
                  .onChange((v: string) => { this.setDraftApp(index, 0, v); })
                TextInput({ text: app.bundleName, placeholder: 'bundleName' }).fontSize(13).height(36).layoutWeight(1.4)
                  .onChange((v: string) => { this.setDraftApp(index, 1, v); })
                TextInput({ text: app.abilityName, placeholder: 'abilityName' }).fontSize(13).height(36).layoutWeight(1)
                  .onChange((v: string) => { this.setDraftApp(index, 2, v); })
                Button('删').fontSize(12).height(36).width(44).backgroundColor('#FFF0F0').fontColor('#D54941')
                  .onClick(() => { this.removeDraftApp(index); })
              }
              .width('100%')
              .margin({ top: 6 })
            }, (app: AppEntry, index: number) => index.toString() + '_' + app.bundleName)
          }
          .width('100%')
        }
        .width('100%')
        .height(240)
        .scrollBar(BarState.Auto)

        Button('＋ 添加应用').fontSize(13).height(34).backgroundColor('#EEF2F8').fontColor('#22304A')
          .margin({ top: 8 })
          .onClick(() => { this.addDraftApp(); })

        Row() {
          Button('取消').fontSize(15).height(40).backgroundColor('#EEF2F8').fontColor('#22304A')
            .onClick(() => { this.editorVisible = false; })
          Button('保存组合').fontSize(15).height(40).backgroundColor('#2F6BFF').fontColor('#FFFFFF').margin({ left: 10 })
            .onClick(() => { this.saveDraft(); })
        }.width('100%').justifyContent(FlexAlign.End).margin({ top: 16 })
      }
      .width(780)
      .padding(24)
      .backgroundColor('#FFFFFF')
      .borderRadius(22)
      .shadow({ radius: 30, color: '#33000000', offsetX: 0, offsetY: 8 })
    }
    .width('100%')
    .height('100%')
  }

  build() {
    Stack() {
      Row() {
        this.Sidebar()
        Column() {
          Row() {
            Text(this.page === 'home' ? '启动页' : (this.page === 'combos' ? '应用组合' : '快捷入口'))
              .fontSize(16).fontColor('#7A8699')
            Blank()
            Text('PaperFly Lite v0.1').fontSize(12).fontColor('#9AA6B8')
          }
          .width('100%')
          .margin({ bottom: 12 })

          this.ToastBanner()

          if (this.page === 'home') {
            Scroll() { this.HomePage() }.layoutWeight(1).width('100%').scrollBar(BarState.Off)
          } else if (this.page === 'combos') {
            this.CombosPage()
          } else {
            Scroll() { this.QuickPage() }.layoutWeight(1).width('100%').scrollBar(BarState.Off)
          }
        }
        .layoutWeight(1)
        .height('100%')
        .padding({ left: 28, right: 28, top: 20, bottom: 10 })
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F4F5F8')

      if (this.editorVisible) {
        this.EditorOverlay()
      }
    }
    .width('100%')
    .height('100%')
  }
}
