import { defineWindow } from "@opencode/plugin";

const theme = {
  id: "noctalia",
  name: "Noctalia",
  light: {
    palette: {
      neutral: "{{colors.surface.light.hex}}",
      ink: "{{colors.on_surface.light.hex}}",
      primary: "{{colors.primary.light.hex}}",
      accent: "{{colors.primary.light.hex}}",
      success: "{{colors.secondary.light.hex}}",
      warning: "{{colors.tertiary.light.hex}}",
      error: "{{colors.error.light.hex}}",
      info: "{{colors.primary.light.hex}}",
      interactive: "{{colors.primary.light.hex}}",
      diffAdd: "{{colors.secondary.light.hex}}",
      diffDelete: "{{colors.error.light.hex}}",
    },
    overrides: {
      "text-weak": "{{colors.on_surface_variant.light.hex}}",
      "syntax-comment": "{{colors.on_surface_variant.light.hex}}",
      "syntax-keyword": "{{colors.primary.light.hex}}",
      "syntax-string": "{{colors.secondary.light.hex}}",
      "syntax-variable": "{{colors.on_surface.light.hex}}",
      "syntax-type": "{{colors.primary.light.hex}}",
      "syntax-constant": "{{colors.secondary.light.hex}}",
      "syntax-operator": "{{colors.on_surface.light.hex}}",
      "syntax-punctuation": "{{colors.on_surface_variant.light.hex}}",
      "syntax-object": "{{colors.on_surface.light.hex}}",
    },
  },
  dark: {
    palette: {
      neutral: "{{colors.surface.dark.hex}}",
      ink: "{{colors.on_surface.dark.hex}}",
      primary: "{{colors.primary.dark.hex}}",
      accent: "{{colors.primary.dark.hex}}",
      success: "{{colors.secondary.dark.hex}}",
      warning: "{{colors.tertiary.dark.hex}}",
      error: "{{colors.error.dark.hex}}",
      info: "{{colors.primary.dark.hex}}",
      interactive: "{{colors.primary.dark.hex}}",
      diffAdd: "{{colors.secondary.dark.hex}}",
      diffDelete: "{{colors.error.dark.hex}}",
    },
    overrides: {
      "text-weak": "{{colors.on_surface_variant.dark.hex}}",
      "syntax-comment": "{{colors.on_surface_variant.dark.hex}}",
      "syntax-keyword": "{{colors.primary.dark.hex}}",
      "syntax-string": "{{colors.secondary.dark.hex}}",
      "syntax-variable": "{{colors.on_surface.dark.hex}}",
      "syntax-type": "{{colors.primary.dark.hex}}",
      "syntax-constant": "{{colors.secondary.dark.hex}}",
      "syntax-operator": "{{colors.on_surface.dark.hex}}",
      "syntax-punctuation": "{{colors.on_surface_variant.dark.hex}}",
      "syntax-object": "{{colors.on_surface.dark.hex}}",
    },
  },
};

export default defineWindow((ctx) => {
  ctx.AddTheme(theme);
});
