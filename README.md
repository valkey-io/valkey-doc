# Valkey documentation

This repo contains the Valkey documentation in Markdown format, which is used
for generating content for the website and man pages.

> **The documentation is moving into the repositories of the code it documents.**
> The command and topic pages of the Valkey server are now in the
> [`docs/` directory of valkey-io/valkey](https://github.com/valkey-io/valkey/tree/unstable/docs),
> and the module pages are moving to the module repositories.
> Before opening a pull request here, check whether the page you want to change
> has moved. See [valkey-io/valkey#4940](https://github.com/valkey-io/valkey/issues/4940)
> for the plan and the current status.

## Installing man pages

This repo comes with a Makefile to build and install man pages.

```bash
make VALKEY_ROOT=path/to/valkey VALKEY_BLOOM_ROOT=path/to/valkey-bloom              \
     VALKEY_JSON_ROOT=path/to/valkey-json VALKEY_SEARCH_ROOT=path/to/valkey-search  \
     VALKEY_LARGE_OBJECT_ROOT=path/to/valkey-large-object                           \
sudo make install INSTALL_MAN_DIR=/usr/local/share/man
```

Prerequisites: GNU Make, Python 3, Python 3 YAML (pyyaml), Pandoc.
Additionally, the scripts need access to the valkey code repo,
where metadata files about the commands are stored. Additionally,
access to `valkey-bloom`, `valkey-json`, `valkey-search` and `valkey-large-object` repos is optional.

The pages are generated under `_build/man/` by default. The default install
location is `/usr/local/share/man` (in the appropriate subdirectories).

To uninstall the man pages, run as root `make uninstall INSTALL_MAN_DIR=/usr/local/share/man`.

It's also possible to build local HTML files for local usage, using `make html`.
These HTML files are generated under `_build/html/` by default. The starting
point of the documentation is `topics/index.html`.

## Writing docs

The content of this doc repo is backing the documentation on the website, man
pages and potentially other formats. Links between pages are *relative* and
point directly to the `.md` files as they are stored in this repo. Don't start
links with `/`. This makes sure the links point to existing files regardless of
where in the file system the docs are located, which makes it easier to find
broken links. In text editors and in the GitHub user inteface, it's possible to
click on the links to open the corresponding Markdown page.

Examples: `../commands/get.md` or `replication.md`.

A few exceptions are links to the `topics/`, `commands/`, `clients/` and
`modules/` directories, which end with a slash. These pages are generated (with
the exception of `topics/` which is in `topics/index.md`).

Examples: `../commands/#sorted-set`, `../topics/`, `./`.

### Topics

The files under `topics/` are generic documentation pages. The `index.md` page is a starting point.
When adding a topic, also add it to the menu (see [Menu](#menu)).

In the top of these files, there's a frontmatter metadata section, between two
lines of three dashes (`---`). These are YAML fields of which we use only the
`title` field (and possibly `linkTitle`). The title field is used instead of an
H1 heading in each of the pages.

#### Module API Reference

The Module API reference page (`topics/modules-api-ref.md`) is **auto-generated** from doc comments in `src/module.c` in the [Valkey core repository](https://github.com/valkey-io/valkey) using `utils/generate-module-api-doc.rb`.

**Do not edit `topics/modules-api-ref.md` directly.** Any modifications to the Module API documentation must be made to the doc comments in `src/module.c` in `valkey-io/valkey`.

**Release-only updates**: This file is updated automatically as part of the release process when a new Valkey version is published (matching `VERSION` in `Makefile`). Do not open PRs to sync `topics/modules-api-ref.md` from `unstable` ahead of a release, as intermediate `unstable` changes will cause CI verification to fail when subsequent commits land on `unstable`.

To regenerate or verify the documentation against a local Valkey checkout:

```bash
# Regenerate topics/modules-api-ref.md
make generate-modules-api-ref VALKEY_ROOT=path/to/valkey

# Verify topics/modules-api-ref.md matches src/module.c
make verify-modules-api-ref VALKEY_ROOT=path/to/valkey
```


### Clients, modules, libraries, tools

We maintain links to clients, modules, libraries and tools in various languages in
JSON files stored under `clients/`, `modules/`, `libraries/` and `tools/`
respectively.

**Note**:  Clients listed here, while fully compatible with Valkey, are not all official clients for Valkey.
They are maintained by their original developers.

All clients are listed under language specific sub-folders of [clients](./clients)

The path follows the pattern: ``clients/{language}/{repository}.json``.
The ``{language}`` component of the path is the path-safe representation
of the full language name which is mapped in [languages.json](./languages.json).

Each client's JSON object represents the details displayed on the [clients documentation page](https://valkey.io/clients/), which are also detailed in [clients/README.md](clients/README.md).

For example [clients/go/valkey-go.json](./clients/go/valkey-go.json):

```json
{
    "name": "valkey-go",
    "description": "A fast Golang Valkey client that supports Client Side Caching and Auto Pipelining.",
    "recommended": true
}
```

Modules, libraries and tools follow a similar structure under their respective directories.

### Commands

The command pages under `commands/` in this repo are not complete without some
metadata from the Valkey repo, namely the JSON files in the `src/commands/`
folder. The content of these JSON files is combined with the Markdown files in
this repo when the documentation is rendered.

See: https://github.com/valkey-io/valkey/tree/unstable/src/commands/

For each command there's a Markdown file with a complete, human-readable
description.
We process these files to provide a better experience.

*   Inside text, all commands should be written in all caps, in between
    backticks.
    For example: `INCR`.

Each command page has a `## Reply` section.
It's placed before the `## Notes` and `## Examples` sections, or at the end of
the page if there are none.
It describes the reply in both RESP2 and RESP3.
It uses the RESP3 types, written as plain words: "array", "string",
"integer", "double", "map", "set", "verbatim string" and "null".
The [protocol specification](topics/protocol.md) explains how each type is
represented in RESP2.
A value in backticks, such as `OK`, is a simple string.
Other simple strings are written as "Simple string".
Here's an example:

```markdown
## Reply

One of the following:

* String: the value of the key.
* Null: if the key does not exist.
```

### Menu

The documentation menu on the website is defined in [`nav.yml`](nav.yml).
It groups the topics into sections and relates commands to the topic that
explains them.
The website uses this for the menu in the left column, for breadcrumbs, and to
list a topic's commands in the menu.

When adding a topic, add it to a section in `nav.yml`.
When adding a command, check that a menu entry covers it.
Commands can be covered by their command group (e.g. `list`), their container
command (e.g. `ACL` for all `ACL` subcommands) or their name (e.g. `BGSAVE`).
The format is described in the comments at the top of `nav.yml`.

Topics and commands provided by modules are listed in the module's own file in
[`modules-nav/`](modules-nav/), which the website merges into the menu.
A module file can add topics to a section in `nav.yml` or add a section of its
own.

Pages that aren't in the menu are still published and listed in the alphabetical
index on the website's topics page and in the command reference, but they're
harder to find, so please keep the menu up to date.

### Styling guidelines

Please use the following formatting rules (aiming for smaller diffs that are easier to review):

* Please avoid writing lines that are too long.
  That makes the diff harder to review when only one word is changed.
* Single linebreaks are not significant in Markdown, so when editing an existing
  sentence or paragraph, don't change the existing linebreaks. That just makes
  reviewing harder.
* Start every sentence on a new line.

### Checking your work

After making changes to the documentation, you can use the [spellchecker-cli package](https://www.npmjs.com/package/spellchecker-cli)
to validate your spelling as well as some minor grammatical errors. You can install the spellchecker locally by running:

```bash
npm install --global spellchecker-cli
```

You can than validate your spelling by running the following

```
spellchecker
```

Any exceptions you need for spelling can be added to the `wordlist` file.
Text within backticks is not checked, so using backticks for command names,
parameter values and similar is a good idea to avoid getting spelling errors for
things like that.
