import { FeatureColorInputNoMutant, Feature } from "../base";

export const ooccolor: Feature<string> = {
  name: "Цвет сообщений OOC",
  category: "CHAT",
  description: "Цвет ваших сообщений OOC.",
  component: FeatureColorInputNoMutant,
};
