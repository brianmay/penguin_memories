// Static assets build for Penguin Memories.
//
// Replaces the former webpack pipeline. esbuild bundles js/app.js (which
// pulls in css/app.scss, Bootstrap, Leaflet, NProgress and the Phoenix
// clients) into priv/static/assets, and esbuild-sass-plugin compiles the
// SCSS. Everything in assets/static is copied to priv/static verbatim
// (favicon, robots.txt, images).
//
//   production:            node scripts/build.js
//   development (watch):   NODE_ENV=development node scripts/build.js
//                         (or pass --watch)

const fs = require("fs");
const path = require("path");
const { sassPlugin } = require("esbuild-sass-plugin");
const esbuild = require("esbuild");

const OUTPUT_DIR = path.resolve(__dirname, "../../priv/static/assets");
const STATIC_DIR = path.resolve(__dirname, "../static");
const ENTRY_FILE = "app.js";
const MODE = process.env["NODE_ENV"] || "production";
const TARGET = "es2017";

const isDevMode =
  MODE === "development" || process.argv.includes("--watch");

const buildLogger = {
  name: "build-logger",
  setup(build) {
    build.onEnd(({ errors, warnings }) => {
      if (errors.length > 0) {
        console.error(`[-] Esbuild failed with ${errors.length} error(s):`, errors);
      } else if (warnings.length > 0) {
        // Bootstrap 5 SCSS still trips many sass deprecation warnings
        // (harmless until Dart Sass 3.0); print a short summary instead
        // of dumping the full warning objects on every build.
        console.warn(`[-] Esbuild finished with ${warnings.length} warning(s):`);
        for (const w of warnings.slice(0, 5)) {
          const file = w.location && w.location.file ? w.location.file : "(unknown)";
          const text = String(w.text).split("\n")[0];
          console.warn(`    ${file}: ${text}`);
        }
        if (warnings.length > 5)
          console.warn(`    ... and ${warnings.length - 5} more`);
      } else {
        console.log(`[+] Esbuild succeeded`);
      }
    });
  },
};

const build_opts = {
  entryPoints: [path.join(__dirname, "..", "js", ENTRY_FILE)],
  outdir: OUTPUT_DIR,
  entryNames: "[name]",
  assetNames: "[name]-[hash]",
  minify: !isDevMode,
  bundle: true,
  // phoenix, phoenix_html and phoenix_live_view are Hex packages: mix.lock
  // pins them and `mix deps.get` fetches them, JavaScript client included.
  // The package.json "file:../deps/..." entries turn into node_modules
  // symlinks, so esbuild resolves them through normal node resolution.
  target: TARGET,
  logLevel: "silent",
  loader: {
    ".png": "file",
    ".jpg": "file",
    ".jpeg": "file",
    ".gif": "file",
    ".svg": "file",
    ".ttf": "file",
    ".otf": "file",
    ".eot": "file",
    ".woff": "file",
    ".woff2": "file",
  },
  plugins: [sassPlugin({ quietDeps: true }), buildLogger],
  define: {
    "process.env.NODE_ENV": isDevMode ? '"development"' : '"production"',
  },
  sourcemap: isDevMode,
};

async function build() {
  try {
    console.log(`[+] Starting static assets build with esbuild (${MODE})...`);

    // Copy assets/static to priv/static, like the old copy-webpack-plugin.
    fs.cpSync(STATIC_DIR, path.resolve(OUTPUT_DIR, ".."), {
      recursive: true,
    });

    const ctx = await esbuild.context(build_opts);

    if (isDevMode) {
      ctx.watch();
      process.stdin.pipe(process.stdout);
      process.stdin.on("end", () => ctx.dispose());
    } else {
      await ctx.rebuild();
      ctx.dispose();
    }
  } catch (e) {
    console.error("[-] Error building:", e.message);
    process.exit(1);
  }
}

if (!fs.existsSync(OUTPUT_DIR)) fs.mkdirSync(OUTPUT_DIR, { recursive: true });

build();
