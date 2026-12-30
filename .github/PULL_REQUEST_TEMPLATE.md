<!-- Open a PR directly for a fix or compatibility update to an existing template.
     If invited, open as a draft and wait for the approved-new-template label before marking ready.
     Unapproved PRs that add a catalog ID are closed when ready, or on the daily sweep after at least 48 hours in draft from creation.
     To share your work independently, use https://docs.noctalia.dev/noctalia/theming/app-theming/#user-templates
     If your PR is not ready for review, keep it in Draft. -->

## Template

**New templates and expanded app support are invitation-only.** Anyone can suggest an addition in [Template Ideas](https://github.com/noctalia-dev/community-templates/discussions/categories/template-ideas), but do not open a PR, even as a draft, unless a maintainer invites you.

- **App:** <!-- e.g. Fuzzel -->
- **Template id (directory):** `<id>`
- [ ] New template or catalog expansion (maintainer invitation required)
- [ ] Fix or compatibility update to an existing template
- **Invitation discussion (new support only):** <!-- link to Template Ideas discussion -->

## What it themes

<!-- Which config file(s) of the app get rendered, and what the user sees change. -->

## Testing

<!-- Test it as a user template first (see the README), then say what you ran. -->

- **App version tested:** <!-- e.g. fuzzel 1.11.0 -->
- [ ] Applied a dark theme and confirmed the app picked it up
- [ ] Applied a light theme and confirmed the app picked it up
- [ ] Re-applied twice and the app config is still correct (hooks are idempotent)

## Screenshots

For new templates and updates that change the app's appearance, attach screenshots of the app with the theme applied in both dark and light modes. If the app supports only one mode, include that mode and explain the limitation.

Screenshots are not required for nonvisual updates (for example, output paths, installation detection, hooks that do not change appearance, or documentation). State why the update is nonvisual below.

### Dark mode
<!-- Paste screenshot(s) here, or explain why not applicable. -->

### Light mode
<!-- Paste screenshot(s) here, or explain why not applicable. -->

## Hooks

<!-- Skip this section if the template has no pre_hook, post_hook, or undo_hook. -->

- **What the hook does:** <!-- e.g. rewrites `theme = "..."` in the app's config so it points at the rendered file -->
- [ ] It is idempotent: running it twice does not duplicate lines or corrupt the config.
- [ ] It fails loudly (non-zero exit, message on stderr) when the app's config is missing.
- [ ] It downloads nothing and executes nothing it did not ship in this directory.
- [ ] It touches only this app's own config.

## Checklist

- [ ] The directory name matches the `[catalog.<id>]` id in `template.toml`.
- [ ] `category` is one of: `ai`, `audio`, `browser`, `chat`, `compositor`, `editor`, `gaming`, `launcher`, `system`, `terminal`, `misc`.
- [ ] Every `input_path` names a file that exists in this directory.
- [ ] A non-empty `README.md` documents what is themed, prerequisites, setup, output paths, and any hook side effects.
- [ ] No generated output or app-specific personal config is committed.
- [ ] Dark/light screenshots are included, or I explained why screenshots or a mode are not applicable.
