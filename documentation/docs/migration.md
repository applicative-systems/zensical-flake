# Migrating from mkdocs-flake

`zensical-flake` is the successor of
[`mkdocs-flake`](https://github.com/applicative-systems/mkdocs-flake).
MkDocs is not actively developed anymore, and the team behind Material for
MkDocs moved on to [Zensical](https://zensical.org/), which reads your existing
`mkdocs.yml` and renders it with the same look and feel.

## Quick migration

For most projects, this takes a minute.

**1. Replace the flake input** and the module import in your `flake.nix`:

```diff
   inputs = {
-    mkdocs-flake.url = "github:applicative-systems/mkdocs-flake";
+    zensical-flake.url = "github:applicative-systems/zensical-flake";
   };
```

```diff
   imports = [
-    inputs.mkdocs-flake.flakeModules.default
+    inputs.zensical-flake.flakeModules.default
   ];
```

Also rename any `mkdocs-flake.inputs.….follows` lines.
Only `zensical-flake.inputs.nixpkgs.follows` still has an effect, the others
can go.

**2. Rename the options** (optional, the old names still work for now):

```diff
   documentation = {
-    mkdocs-root = ./docs;
+    root = ./docs;
   };
```

**3. Build and have a look:**

```console
nix flake lock
nix build .#documentation
nix run .#watch-documentation
```

Your `mkdocs.yml` stays as it is.

**That's it.** :tada:

## Do you need to read on?

Only if one of these applies to your project:

| If…                                                                           | read                                  |
| ----------------------------------------------------------------------------- | ------------------------------------- |
| the build fails with `--strict`, complaining about an anchor                  | [Strict mode](#strict-mode)           |
| you use plugins other than `search`, `tags`, `glightbox`, `offline`, `social` | [Plugins](#plugins)                   |
| you use `mkdocs-package` or `mkdocs-preBuildHook`                             | [Other options](#other-options)       |
| you use the `mkdocs` package or binary, the Docker image, or `nix run`        | [Packages and CLI](#packages-and-cli) |
| you load MathJax via `extra_javascript`                                       | [Math](#math)                         |
| you set `site_dir` or `use_directory_urls`, or remove the `offline` plugin    | [Page URLs and output](#page-urls)    |
| you use `theme.custom_dir` overrides                                          | [Theme overrides](#theme-overrides)   |
| you'd like to use zensical's native config format                             | [`zensical.toml`](#zensical-toml)     |

---

## Details and corner cases

### Strict mode { #strict-mode }

`--strict` (`documentation.strict = true;`) now also fails the build on links
to anchors that don't exist, like `[see here](#typo)`.
MkDocs didn't check these by default, so this may reveal broken links in
documentation that built fine before.
Fix the link, or temporarily disable strict mode.

Heading anchors themselves stay the same as with MkDocs, including headings
that start with an icon like `### :simple-nixos: Nix` (`#nix`).

### Plugins { #plugins }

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

### Other options { #other-options }

| mkdocs-flake                        | zensical-flake               |
| ----------------------------------- | ---------------------------- |
| `documentation.mkdocs-root`         | `documentation.root`         |
| `documentation.mkdocs-package`      | `documentation.package`      |
| `documentation.mkdocs-preBuildHook` | `documentation.preBuildHook` |
| `documentation.strict`              | `documentation.strict`       |
| -                                   | `documentation.site-dir`     |

The old names are aliases that will be removed eventually.

With mkdocs-flake, sandboxed builds of the `social` plugin needed a
`mkdocs-preBuildHook` that copied fonts into `.cache/plugin/social/fonts`.
Zensical doesn't need that, so you can delete both the hook and the font
files.

### Packages and CLI { #packages-and-cli }

| mkdocs-flake                              | zensical-flake                                |
| ----------------------------------------- | --------------------------------------------- |
| `packages.<system>.mkdocs` (`bin/mkdocs`) | `packages.<system>.zensical` (`bin/zensical`) |
| `packages.<system>.mkdocs-python`         | `packages.<system>.zensical-python`           |
| `nix run github:…/mkdocs-flake`           | `nix run github:…/zensical-flake -- serve`    |
| Docker image `applicativesystems/mkdocs`  | Docker image `applicativesystems/zensical`    |

If you call the binary yourself, e.g. in a
[plain flake](integration/flake.md), the command line differs a bit:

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

### Math { #math }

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

The same goes for Mermaid, GLightbox, and emoji: they are bundled with your
site instead of being loaded from CDNs, see
[No third-party CDNs](index.md#no-third-party-cdns).

### Page URLs and output { #page-urls }

- The `offline` plugin switches to `.html` page URLs (`page.html` instead of
  `page/`). If you remove it, set `use_directory_urls: false` to keep your
  published URLs stable.
- If you changed `site_dir`, set `documentation.site-dir` to the same value.

### Theme overrides { #theme-overrides }

`theme.custom_dir` overrides for Material for MkDocs templates keep working,
e.g. `partials/integrations/analytics/custom.html` for custom analytics
snippets.

### `zensical.toml` { #zensical-toml }

Converting your configuration to zensical's native `zensical.toml` format is
optional.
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
