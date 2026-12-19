/** PaperFly Lite v0.1 data model. Pure data; no platform dependencies. */

export interface AppEntry {
  displayName: string;
  bundleName: string;
  abilityName: string;
}

export interface Combo {
  id: string;
  name: string;
  description: string;
  icon: string;
  tint: string;
  apps: AppEntry[];
}

export interface LastCard {
  comboId: string;
  comboName: string;
  appIndex: number;
  appName: string;
  bundleName: string;
  abilityName: string;
  launchedAt: number;
}

export function copyApp(src: AppEntry): AppEntry {
  return {
    displayName: src.displayName,
    bundleName: src.bundleName,
    abilityName: src.abilityName
  };
}

export function copyCombo(src: Combo): Combo {
  const apps: AppEntry[] = [];
  for (let i = 0; i < src.apps.length; i++) {
    apps.push(copyApp(src.apps[i]));
  }
  return {
    id: src.id,
    name: src.name,
    description: src.description,
    icon: src.icon,
    tint: src.tint,
    apps: apps
  };
}

export function copyCombos(src: Combo[]): Combo[] {
  const out: Combo[] = [];
  for (let i = 0; i < src.length; i++) {
    out.push(copyCombo(src[i]));
  }
  return out;
}
