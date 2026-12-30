import { CheckboxInput, FeatureToggle } from "../base";

export const filmgrainpref: FeatureToggle = {
  name: "Зернистость изображения",
  category: "GAMEPLAY",
  description: "Добавляет на изображение мелкую зернистость, похожую на пыль.",
  component: CheckboxInput,
};
