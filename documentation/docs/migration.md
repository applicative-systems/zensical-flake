# Migrating from mkdocs-flake

`zensical-flake` is the successor of
[`mkdocs-flake`](https://github.com/applicative-systems/mkdocs-flake).
MkDocs is not actively developed anymore, and the team behind Material for
MkDocs moved on to [Zensical](https://zensical.org/), which reads existing
`mkdocs.yml` files and renders them with the same look and feel.

Most projects only need to change their flake input.
This guide lists everything else that might affect you.

## 1. Switch the flake input

```nix
{
  inputs = {
    # before:
    # mkdocs-flake.url = "github:applicative-systems/mkdocs-flake";
    zensical-flake.url = "github:applicative-systems/zensical-flake";
  };

  outputs = inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } {
    imports = [
      # before: inputs.mkdocs-flake.flakeModules.default
      inputs.zensical-flake.flakeModules.default
    ];
    # ...
  };
}
```

If you had `follows` declarations for inputs of `mkdocs-flake`, only
`zensical-flake.inputs.nixpkgs.follows = "nixpkgs";` is still meaningful.
`treefmt-nix` and `poetry2nix` are gone.

## 2. Rename the module options

| mkdocs-flake                        | zensical-flake               |
| ----------------------------------- | ---------------------------- |
| `documentation.mkdocs-root`         | `documentation.root`         |
| `documentation.mkdocs-package`      | `documentation.package`      |
| `documentation.mkdocs-preBuildHook` | `documentation.preBuildHook` |
| `documentation.strict`              | `documentation.strict`       |
| -                                   | `documentation.site-dir`     |

The old option names are still accepted as aliases, but they will be removed
eventually.
`documentation.site-dir` (default: `site`) must match the `site_dir` setting of
your configuration if you changed it, because zensical has no `--site-dir`
command line parameter anymore.

The outputs stay the same: `nix build .#documentation` builds your site, and
`nix run .#watch-documentation` serves it with live reloading.

!!! tip "Pre-build hooks for social card fonts are obsolete"

    With mkdocs-flake, sandboxed builds of the `social` plugin needed a
    `mkdocs-preBuildHook` that copied fonts into `.cache/plugin/social/fonts`.
    Zensical doesn't download fonts for social cards, so you can delete both the
    hook and the font files.

## 3. Packages, apps, and the Docker image

| mkdocs-flake                              | zensical-flake                                |
| ----------------------------------------- | --------------------------------------------- |
| `packages.<system>.mkdocs` (`bin/mkdocs`) | `packages.<system>.zensical` (`bin/zensical`) |
| `packages.<system>.mkdocs-python`         | `packages.<system>.zensical-python`           |
| `nix run github:…/mkdocs-flake`           | `nix run github:…/zensical-flake -- serve`    |
| Docker image `applicativesystems/mkdocs`  | Docker image `applicativesystems/zensical`    |

If you call the binary yourself, e.g. in a
[plain flake](integration/flake.md), note the differences of the command
line interface:

- `zensical build` has no `--site-dir` parameter. It always writes to the
  `site_dir` of your configuration (default: `site`) and also creates a
  `.cache` folder, so build in a writable copy of your documentation:

  ```nix
  pkgs.runCommand "documentation" { } ''
    cp -r --no-preserve=mode ${./docs} docs
    cd docs
    ${zensical-flake.packages.${system}.zensical}/bin/zensical build --strict
    mv site $out
  ''
  ```

- `zensical serve` binds to `localhost:8000` by default. Use
  `--dev-addr 0.0.0.0:8000` to make it reachable from outside of a container.
- There is no `gh-deploy` command. Publish the `site` folder with your CI, e.g.
  with [GitHub Pages actions](https://github.com/actions/deploy-pages).

## 4. Configuration

### `mkdocs.yml` keeps working

Zensical reads `mkdocs.yml` files, so you don't have to touch your
configuration.
`theme.name: material`, `!!python/name:material.extensions.emoji.twemoji`,
and similar references to Material for MkDocs are understood.

Optionally, you can convert your configuration to zensical's native
`zensical.toml` format.
Everything moves under a `[project]` table, YAML lists of extensions and
plugins become TOML tables, and `!!python/name:` tags become plain strings.
This repository's own
[`zensical.toml`](https://github.com/applicative-systems/zensical-flake/blob/main/documentation/zensical.toml)
is a complete example converted from a typical mkdocs-flake `mkdocs.yml`:

=== "mkdocs.yml"

    ```yaml
    site_name: My Docs
    plugins:
      - glightbox
      - search
    markdown_extensions:
      - admonition
      - pymdownx.emoji:
          emoji_index: !!python/name:material.extensions.emoji.twemoji
          emoji_generator: !!python/name:material.extensions.emoji.to_svg
      - pymdownx.superfences:
          custom_fences:
            - name: mermaid
              class: mermaid
              format: !!python/name:pymdownx.superfences.fence_code_format
    ```

=== "zensical.toml"

    ```toml
    [project]
    site_name = "My Docs"

    [project.plugins.glightbox]
    [project.plugins.search]

    [project.markdown_extensions]
    admonition = {}
    pymdownx.emoji.emoji_index = "zensical.extensions.emoji.twemoji"
    pymdownx.emoji.emoji_generator = "zensical.extensions.emoji.to_svg"
    pymdownx.superfences.custom_fences = [
      { name = "mermaid", class = "mermaid", format = "pymdownx.superfences.fence_code_format" },
    ]
    ```

### Plugins

Zensical does **not** run MkDocs plugins.
It comes with its own implementations of the most popular ones, including
`search`, `offline`, `tags`, `glightbox`, `social`, `blog`, `redirects`,
`exclude`, `autorefs`, `git-revision-date-localized`, `awesome-nav`,
`literate-nav`, `macros`, `mkdocstrings`, and
[more](https://zensical.org/compatibility/plugins/).

mkdocs-flake bundled the following plugins that have no zensical equivalent:
`awesome-pages`, `drawio-exporter`, `exclude-search`, `gen-files`,
`git-authors`, `gitlab`, `jupyter`, `linkcheck`, `mermaid2`, `simple-hooks`,
and `swagger-ui-tag`.

!!! warning "Unsupported plugins are ignored silently"

    Zensical doesn't fail on plugins it doesn't know, it just skips them.
    Check that the features of your plugins still show up in the generated
    site.

### Theme overrides

`theme.custom_dir` overrides for Material for MkDocs templates keep working,
e.g. `partials/integrations/analytics/custom.html` for custom analytics
snippets.

## 5. Things that work better now

### Strict mode checks anchors

`--strict` (`documentation.strict = true;`) now also fails the build on links
to anchors that don't exist, like `[see here](#typo)`.
MkDocs didn't check these by default, so you might find broken links in
documentation that built fine before.

### Math works without JavaScript configuration

MkDocs needed a MathJax configuration script and the MathJax library in
`extra_javascript`.
With zensical-flake, enabling the extension is enough:

```yaml
markdown_extensions:
  - pymdownx.arithmatex:
      generic: true
```

You can delete your MathJax entries from `extra_javascript` and your
`mathjax.js` configuration file.
If you keep them, the bundled MathJax steps aside and yours is used.

### No third-party CDNs

Mermaid, MathJax, GLightbox, emoji, and polyfills are bundled with your site
instead of being loaded from `unpkg.com` and `cdn.jsdelivr.net` at runtime.
See [No third-party CDNs](index.md#no-third-party-cdns).

## 6. Things to double-check

- **Page URLs**: the `offline` plugin switches to `.html` page URLs
  (`page.html` instead of `page/`). If you remove it, set
  `use_directory_urls: false` to keep your published URLs stable.
- **Heading anchors**: zensical-flake generates the same anchors as MkDocs did,
  including for headings that start with an icon like
  `### :simple-nixos: Nix` (`#nix`).
- **Emoji, admonitions, tabs, code annotations, diagrams**: all supported.
  Have a quick look at your site anyway.
