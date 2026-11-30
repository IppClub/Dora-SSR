# Dora SSR Website

This website is built using [Docusaurus](https://docusaurus.io/), a modern static website generator.

### Installation

```
$ pnpm install
```

### Local Development

```
$ pnpm start
```

This command starts a local development server and opens up a browser window. Most changes are reflected live without having to restart the server.

### Build

```
$ pnpm build
```

This command generates static content into the `build` directory and can be served using any static contents hosting service.

### Preview the gallery and Studio

From the repository root, run the same asset builds as the Pages deployment:

```sh
pnpm --dir Docs install --frozen-lockfile
pnpm --dir Studio install --frozen-lockfile
xmake gallery
pnpm --dir Docs build:studio
pnpm --dir Docs build
pnpm --dir Docs serve
```

Choose **Dora Studio** in the website navigation to create or import a local project. Docusaurus serves the English workspace at `/studio/` and the Chinese workspace at `/zh-Hans/studio/`. Both pages load the same editor from `/studio/app.html` and share the browser's local projects.

The static editor uses the single-threaded Web Player in `/play/`. Authors can edit, compile, play and back up projects locally without an account. Each playtest gets temporary game storage that is cleared when the Player stops. To use Dora Agent, open Model settings, enter a Chat Completions endpoint that allows CORS, its model ID and your API key. The browser sends conversations and relevant project content directly to this endpoint. Project sessions stay in IndexedDB and the key stays in tab memory until reload. The original Agent runs in a dedicated single-threaded WebAssembly host loaded when needed.

The gallery build sets up the Emscripten SDK used to build the editor's Lua and Yarn workers. For the Gitee deployment under `/Dora-SSR/`, use `pnpm --dir Docs build:gitee`.
