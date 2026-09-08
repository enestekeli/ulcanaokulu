const fs = require("node:fs/promises");
const path = require("node:path");

const root = process.cwd();
const outDir = path.join(root, "web-dist");

const files = [
  "styles.css",
  "app.js",
  "app-core.js",
  "data-store.js",
  "data-mapper.js",
  "supabase-config.js",
  "web-api.js",
];

async function copyFile(source, target) {
  await fs.mkdir(path.dirname(target), { recursive: true });
  await fs.copyFile(source, target);
}

async function main() {
  await fs.rm(outDir, { recursive: true, force: true });
  await fs.mkdir(outDir, { recursive: true });

  for (const file of files) {
    await copyFile(path.join(root, file), path.join(outDir, file));
  }

  await copyFile(path.join(root, "build", "icon.png"), path.join(outDir, "build", "icon.png"));
  await copyFile(
    path.join(root, "node_modules", "@supabase", "supabase-js", "dist", "umd", "supabase.js"),
    path.join(outDir, "vendor", "supabase.js")
  );
  await copyFile(
    path.join(root, "node_modules", "exceljs", "dist", "exceljs.min.js"),
    path.join(outDir, "vendor", "exceljs.min.js")
  );

  const html = await fs.readFile(path.join(root, "index.html"), "utf8");
  await fs.writeFile(
    path.join(outDir, "index.html"),
    html
      .replace("node_modules/@supabase/supabase-js/dist/umd/supabase.js", "vendor/supabase.js")
      .replace("node_modules/exceljs/dist/exceljs.min.js", "vendor/exceljs.min.js")
  );

  console.log(`Web build hazır: ${path.relative(root, outDir)}`);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
