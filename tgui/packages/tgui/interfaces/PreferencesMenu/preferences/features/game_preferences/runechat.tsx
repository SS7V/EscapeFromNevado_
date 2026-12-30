import { CheckboxInput, FeatureNumberInput, FeatureNumeric, FeatureToggle } from "../base";

export const chat_on_map: FeatureToggle = {
  name: "Показывать речь над персонажами",
  category: "RUNECHAT",
  description: "Сообщения будут появляться над головами.",
  component: CheckboxInput,
};

export const see_chat_non_mob: FeatureToggle = {
  name: "Показывать речь над объектами",
  category: "RUNECHAT",
  description: "Сообщения будут появляться над говорящими объектами.",
  component: CheckboxInput,
};

export const see_rc_emotes: FeatureToggle = {
  name: "Показывать эмоции над персонажами",
  category: "RUNECHAT",
  description: "Эмоции будут появляться над головами.",
  component: CheckboxInput,
};

export const max_chat_length: FeatureNumeric = {
  name: "Максимальная длина сообщения",
  category: "RUNECHAT",
  description: "Максимальная длина сообщения, показываемого над персонажем.",
  component: FeatureNumberInput,
};
