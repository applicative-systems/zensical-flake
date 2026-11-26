<div align="center">

# zensical-flake

Easy [Zensical](https://zensical.org/) integration with Material Design, PlantUML, and more!

**Developed and maintained by [Applicative Systems](https://applicative.systems/)**

<p>
<a href="https://github.com/applicative-systems/zensical-flake/actions/workflows/check.yml"><img src="https://github.com/applicative-systems/zensical-flake/actions/workflows/check.yml/badge.svg"/></a>
<a href="https://matrix.to/#/#applicative.systems:matrix.org"><img src="https://img.shields.io/badge/Support-%23applicative.systems-blue"/></a>
</p>

</div>

> [!NOTE]
> **zensical-flake is the successor of
> [mkdocs-flake](https://github.com/applicative-systems/mkdocs-flake).**
> MkDocs is not actively developed anymore, so we ported the whole distribution
> to [Zensical](https://zensical.org/), which is built by the team behind
> Material for MkDocs.
> Your existing `mkdocs.yml` keeps working.
> Coming from mkdocs-flake? Follow the
> [migration guide](https://applicative.systems/zensical-flake/migration.html).

This project simplifies integrating [Zensical](https://zensical.org/), the successor of
MkDocs and Material for MkDocs, into your projects.
Enjoy pre-bundled Zensical, a beautiful Material Design theme, PlantUML integration,
code block highlighting and annotations, and availability as a Nix Flake,
Flake-parts module, and Docker image.

## Key Features

- **Pre-Bundled and Easy to Use:** Get started with Zensical quickly.
- **Material Design:** Beautiful and modern documentation.
- **MkDocs compatible:** Existing `mkdocs.yml` projects work as they are.
- **Markdown-Integrated PlantUML:** Create diagrams directly in your documentation.
- **Enhanced Code Blocks:** Highlighting and annotations for your code samples.
- **Nix Flake:** Seamless integration with Nix.
- **Flake-parts Module:** Easily incorporate into your Nix projects.
- **Docker Image:** Convenient deployment and usage.
- **No third-party CDNs:** Mermaid, MathJax, GLightbox, and emoji are bundled with your site.

## Try it

There are multiple simple ways to use this Zensical distribution:
[integration documentation](https://applicative.systems/zensical-flake/integration/).

### Nix

Run this command inside your documentation project to serve it with live
reloading:

```console
nix run github:applicative-systems/zensical-flake -- serve
```

### Docker

A Docker image is also available.

## Migrating from mkdocs-flake

In most cases, switching the flake input from `mkdocs-flake` to
`zensical-flake` is all you need to do.
The [migration guide](https://applicative.systems/zensical-flake/migration.html)
covers renamed options and packages, plugin support, and configuration
details.

## Plugins

### Diagrams

- **Mermaid:** Supported out of the box.
- **PlantUML:** Provides more sophisticated diagramming capabilities,
  including a standard library with numerous icons and styles.
  The [C4 standard library](https://plantuml.com/c4-context) is particularly noteworthy.

## Documentation

Visit the full documentation site at [https://applicative.systems/zensical-flake](https://applicative.systems/zensical-flake).

## Professional Services

We offer commercial support to help you succeed with `zensical-flake`:

- **Custom Development:** Tailored features for your needs
- **Integration Support:** Help with your deployment workflows
- **Training:** Expert guidance for your team
- **Consulting:** Infrastructure optimization

Contact us:

- 📧 [hello@applicative.systems](mailto:hello@applicative.systems)
- 🤝 [Schedule a meeting](https://nixcademy.com/meet)

## Community

- Join our [Matrix channel](https://matrix.to/#/#applicative.systems:matrix.org)
- Report issues on [GitHub](https://github.com/applicative-systems/zensical-flake/issues)
- Contribute via [Pull Requests](https://github.com/applicative-systems/zensical-flake/pulls)

## License

[MIT License](./LICENSE)
